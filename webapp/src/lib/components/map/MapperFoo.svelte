<script lang="ts">
	import type * as maplibregl from 'maplibre-gl';
	import { onMount } from 'svelte';

	let { map }: { map: maplibregl.Map } = $props();

	let features: maplibregl.MapGeoJSONFeature[] = [];

	function foo() {}
	// $: foo(features);

	function randomColor(): string {
		return `hsl(${Math.floor(Math.random() * 360)}, 70%, 50%)`;
	}

	onMount(() => {
		map.on('dragend', (e: maplibregl.MapMouseEvent) => {
			const _features = map.queryRenderedFeatures(e.point, { layers: ['mapper-foo'] });
			features = _features;
		});

		map.addLayer({
			id: 'mapper-foo',
			type: 'fill',
			source: 'adm_2',
			'source-layer': 'adm_2',
			paint: {
				// 'fill-color': 'red'
			}
		});

		setInterval(() => {
			const seen: Record<string, true> = {};
			const uniqueHashes: string[] = [];
			for (const feature of features) {
				const hash = feature.properties?.md5_geom_binary_hash;
				if (typeof hash !== 'string' || seen[hash]) continue;
				seen[hash] = true;
				uniqueHashes.push(hash);
			}

			if (uniqueHashes.length === 0) return;

			const hashColorPairs = uniqueHashes.flatMap((hash) => [hash, randomColor()]);

			map.setPaintProperty(
				'mapper-foo',
				'fill-color',
				['match', ['get', 'md5_geom_binary_hash'], ...hashColorPairs, 'red'] as unknown as maplibregl.ExpressionSpecification
			);
		}, 1000);
	});
</script>

<div>MapperFoo</div>
