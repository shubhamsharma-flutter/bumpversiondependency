/// Supported semantic version bump types.
enum BumpType { major, minor, patch, build }

/// Parses a `version: x.y.z+N` line and returns the bumped version string.
///
/// Throws [FormatException] if [line] doesn't contain a valid version.
String bumpVersionLine(String line, BumpType type) {
  final match = RegExp(r'(\d+)\.(\d+)\.(\d+)\+(\d+)').firstMatch(line);
  if (match == null) {
    throw FormatException('No valid "x.y.z+N" version found in: $line');
  }

  var major = int.parse(match.group(1)!);
  var minor = int.parse(match.group(2)!);
  var patch = int.parse(match.group(3)!);
  var build = int.parse(match.group(4)!);

  switch (type) {
    case BumpType.major:
      major++;
      minor = 0;
      patch = 0;
      break;
    case BumpType.minor:
      minor++;
      patch = 0;
      break;
    case BumpType.patch:
      patch++;
      break;
    case BumpType.build:
      break;
  }

  build++; // build number always increments

  return '$major.$minor.$patch+$build';
}

/// Reads [lines] (from a pubspec.yaml), finds the version line, bumps it
/// per [type], and returns the updated list of lines along with the new
/// version string.
({List<String> lines, String newVersion}) bumpPubspecLines(
  List<String> lines,
  BumpType type,
) {
  final index = lines.indexWhere(
    (l) => RegExp(r'^version:\s*\d+\.\d+\.\d+\+\d+').hasMatch(l.trim()),
  );

  if (index == -1) {
    throw FormatException('Could not find a "version: x.y.z+N" line.');
  }

  final newVersion = bumpVersionLine(lines[index], type);
  final updated = List<String>.from(lines);
  updated[index] = 'version: $newVersion';

  return (lines: updated, newVersion: newVersion);
}

/// Converts a command-line bump name to a [BumpType].
///
/// Throws [ArgumentError] when [value] is not `major`, `minor`, `patch`, or
/// `build`.
BumpType bumpTypeFromString(String value) {
  switch (value) {
    case 'major':
      return BumpType.major;
    case 'minor':
      return BumpType.minor;
    case 'patch':
      return BumpType.patch;
    case 'build':
      return BumpType.build;
    default:
      throw ArgumentError(
          'Unknown bump type "$value". Use: major|minor|patch|build');
  }
}
