<script lang="ts">
	import AdmDetails from '$lib/components/AdmDetails.svelte';
	import CodeEditorInput from '$lib/components/CodeEditorInput.svelte';
	import Map from '$lib/components/map/Map.svelte';
	import type { SidePanelView } from '$lib/components/nav/Nav.svelte';
	import Nav from '$lib/components/nav/Nav.svelte';
	import { selectedAdmInfo } from '$lib/stores/map-selection';
	// import { PUBLIC_API_WS_URL } from '$env/static/public';
	import { onMount } from 'svelte';

	let sidePanelView = $state<SidePanelView>('adm');

	onMount(() => {
		return;
		// TODO: backend domain should be ENV VAR ?
		//const url = PUBLIC_API_WS_URL || 'ws://api.worldlines.dev/ws';
		// const url = 'ws://api.worldlines.dev/ws';
		// const socket = new WebSocket(url);

		// socket.addEventListener('open', () => {
		// 	console.log('ws: connected to', url);
		// 	socket.send(JSON.stringify({ type: 'hello', from: 'webapp' }));
		// });

		// socket.addEventListener('message', (event) => {
		// 	try {
		// 		console.log('ws: message', JSON.parse(event.data));
		// 	} catch {
		// 		console.log('ws: raw message', event.data);
		// 	}
		// });

		// socket.addEventListener('error', (event) => {
		// 	console.error('ws: error', event);
		// });

		// socket.addEventListener('close', (event) => {
		// 	console.log('ws: closed', event.code, event.reason);
		// });

		// setInterval(() => {
		// 	socket.send(JSON.stringify({ type: 'hello', from: 'webapp' }));
		// }, 1000);

		// return () => {
		// 	if (socket.readyState === WebSocket.OPEN || socket.readyState === WebSocket.CONNECTING) {
		// 		socket.close(1000, 'unmount');
		// 	}
		// };
	});

	// function callTestApi() {
	// 	fetch('/api/test', {
	// 		headers: {
	// 			'content-type': 'application/json',
	// 			method: 'GET'
	// 			// method: 'POST'
	// 		}
	// 	})
	// 		.then((res) => {
	// 			console.log(res);
	// 			if (res.ok) {
	// 				return res.json();
	// 			}
	// 			console.error(res.statusText);
	// 			return null;
	// 		})
	// 		.then((data) => {
	// 			console.log(data);
	// 		})
	// 		.catch((err) => {
	// 			console.error(err);
	// 		});
	// }
</script>

<div class="flex h-screen w-screen flex-row gap-3 p-3">
	<div style="flex-grow: 1; flex-shrink: 1;">
		<div class="map h-full w-full overflow-hidden rounded-md">
			<Map />
		</div>
	</div>
	<div class="side-panel">
		{#if sidePanelView === 'adm'}
			<div>
				<div>
					<h1 class="text-2xl font-bold">Hello World Lines!</h1>
					<p>
						Explore worldwide administrative boundaries on an interactive map. Click anywhere on the
						map to pick a unit and see its details here in the side panel.
					</p>
				</div>
				{#if $selectedAdmInfo}
					<div class="py-4">
						<AdmDetails info={$selectedAdmInfo} />
					</div>
				{/if}
			</div>
			<div>
				<a class="underline" href="https://docs.worldlines.dev" target="_blank">API docs</a>
			</div>
		{:else if sidePanelView === 'geojson'}
			<h1 class="text-2xl font-bold">GeoJSON Visualizer</h1>
			<div class="flex min-h-0 flex-1 flex-col overflow-x-auto">
				<CodeEditorInput />
			</div>
		{:else}
			Oops! No view selected
		{/if}
	</div>
	<Nav {sidePanelView} onSelectView={(view) => (sidePanelView = view)} />
</div>

<style>
	.side-panel {
		width: 500px;
		flex-shrink: 0;
		display: flex;
		flex-direction: column;
		gap: 10px;
		justify-content: space-between;
	}

	.map {
		box-shadow: 0 0 4px 0 rgba(0, 0, 0, 0.2);
	}
</style>
