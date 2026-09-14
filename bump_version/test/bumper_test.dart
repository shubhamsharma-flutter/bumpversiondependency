import 'package:bump_yaml_version/bump_yaml_version.dart';
import 'package:test/test.dart';

void main() {
  group('bumpVersionLine', () {
    test('bumps build number only', () {
      final result = bumpVersionLine('version: 1.2.3+7', BumpType.build);
      expect(result, '1.2.3+8');
    });

    test('bumps patch and resets nothing else', () {
      final result = bumpVersionLine('version: 1.2.3+7', BumpType.patch);
      expect(result, '1.2.4+8');
    });

    test('bumps minor and resets patch', () {
      final result = bumpVersionLine('version: 1.2.3+7', BumpType.minor);
      expect(result, '1.3.0+8');
    });

    test('bumps major and resets minor/patch', () {
      final result = bumpVersionLine('version: 1.2.3+7', BumpType.major);
      expect(result, '2.0.0+8');
    });

    test('throws on invalid line', () {
      expect(
        () => bumpVersionLine('version: not-a-version', BumpType.build),
        throwsFormatException,
      );
    });
  });

  group('bumpPubspecLines', () {
    test('finds and replaces version line among other content', () {
      final lines = [
        'name: my_app',
        'version: 1.0.0+1',
        'environment:',
        '  sdk: ">=3.0.0 <4.0.0"',
      ];
      final result = bumpPubspecLines(lines, BumpType.build);
      expect(result.newVersion, '1.0.0+2');
      expect(result.lines[1], 'version: 1.0.0+2');
      expect(result.lines[0], 'name: my_app'); // unchanged
    });

    test('throws when no version line exists', () {
      expect(
        () => bumpPubspecLines(['name: my_app'], BumpType.build),
        throwsFormatException,
      );
    });
  });

  group('bumpTypeFromString', () {
    test('parses valid values', () {
      expect(bumpTypeFromString('major'), BumpType.major);
      expect(bumpTypeFromString('minor'), BumpType.minor);
      expect(bumpTypeFromString('patch'), BumpType.patch);
      expect(bumpTypeFromString('build'), BumpType.build);
    });

    test('throws on invalid value', () {
      expect(() => bumpTypeFromString('foo'), throwsArgumentError);
    });
  });
}
