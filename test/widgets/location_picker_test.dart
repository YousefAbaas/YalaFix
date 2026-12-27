import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:yalafix/l10n/generated/app_localizations.dart';
import 'package:yalafix/location_picker.dart';

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('tapping the map reports the chosen point', (tester) async {
    LatLng? picked;
    await tester.pumpWidget(
      _app(LocationPicker(value: null, onChanged: (p) => picked = p)),
    );
    await tester.pump();

    await tester.tap(find.byType(FlutterMap));
    // The map waits briefly to tell a tap from a double-tap.
    await tester.pump(const Duration(milliseconds: 500));

    expect(picked, isNotNull);
  });

  testWidgets('shows a pin and the locate button when given a value', (
    tester,
  ) async {
    var located = false;
    await tester.pumpWidget(
      _app(
        LocationPicker(
          value: const LatLng(34.73, 36.71),
          onChanged: (_) {},
          onLocate: () => located = true,
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.location_on), findsOneWidget);
    await tester.tap(find.byIcon(Icons.my_location));
    expect(located, isTrue);
  });
}
