import { writable } from 'svelte/store';
import type * as maplibregl from 'maplibre-gl';

export type Drawing = {
	mode: 'polygon';
	points: GeoJSON.Position[];
} | {
	mode: 'square';
	points: GeoJSON.Position[];
}

export const _drawingModeStore = writable<Drawing | null>(null);

export const drawingModeStore = {
	subscribe: _drawingModeStore.subscribe,
	startDrawingMode: function (mode: 'polygon' | 'square') {
		_drawingModeStore.set({ mode, points: [] });
	},
	appendPoint: (point: GeoJSON.Position) => {
		_drawingModeStore.update((values) => {
			if (!values) {
				return values;
			}
			if (values.mode === 'square' && values.points.length > 1) {
				return values
			}
			return { ...values, points: [...values.points, point] };
		});
	},
	reset: function () {
		_drawingModeStore.set(null);
	},
	setHead: function (point: GeoJSON.Position) {
		_drawingModeStore.update((values) => {
			if (!values) {
				return values;
			}
			return { ...values, points: setHead(values.points, point) };
		});
	}
};

function setHead<T>(array: Array<T>, item:T) {
	return [...array.slice(0, -1), item]
}

export function isGeojsonSource(f: maplibregl.Source): f is maplibregl.GeoJSONSource {
	return f.type === 'geojson';
}
