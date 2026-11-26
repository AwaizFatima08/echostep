import 'package:echosteps/core/theme.dart';
import 'package:echosteps/widgets/effects.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every scene is bundled', () async {
    for (final path in [Scenes.hub, Scenes.steps, Scenes.animals]) {
      expect((await rootBundle.load(path)).lengthInBytes, greaterThan(0), reason: path);
    }
  });

  Widget host({required bool calm}) => MaterialApp(
    home: Backdrop(calm: calm, scene: Scenes.hub, child: const SizedBox()),
  );

  testWidgets('the painted scene shows outside calm mode', (tester) async {
    await tester.pumpWidget(host(calm: false));
    expect(find.byKey(const ValueKey('backdrop-scene')), findsOneWidget);
  });

  testWidgets('calm mode keeps the screen plain', (tester) async {
    await tester.pumpWidget(host(calm: true));
    expect(find.byKey(const ValueKey('backdrop-scene')), findsNothing);
  });
}
