import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';

export const GET: RequestHandler = async () => {
	console.log('GET request received');
	const token = 'a6d7b9f0-54b6-4343-a71d-307ed2606de9';

	const id = 'b9b06fa6-4697-4fa4-ad1a-1a2068fe97e7'
	const neighbors = await fetch(`http://localhost:8080/api/v1/adm-neighbors?adm-id=${id}`, {
		headers: {
			Authorization: `Bearer ${token}`
		},
		method: "Post",
		body: JSON.stringify({
			type: "Point",
			coordinates: [
				-74.006,
				40.7128
			]
		})
	});

	if (!neighbors.ok) {
		console.log('ERROR:', neighbors.statusText);
		return json({ error: neighbors.statusText }, { status: neighbors.status });
	}

	const neighborsData = await neighbors.json();

	const response = await fetch('http://localhost:8080/api/v1/reverse-geocode', {
		headers: {
			Authorization: `Bearer ${token}`
		},
		method: "POST",
		body: JSON.stringify({
			type: "Point",
			coordinates: [
				-74.006,
				40.7128
			]
		})
	});

	if (!response.ok) {
		console.log('ERROR:', response.statusText);
		return json({ error: response.statusText }, { status: response.status });
	}

	console.log('RESPONSE:', response);

	const data = await response.json();
	console.log(data);

	return json({ data, neighbors: neighborsData });
};
