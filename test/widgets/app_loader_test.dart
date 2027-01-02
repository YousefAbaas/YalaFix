import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/l10n/generated/app_localizations.dart';
import 'package:yalafix/loading.dart';
import 'package:yalafix/widgets/ai_energy_visualizer.dart';

Widget _app({bool reduceMotion = false}) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: child!,
  ),
  home: const Scaffold(body: Center(child: AppLoader())),
);

void main() {
  testWidgets('the full-screen energy loader announces Loading', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: AppLoadingView()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    expect(find.byType(AiEnergyVisualizer), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the gear turns and announces "Loading"', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.hasRunningAnimations, isTrue);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('reduce motion keeps the gear still', (tester) async {
    await tester.pumpWidget(_app(reduceMotion: true));
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.hasRunningAnimations, isFalse);
    expect(find.byType(AppLoader), findsOneWidget);
  });
}
