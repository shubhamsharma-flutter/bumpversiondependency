import 'dart:io';

import 'package:args/args.dart';
import 'package:bump_version/bump_version.dart';

void main(List<String> arguments) {
  final parser = ArgParser()
    ..addOption(
      'file',
      abbr: 'f',
      defaultsTo: 'pubspec.yaml',
      help: 'Path to the pubspec.yaml file to bump.',
    )
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show usage.');

  final results = parser.parse(arguments);

  if (results['help'] as bool) {
    stdout.writeln(
      'Usage: bump_version [major|minor|patch|build] '
      '[-f path/to/pubspec.yaml]',
    );
    stdout.writeln(parser.usage);
    return;
  }

  final positional = results.rest;
  final typeArg = positional.isNotEmpty ? positional.first : 'build';

  final BumpType type;
  try {
    type = bumpTypeFromString(typeArg);
  } on ArgumentError catch (e) {
    stderr.writeln(e.message);
    exit(64);
  }

  final path = results['file'] as String;
  final file = File(path);

  if (!file.existsSync()) {
    stderr.writeln('File not found: $path');
    exit(66);
  }

  final lines = file.readAsLinesSync();

  try {
    final result = bumpPubspecLines(lines, type);
    file.writeAsStringSync('${result.lines.join('\n')}\n');
    stdout.writeln('Version bumped to ${result.newVersion}');
  } on FormatException catch (e) {
    stderr.writeln(e.message);
    exit(65);
  }
}
