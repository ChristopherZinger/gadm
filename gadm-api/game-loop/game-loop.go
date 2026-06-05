package gameloop

import (
	"context"
	"fmt"
	"gadm-api/logger"
	"gadm-api/utils"
	"time"
)

var TOUR_DURATION = 5 * time.Second

func GameLoop() {
	ctx := context.Background()
	eventsQueue := NewEventsQueue(nil)
	tourTimer := getTourTimer(ctx, TOUR_DURATION)
	loopCount := 0
	for {
		// set cutoff event

		for i := 0; i < 10; i++ {
			eventsQueue.appendEvent(newAttackEvNode("123", "456", "789"))
			eventsQueue.appendEvent(newBuildCityEvNode("123", "456"))
		}

		// iterate over events and handle them
		eventsForTour := eventsQueue.PopEvQueue()
		fmt.Println("eventsForTour: length=", eventsForTour.length)
		for event := range eventsForTour.All() {
			event.evHandler.Handle()
		}

		// wait until X seconds have passed since last event

		logger.Info("game_loop_iteration", "loopCount", loopCount)
		tourTimer()
		loopCount++
	}
}

func getTourTimer(ctx context.Context, loopDuration time.Duration) func() {
	lastTourTime := time.Now()
	tourTimer := func() {
		for {
			if time.Now().Sub(lastTourTime) > loopDuration {
				lastTourTime = time.Now()
				break
			}
			utils.Sleep(ctx, 1*time.Second)
		}

	}
	return tourTimer
}
