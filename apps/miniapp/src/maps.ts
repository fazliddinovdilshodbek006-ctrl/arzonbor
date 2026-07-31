/** 2GIS "show this point" deep link — accepts lng,lat order and resolves to the nearest place. */
export function twoGisLink(lat: number, lng: number): string {
  return `https://2gis.uz/geo/${lng},${lat}`;
}
