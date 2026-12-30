import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/close_keyboard.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final phones = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });
  bool iPhone() => defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> open(WidgetTester t, {VoidCallback? pressed}) async {
    await t.pumpWidget(
      MaterialApp(
        builder: (_, app) => CloseKeyboard(child: app!),
        home: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  keyboardDismissBehavior: CloseKeyboard.onPull,
                  children: [for (var i = 0; i < 50; i++) Text('Line $i')],
                ),
              ),
              const TextField(),
              TextButton(onPressed: pressed, child: const Text('Send')),
            ],
          ),
        ),
      ),
    );
    await t.showKeyboard(find.byType(TextField));
    expect(t.testTextInput.isVisible, isTrue);
  }

  testWidgets('a tap next to the text closes it on an iPhone', (t) async {
    await open(t);
    await t.tap(find.text('Line 3'));
    await t.pump();
    expect(t.testTextInput.isVisible, !iPhone());
  }, variant: phones);

  testWidgets('pulling the list closes it on an iPhone', (t) async {
    await open(t);
    await t.drag(find.text('Line 3'), const Offset(0, -60));
    await t.pump();
    expect(t.testTextInput.isVisible, !iPhone());
  }, variant: phones);

  testWidgets('buttons and the text field keep their taps', (t) async {
    var sent = 0;
    await open(t, pressed: () => sent++);
    await t.tap(find.text('Send'));
    await t.tap(find.byType(TextField));
    await t.pump();
    expect(sent, 1);
    expect(t.testTextInput.isVisible, isTrue);
  }, variant: phones);
}
