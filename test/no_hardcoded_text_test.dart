// Phase 5 of docs/todo/TODO_Review.md: user-facing text comes from the ARB
// files. This test works like a lint rule: it fails on `Text('Some words')`
// in the app code. Values such as `Text('$steps ${l10n.stepsLabel}')` are fine.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no hard-coded words in Text widgets', () {
    final hardCoded = RegExp(r"""Text\(\s*['"][^'"$]*[A-Za-zÄÖÜäöüß]{2}""");
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !f.path.contains('/generated/'))
        .where((f) => !f.path.endsWith('.g.dart') && !f.path.endsWith('.freezed.dart'));
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trimLeft().startsWith('//')) continue;
        if (hardCoded.hasMatch(line)) offenders.add('${file.path}:${i + 1}: ${line.trim()}');
      }
    }
    expect(offenders, isEmpty, reason: 'Move these texts to lib/l10n/*.arb');
  });
}
