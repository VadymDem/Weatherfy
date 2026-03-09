String getClimateZone(double latitude) {
  if (latitude > 66.5) return 'arctic';
  if (latitude > 60.0) return 'subarctic';
  if (latitude > 40.0) return 'temperate_north';
  if (latitude > 30.0) return 'subtropical_north';
  if (latitude > 20.0) return 'tropical_north';
  if (latitude > 10.0) return 'subequatorial_north';
  if (latitude >= -10.0) return 'equatorial';
  if (latitude >= -20.0) return 'subequatorial_south';
  if (latitude >= -30.0) return 'tropical_south';
  if (latitude >= -40.0) return 'subtropical_south';
  if (latitude >= -60.0) return 'temperate_south';
  if (latitude >= -66.5) return 'subantarctic';
  return 'antarctic';
}
