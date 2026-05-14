import { feature } from '@turf/turf';

export function convertTwoPointsToSquareFeature(points: GeoJSON.Position[]): GeoJSON.Feature<GeoJSON.Polygon> {
	const [[x1, y1], [x2, y2]] = points;

	const square = [
		[x1, y1],
		[x1, y2],
		[x2, y2],
		[x2, y1],
		[x1, y1]
	];

	return feature({
		type: 'Polygon',
		coordinates: [square]
	});
}
