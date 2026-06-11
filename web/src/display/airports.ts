// Bundled airport geometry, drawn at true geographic position so departures and
// arrivals visibly line up with the runways. Coordinates from airport runway-end
// data for KSJC.

export interface Runway {
  leIdent: string;
  heIdent: string;
  le: [number, number]; // [lat, lon]
  he: [number, number];
  widthFt: number;
}

export interface Airport {
  icao: string;
  name: string;
  runways: Runway[];
}

export const SJC: Airport = {
  icao: "KSJC",
  name: "SJC",
  runways: [
    { leIdent: "12L", heIdent: "30R", le: [37.37499447222222, -121.9401771388889], he: [37.352259, -121.9152558888889], widthFt: 150 },
    { leIdent: "12R", heIdent: "30L", le: [37.37372961111111, -121.94198880555555], he: [37.3509935, -121.91706755555556], widthFt: 150 },
  ],
};

/** Airports drawn on the map (currently just SJC; easy to extend). */
export const AIRPORTS: Airport[] = [SJC];
