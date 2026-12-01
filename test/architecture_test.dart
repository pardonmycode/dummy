import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every `package:` import and export below [directory], as `file -> target`.
/// Own files are shown without `package:widgetly/`.
List<(String file, String target)> _imports(String directory) {
  final directive = RegExp(
    '''^(?:import|export)\\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );
  return [
    for (final file in Directory(directory).listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        for (final match in directive.allMatches(file.readAsStringSync()))
          (
            file.path.replaceAll(r'\', '/'),
            match.group(1)!.replaceFirst('package:widgetly/', ''),
          ),
  ];
}

void _expectNoImports(
  String directory,
  bool Function(String file, String target) isForbidden,
) {
  final imports = _imports(directory);
  expect(imports, isNotEmpty, reason: '$directory was moved or is empty');
  expect([
    for (final (file, target) in imports)
      if (isForbidden(file, target)) '$file -> $target',
  ], isEmpty);
}

void main() {
  test('own files are imported with package:widgetly/', () {
    // The other rules only understand this form. Generated l10n is excluded.
    _expectNoImports(
      'lib',
      (file, target) =>
          !file.startsWith('lib/generated/') &&
          target.endsWith('.dart') &&
          target.startsWith('.'),
    );
  });

  test('core knows neither the features nor the app', () {
    _expectNoImports(
      'lib/core',
      (_, target) =>
          target.startsWith('features/') || target.startsWith('app/'),
    );
  });

  test('features do not know the app', () {
    _expectNoImports(
      'lib/features',
      (_, target) => target.startsWith('app/'),
    );
  });

  test('widgets do not know other features', () {
    _expectNoImports(
      'lib/features/widgets',
      (_, target) =>
          target.startsWith('features/') &&
          !target.startsWith('features/widgets/'),
    );
  });

  test('widget types know only themselves and widgets/core', () {
    _expectNoImports(
      'lib/features/widgets/types',
      (_, target) =>
          target.startsWith('features/') &&
          !target.startsWith('features/widgets/core/') &&
          !target.startsWith('features/widgets/types/'),
    );
  });

  test('data and application do not know the UI', () {
    _expectNoImports(
      'lib/features',
      (file, target) =>
          (file.contains('/data/') || file.contains('/application/')) &&
          target.contains('/ui/'),
    );
  });

  test('data does not know application', () {
    _expectNoImports(
      'lib/features',
      (file, target) =>
          file.contains('/data/') && target.contains('/application/'),
    );
  });

  test('UI and widget types use neither HTTP nor storage directly', () {
    _expectNoImports(
      'lib/features',
      (file, target) =>
          (file.contains('/ui/') || file.contains('/types/')) &&
          (target.startsWith('package:http/') ||
              target.startsWith('package:shared_preferences/') ||
              target.startsWith('package:flutter_secure_storage/')),
    );
  });
}
