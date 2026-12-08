/// Minimal semantic-version comparison for the force-update gate.
///
/// Handles `major.minor.patch`, an optional `+build` suffix (ignored) and
/// an optional `-prerelease` suffix (ignored). Missing or non-numeric
/// segments count as 0, so malformed Remote Config values can never crash
/// the gate — they simply compare as very old versions.
List<int> parseVersion(String version) {
  final core = version.trim().split('+').first.split('-').first;
  if (core.isEmpty) {
    return const <int>[0, 0, 0];
  }
  final parts = core
      .split('.')
      .map((segment) => int.tryParse(segment.trim()) ?? 0)
      .toList();
  while (parts.length < 3) {
    parts.add(0);
  }
  return parts;
}

/// Returns a negative number if [a] < [b], 0 if equal, positive if [a] > [b].
int compareVersions(String a, String b) {
  final left = parseVersion(a);
  final right = parseVersion(b);
  final length = left.length > right.length ? left.length : right.length;
  for (var i = 0; i < length; i++) {
    final l = i < left.length ? left[i] : 0;
    final r = i < right.length ? right[i] : 0;
    if (l != r) {
      return l.compareTo(r);
    }
  }
  return 0;
}

bool isVersionLessThan(String version, String other) =>
    compareVersions(version, other) < 0;
