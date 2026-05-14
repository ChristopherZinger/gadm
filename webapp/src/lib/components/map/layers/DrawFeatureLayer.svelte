<script lang="ts">
	import { drawingModeStore, isGeojsonSource, type Drawing } from '$lib/stores/map-draw-store';
	import { feature } from '@turf/turf';
	import { onMount } from 'svelte';
	import * as maplibregl from 'maplibre-gl';
	import Control from '../controls/MapControl.svelte';
	import { userProvidedGeometry } from '$lib/stores/user-provided-geometry';
	import ShapesIcons from '$lib/icons/ShapesIcons.svelte';
	import { colors } from '$lib/utills/colors';
	import { convertTwoPointsToSquareFeature } from '$lib/utills/geometry-utils';

	let { map }: { map: maplibregl.Map } = $props();

	const SourceId = 'draw-preview';

	function onUpdatePreview(points: GeoJSON.Position[] | null) {
		const src = map.getSource(SourceId);
		if (!src || !isGeojsonSource(src)) {
			return;
		}

		if (!points) {
			src.setData({
				type: 'FeatureCollection',
				features: []
			});
			return;
		}

		src.setData({
			type: 'FeatureCollection',
			features: [
				feature({
					type: 'LineString',
					coordinates: points.map((point) => [point[0], point[1]])
				})
			]
		});
	}
	$effect(() => {
		onUpdatePreview($drawingModeStore?.points ?? null);
	});

	$effect(() => {
		map.getCanvas().style.cursor = $drawingModeStore ? 'crosshair' : 'grab';
	});

	$effect(() => {
		console.log($drawingModeStore);
	});

	function onMouseMove(e: maplibregl.MapMouseEvent) {
		if (!$drawingModeStore) {
			return;
		}
		const newPoint = [e.lngLat.lng, e.lngLat.lat];
		if ($drawingModeStore.mode === 'square') {
			if ($drawingModeStore.points.length === 1) {
				drawingModeStore.appendPoint(newPoint);
			} else if ($drawingModeStore.points.length === 2) {
				drawingModeStore.setHead(newPoint);
			}
		} else if ($drawingModeStore.mode === 'polygon') {
			drawingModeStore.setHead(newPoint);
		}
	}

	function onMouseClick(e: maplibregl.MapMouseEvent) {
		if (!$drawingModeStore) {
			return;
		}

		const newPoint = [e.lngLat.lng, e.lngLat.lat];
		if ($drawingModeStore.mode === 'polygon') {
			drawingModeStore.appendPoint(newPoint);
		} else if ($drawingModeStore.mode === 'square') {
			if ($drawingModeStore.points.length === 0) {
				drawingModeStore.appendPoint(newPoint);
			} else if ($drawingModeStore.points.length === 1) {
				drawingModeStore.appendPoint(newPoint);
				commitFeatureDrawing($drawingModeStore);
				drawingModeStore.reset();
			} else if ($drawingModeStore.points.length === 2) {
				drawingModeStore.setHead(newPoint);
				commitFeatureDrawing($drawingModeStore);
				drawingModeStore.reset();
			} else {
				console.error('Invalid number of points for square drawing');
				drawingModeStore.reset();
			}
		}
	}

	function commitFeatureDrawing(drawing: Drawing | null) {
		if (!drawing) {
			return;
		}
		if (drawing.mode === 'polygon') {
			const polygon = feature({
				type: 'Polygon',
				coordinates: [[...drawing.points, drawing.points[0]]]
			});
			userProvidedGeometry.append(polygon);
		} else if (drawing.mode === 'square') {
			if (drawing.points.length !== 2) {
				console.error('Invalid number of points for square drawing when committing');
				drawingModeStore.reset();
				return;
			}
			const square = convertTwoPointsToSquareFeature(drawing.points);
			userProvidedGeometry.append(square);
			drawingModeStore.reset();
		}
	}

	function onDoubleClick() {
		commitFeatureDrawing($drawingModeStore);
		drawingModeStore.reset();
	}

	onMount(() => {
		if (!map.getSource(SourceId)) {
			map.addSource(SourceId, {
				type: 'geojson',
				data: {
					type: 'FeatureCollection',
					features: []
				}
			});
		}

		if (!map.getLayer('draw-preview_layer')) {
			map.addLayer({
				id: 'draw-preview_layer',
				type: 'line',
				source: SourceId,
				paint: {
					'line-color': 'red',
					'line-width': 2
				}
			});
		}

		map.on('click', onMouseClick);
		map.on('mousemove', onMouseMove);
		map.on('dblclick', onDoubleClick);

		return () => {
			map.off('click', onMouseClick);
			map.off('mousemove', onMouseMove);
			map.off('dblclick', onDoubleClick);
			map.removeLayer('draw-preview');
			map.removeSource('draw-preview');
		};
	});
</script>

<Control {map} position="top-right">
	<button
		onclick={() => {
			drawingModeStore.startDrawingMode('polygon');
		}}
		style="display: flex; align-items: center; justify-content: center;"
	>
		<ShapesIcons height={12} color={colors.blackAsh} />
	</button>
	<button
		onclick={() => {
			drawingModeStore.startDrawingMode('square');
		}}
		style="display: flex; align-items: center; justify-content: center;"
	>
		<ShapesIcons height={12} color={colors.blackAsh} />
	</button>
</Control>
