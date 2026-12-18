import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Screens and app widgets take colours, type sizes and spacing from the theme
/// (FormaRoles, AppType/ScoreText, AppSpace) — design-system/UI_PLAN.md, Phase D.
/// lib/ui and lib/theme are the design system itself and are not checked.
///
/// A line can opt out with a `// literal-ok: <reason>` comment.
void main() {
  final rules = <String, RegExp>{
    'colour literal (use FormaRoles)': RegExp(r'Color\(0x'),
    'font size (use a text theme or ScoreText style)': RegExp(r'fontSize:'),
    'EdgeInsets (use EdgeInsetsDirectional + AppSpace)': RegExp(r'EdgeInsets\.(?!zero\b)'),
  };

  test('no hard-coded colours, font sizes or spacing in screens and widgets', () {
    final problems = <String>[];
    for (final dir in ['lib/screens', 'lib/widgets', 'lib/help']) {
      for (final file in Directory(dir).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (line.contains('// literal-ok')) continue;
          for (final MapEntry(key: what, value: re) in rules.entries) {
            if (re.hasMatch(line)) problems.add('${file.path.replaceAll(r'\', '/')}:${i + 1}: $what\n    ${line.trim()}');
          }
        }
      }
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}
