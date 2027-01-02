import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/widgets/ai_energy_visualizer.dart';

Widget _testApp(Widget child, {bool reduceMotion = false}) => MaterialApp(
  builder: (context, content) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: content!,
  ),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('idle halo renders and animates', (tester) async {
    await tester.pumpWidget(
      _testApp(const AiEnergyVisualizer(size: 120)),
    );

    expect(find.byType(AiEnergyVisualizer), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AiEnergyVisualizer),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 180));
    expect(tester.takeException(), isNull);
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('active core renders without paint exceptions', (tester) async {
    await tester.pumpWidget(
      _testApp(const AiEnergyVisualizer(size: 144, active: true)),
    );

    await tester.pump(const Duration(milliseconds: 240));
    expect(find.byType(AiEnergyVisualizer), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('reduced motion keeps the visualizer static', (tester) async {
    await tester.pumpWidget(
      _testApp(
        const AiEnergyVisualizer(size: 120, active: true),
        reduceMotion: true,
      ),
    );

    expect(find.byType(AiEnergyVisualizer), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });
}
