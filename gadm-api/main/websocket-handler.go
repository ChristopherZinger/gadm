package main

import (
	"context"
	"errors"
	"gadm-api/logger"
	"log"
	"net/http"
	"sync"
	"time"

	"github.com/coder/websocket"
	"github.com/coder/websocket/wsjson"
)

type PlayerStuff struct {
	visibleFeatureGeomhashes map[string]bool
	mutex                    sync.Mutex
}

func newPlayerStuff() *PlayerStuff {
	return &PlayerStuff{
		visibleFeatureGeomhashes: make(map[string]bool),
	}
}
func (ps *PlayerStuff) SetVisibleFeatureGeomhash(hashes []string) {
	ps.mutex.Lock()
	defer ps.mutex.Unlock()
	for k := range ps.visibleFeatureGeomhashes {
		ps.visibleFeatureGeomhashes[k] = false
	}
	for _, hash := range hashes {
		ps.visibleFeatureGeomhashes[hash] = true
	}
	for k, v := range ps.visibleFeatureGeomhashes {
		if !v {
			delete(ps.visibleFeatureGeomhashes, k)
		}
	}
}

func getWebsocketHandler(w http.ResponseWriter, r *http.Request) {
	logger.Info("websocket_request_received remote=%s origin=%s", r.RemoteAddr, r.Header.Get("Origin"))
	wsConn, err := websocket.Accept(w, r, &websocket.AcceptOptions{
		// TODO: tighten for production. The webapp dev server runs on a
		// different origin than the API, so we accept any origin here.
		OriginPatterns: []string{"*"},
	})
	if err != nil {
		logger.Error("failed_to_accept_websocket %v", err)
		return
	}
	defer wsConn.CloseNow()

	logger.Info("websocket_connected")

	ctx := r.Context()

	if err := wsjson.Write(ctx, wsConn, map[string]any{
		"type": "hello",
		"msg":  "welcome",
	}); err != nil {
		logger.Error("failed_to_write_welcome_message %v", err)
		return
	}
	ps := newPlayerStuff()
	go playerStuff(ctx, wsConn, ps)

	readMessages(ctx, wsConn, ps)
}

func readMessages(ctx context.Context, wsConn *websocket.Conn, ps *PlayerStuff) {
	for {
		var v any
		if err := wsjson.Read(ctx, wsConn, &v); err != nil {
			status := websocket.CloseStatus(err)
			if status == websocket.StatusNormalClosure || status == websocket.StatusGoingAway {
				logger.Info("websocket_closed_by_client status=%d", status)
				return
			}
			if errors.Is(err, ctx.Err()) {
				logger.Info("websocket_context_done")
				return
			}
			logger.Error("failed_to_read_websocket_message %v", err)
			return
		}

		log.Printf("received: %v", v)

		err := wsjson.Write(ctx, wsConn, map[string]any{
			"type": "echo",
			"data": v,
		})
		if err != nil {
			logger.Error("failed_to_write_echo_message %v", err)
			return
		}

		// if message = "visible_feature"
		// then ps.SetVisibleFeatureGeomhash(v.geomhash)
	}
}

func playerStuff(ctx context.Context, wsConn *websocket.Conn, ps *PlayerStuff) {
	for {
		if ctx.Err() != nil {
			return
		}

		// send visible features colors
		wsjson.Write(ctx, wsConn, map[string]any{
			"type": "player_stuff",
			"data": "player_stuff",
		})

		time.Sleep(10 * time.Second)
	}
}

type GameEvent struct {
	// type: attack
	// player: uuid
	// attackedTerr: uuid
}

func gameLoop(c chan<- GameEvent) {
	t := time.Now()
	for {
		select {
		case c <- GameEvent{}:
			// do stuff

		case <-time.After(10 * time.Second): // time elapsed
			return
		}
	}
}
