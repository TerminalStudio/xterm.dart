import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xterm/xterm.dart';

// What the engine hands the hidden input field on desktop.

TextEditingValue _value(String text, [TextRange composing = TextRange.empty]) =>
    TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
      composing: composing,
    );

void _terminal(
  String name,
  Future<void> Function(WidgetTester, List<String>) body,
) {
  testWidgets(name, (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    final sent = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: TerminalView(Terminal(onOutput: sent.add), autofocus: true),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    try {
      await body(tester, sent);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}

void main() {
  Future<void> type(WidgetTester tester, String text,
      [TextRange composing = TextRange.empty]) async {
    tester.testTextInput.updateEditingValue(_value(text, composing));
    await tester.pump();
  }

  _terminal('keys typed faster than the field updates are sent once',
      (tester, sent) async {
    for (final text in ['l', 'ls', 'ls ', 'ls -', 'ls -l', 'ls -ll']) {
      tester.testTextInput.updateEditingValue(_value(text));
    }
    await tester.pump();
    expect(sent.join(), 'ls -ll');
  });

  _terminal('composed text is sent once, when committed', (tester, sent) async {
    await type(tester, 'a');
    await type(tester, 'an', const TextRange(start: 1, end: 2));
    await type(tester, 'ani', const TextRange(start: 1, end: 3));
    expect(sent.join(), 'a');
    await type(tester, 'a你');
    expect(sent.join(), 'a你');
  });

  _terminal('a dead key accent arrives as one letter', (tester, sent) async {
    await type(tester, '´', const TextRange(start: 0, end: 1));
    await type(tester, 'é');
    await type(tester, 'éé');
    expect(sent, ['é', 'é']);
  });

  _terminal('repeated input is all sent', (tester, sent) async {
    await type(tester, 'echo ');
    await type(tester, 'echo echo ');
    expect(sent.join(), 'echo echo ');
  });

  _terminal('clearing a long field repeats nothing', (tester, sent) async {
    final long = 'x' * 1001;
    await type(tester, long);
    // One key typed before the clear landed, then one after it.
    await type(tester, '${long}y');
    await type(tester, 'z');
    expect(sent.join(), '${long}yz');
  });
}
