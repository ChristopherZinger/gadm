package main

import (
	"gadm-api/logger"
	"io"
	"net/http"

	"github.com/paulmach/orb/geojson"
)

/*
// accepts any geojson geometry
    - Position,
    - Point,
    - MultiPoint,
    - LineString,
    - MultiLineString,
    - Polygon,
    - MultiPolygon,
    - GeometryCollection
// returns json of all columns without geometry or null if not found
// request size limit TBD amount of bytes to prevent overlaps check on huge geometries
// gadms are stored as geometry so function will accept flat shapes
- func (geometry: Geometry, gadmLv GadmLevel) Feature<Polygon | Multipolygon >
*/

/*
    [] figure out if this is reverse geocoding or something else ?
	[] check request size (bytes limit)
    - figure out how big of a geometry we want to support
	[] get query params
	- gadmLv
	- geometry
	[] validate geometry
    // # github.com/paulmach/go.geojson deprecated
    // # github.com/paulmach/orb/tree/master/geojson + orb + optimizer for geojson encoding
	[] validate gadmLv
	[] build sql query
	[] call db
	[] result + header
*/

type ReverseGeocodingHandler struct {
	pgConn *PgConn
	r      *http.Request
	w      http.ResponseWriter
}

func newReverseGeocodingHandler(
	pgConn *PgConn,
	r *http.Request,
	w http.ResponseWriter,
) *ReverseGeocodingHandler {
	return &ReverseGeocodingHandler{
		pgConn: pgConn,
		r:      r,
		w:      w,
	}
}

func (handler *ReverseGeocodingHandler) handle() {
	// [] check request size (bytes limit)
	// [] check bounding box in case geometry span entire world

	// [[get query params
	// - gadmLv
	// - geometry

	body, err := io.ReadAll(handler.r.Body)
	if err != nil {
		logger.Error("failed_to_read_request_body %v", err)
		http.Error(handler.w, "failed_to_read_request_body", http.StatusBadRequest)
		return
	}
	defer handler.r.Body.Close()

	var feature *geojson.Feature
	feature, err = geojson.UnmarshalFeature(body)
	if err != nil {
		logger.Error("invalid_geojson_feature %v", err)
		http.Error(handler.w, "invalid_geojson_feature", http.StatusBadRequest)
		return
	}

	logger.Debug("feature %v", feature)

	// [] validate geometry
	// - validator for each supported geometry type

	// [] validate gadmLv
	// - integer range 0-6

	// [] build sql query

	// [] call db

	// [] return result
}
