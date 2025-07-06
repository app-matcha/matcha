export function generateGrid(minLat: number, maxLat: number, minLng: number, maxLng: number, step: number): [number, number][] {
	const points: [number, number][] = [];
	for (let lat = minLat; lat <= maxLat; lat += step) {
	  for (let lng = minLng; lng <= maxLng; lng += step) {
		points.push([lat, lng]);
	  }
	}
	return points;
  }