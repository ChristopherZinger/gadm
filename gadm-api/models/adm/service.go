package adm

import (
	"context"
	"encoding/json"
	"fmt"
	"gadm-api/logger"
	"gadm-api/utils"
	"time"

	geojson "github.com/paulmach/go.geojson"
	"golang.org/x/sync/errgroup"
)

type Service struct {
	repo *Repo
}

func NewAdmService(repo *Repo) *Service {
	return &Service{repo: repo}
}

func (service *Service) GetAdmNeighbors(ctx context.Context, admId string) ([]Adm, error) {
	result, err := service.repo.GetAdmNeighbors(ctx, admId)
	if err != nil {
		return nil, err
	}
	return result, nil
}

func (service *Service) GetAdmForPoint(ctx context.Context, point utils.Point) (Adm, error) {
	result, err := service.repo.GetAdmForPoint(ctx, point)
	if err != nil {
		return Adm{}, err
	}
	return result, nil
}

func (service *Service) GetAdmsFc(ctx context.Context, options admQueryOpts) (*geojson.FeatureCollection, error) {
	adms, err := service.repo.GetAdms(ctx, options)
	if err != nil {
		return nil, err
	}
	return convertAdmsToFeatureCollection(adms)
}

func (service *Service) getAdmFeaturesStream(
	ctx context.Context,
	ch chan<- json.RawMessage,
	opts admQueryOpts,
) error {
	defer close(ch)

	admCh := make(chan Adm, 10)
	go func() {
		err := service.repo.GetGeojsonl(ctx, opts, admCh)
		if err != nil {
			logger.Error("failed_to_get_geojsonl %v", err)
			return
		}
	}()

	for adm := range admCh {
		admGeojson, err := convertAdmsToGeojson(adm)
		if err != nil {
			return err
		}
		data, err := json.Marshal(admGeojson)
		if err != nil {
			return err
		}
		logger.Debug("adm_geojson_data %s", data)
		ch <- data

		select {
		case <-ctx.Done():
			return ctx.Err()
		default:
			continue
		}
	}

	return nil
}

func (service *Service) GetAdmNeighborsForPoint(ctx context.Context, point utils.Point) ([]Adm, error) {
	result, err := service.repo.GetAdmForPoint(ctx, point)
	if err != nil {
		return nil, err
	}
	neighbors, err := service.repo.GetAdmNeighbors(ctx, result.ID)
	if err != nil {
		return nil, err
	}
	return neighbors, nil
}

func (service *Service) PopulateAdmTree(ctx context.Context) error {
	startAfterId := ""
	batchSize := 20
	processedCount := 0

	for {
		options, err := NewAdmQueryOptsBuilder().SetStartAfterId(startAfterId).Build()
		if err != nil {
			return fmt.Errorf("failed_to_build_query_options: %w", err)
		}

		adms, err := service.repo.GetAdms(ctx, options)
		if err != nil {
			return fmt.Errorf("fetch_adms_batch_after: start_after_id=%q: %w", startAfterId, err)
		}
		if len(adms) == 0 {
			break
		}

		g, gctx := errgroup.WithContext(ctx)
		g.SetLimit(20)

		for _, adm := range adms {
			g.Go(func() error {
				children, err := service.repo.
					GetAdmsDirectChildrenForId(gctx, adm.ID, adm.Level)
				if err != nil {
					return fmt.Errorf("failed_to_get_direct_children: for_adm_id=%s: %w", adm.ID, err)
				}
				if len(children) == 0 {
					return nil
				}

				childIds := make([]string, len(children))
				for i, child := range children {
					childIds[i] = child.ID
				}

				if err := service.repo.UpsertAdmTreeRelationships(gctx, adm.ID, childIds); err != nil {
					return fmt.Errorf("failed_to_upsert_tree: adm_id=%s: %w", adm.ID, err)
				}
				return nil
			})
		}

		if err := g.Wait(); err != nil {
			return err
		}

		processedCount += len(adms)
		lastId := adms[len(adms)-1].ID
		logger.Info("populate_adm_tree_progress processed=%d last_id=%s", processedCount, lastId)

		if len(adms) < batchSize {
			break
		}
		startAfterId = lastId
	}

	logger.Info("populate_adm_tree_done processed=%d", processedCount)
	return nil
}

func (service *Service) PopulateAdmNeighbors(ctx context.Context) error {
	batchSize := 200
	processedCount := 0

	processBatch := func(ctx context.Context, batch []Adm) error {
		g, gctx := errgroup.WithContext(ctx)
		g.SetLimit(5)

		for _, adm := range batch {
			g.Go(func() error {
				neighbors, err := utils.Retry(
					gctx,
					func(ctx context.Context) ([]Adm, error) {
						return service.repo.GetNeighbors(ctx, adm.ID)
					},
					3,
					1*time.Second,
					10*time.Second)
				if err != nil {
					if gctx.Err() != nil {
						return gctx.Err()
					}
					logger.Error("skip_adm_neighbors: adm_id=%s err=%v", adm.ID, err)
					return nil
				}

				logger.Info("neighbors for adm_id=%s: %d", adm.ID, len(neighbors))

				neighborIds := make([]string, 0, len(neighbors))
				for _, neighbor := range neighbors {
					if neighbor.ID == adm.ID {
						continue
					}
					neighborIds = append(neighborIds, neighbor.ID)
				}

				if err := service.repo.UpsertAdmNeighborsBatch(gctx, adm.ID, neighborIds); err != nil {
					return fmt.Errorf(
						"failed_to_upsert_neighbors_batch: adm_id=%s: %w",
						adm.ID, err)
				}

				processedCount++
				return nil
			})
		}

		if err := g.Wait(); err != nil {
			return err
		}

		logger.Info("wait 1 min")
		time.Sleep(1 * time.Minute)

		lastId := batch[len(batch)-1].ID
		logger.Info("populate_adm_neighbors_progress processed=%d last_id=%s", processedCount, lastId)
		return nil
	}

	err := service.repo.IterateLeafAdms(ctx, batchSize, processBatch)
	if err != nil {
		return err
	}

	logger.Info("populate_adm_neighbors_done processed=%d", processedCount)
	return nil
}
