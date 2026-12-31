import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/animations.dart';
import 'package:yalafix/widgets.dart';

Widget _app(Widget child, {bool reduce = false}) => MaterialApp(
  builder: (context, c) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
    child: c!,
  ),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('CountUp ends on its value', (tester) async {
    await tester.pumpWidget(_app(const CountUp(7)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('7'), findsNothing, reason: 'still counting');
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('CountUp shows the value at once with reduce motion', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const CountUp(7), reduce: true));
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('AuthAlert shows its message and settles', (tester) async {
    await tester.pumpWidget(_app(const AuthAlert('Something is wrong')));
    await tester.pumpAndSettle();
    expect(find.text('Something is wrong'), findsOneWidget);
  });

  testWidgets('appRoute pushes and pops with the depth transition', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                appRoute<void>(const Scaffold(body: Text('second page'))),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('second page'), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.text('second page'), findsNothing);
  });

  testWidgets('PopIn builds its child', (tester) async {
    await tester.pumpWidget(_app(const PopIn(child: Text('logo'))));
    await tester.pumpAndSettle();
    expect(find.text('logo'), findsOneWidget);
  });
}
