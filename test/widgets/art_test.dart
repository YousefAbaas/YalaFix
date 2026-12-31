import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/animations.dart';
import 'package:yalafix/art.dart';

Widget _wrap(Widget child, {bool reduceMotion = false}) => MaterialApp(
  builder: (context, c) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: c!,
  ),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('EmptyState shows its message', (tester) async {
    await tester.pumpWidget(_wrap(const EmptyState('Nothing here yet')));
    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  testWidgets('SuccessBadge plays once and settles', (tester) async {
    await tester.pumpWidget(_wrap(const SuccessBadge()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('SuccessBadge renders immediately with reduce motion', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const SuccessBadge(), reduceMotion: true));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('BlueprintBackground builds without layout errors', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const SizedBox(
      width: 300,
      height: 500,
      child: BlueprintBackground(),
    )));
    expect(find.byType(BlueprintBackground), findsOneWidget);
  });
}
