import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'l10n/l10n.dart';

/// Interactive map to choose a location: pan and pinch, tap to drop the pin,
/// zoom buttons and a "my location" button (the parent decides how to locate).
///
/// Tiles are the CARTO "Voyager" basemap built on OpenStreetMap data.
class LocationPicker extends StatefulWidget {
  final LatLng? value;
  final ValueChanged<LatLng> onChanged;
  final VoidCallback? onLocate;
  final double height;

  const LocationPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.onLocate,
    this.height = 280,
  });

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  static const _fallbackCenter = LatLng(34.7324, 36.7137); // Homs
  static const _pinColor = Color(0xFFEA4335);

  final _controller = MapController();

  /// Widget tests must not hit the network.
  static final bool _underTest =
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void didUpdateWidget(LocationPicker old) {
    super.didUpdateWidget(old);
    final v = widget.value;
    if (v != null && v != old.value) {
      _controller.move(v, math_max(_controller.camera.zoom, 16));
    }
  }

  double math_max(double a, double b) => a > b ? a : b;

  void _zoom(double delta) {
    final camera = _controller.camera;
    _controller.move(camera.center, (camera.zoom + delta).clamp(3, 19));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pin = widget.value;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCenter: pin ?? _fallbackCenter,
                initialZoom: pin == null ? 13 : 16,
                minZoom: 3,
                maxZoom: 19,
                interactionOptions: InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onTap: (_, point) => widget.onChanged(point),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  userAgentPackageName: 'com.yalafix.yalafix',
                  retinaMode: RetinaMode.isHighDensity(context),
                  tileProvider: _underTest ? _BlankTiles() : null,
                ),
                if (pin != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: pin,
                        width: 48,
                        height: 56,
                        alignment: Alignment.topCenter,
                        child: Icon(
                          Icons.location_on,
                          size: 48,
                          color: _pinColor,
                          shadows: [
                            Shadow(color: Color(0x55000000), blurRadius: 6),
                          ],
                        ),
                      ),
                    ],
                  ),
                RichAttributionWidget(
                  alignment: AttributionAlignment.bottomLeft,
                  attributions: [
                    TextSourceAttribution('© OpenStreetMap contributors © CARTO'),
                  ],
                ),
              ],
            ),
            PositionedDirectional(
              end: 10,
              top: 10,
              child: Column(
                children: [
                  _MapButton(
                    icon: Icons.add,
                    label: l.zoomIn,
                    onTap: () => _zoom(1),
                  ),
                  SizedBox(height: 8),
                  _MapButton(
                    icon: Icons.remove,
                    label: l.zoomOut,
                    onTap: () => _zoom(-1),
                  ),
                  if (widget.onLocate != null) ...[
                    SizedBox(height: 8),
                    _MapButton(
                      icon: Icons.my_location,
                      label: l.useCurrentLocation,
                      onTap: widget.onLocate!,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MapButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Material(
      color: Colors.white,
      elevation: 2,
      shape: CircleBorder(),
      child: InkWell(
        customBorder: CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: ExcludeSemantics(
            child: Icon(icon, size: 22, color: Color(0xFF5F6368)),
          ),
        ),
      ),
    ),
  );
}

final _transparentPixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

/// Tiles for widget tests: transparent, no network.
class _BlankTiles extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(_transparentPixel);
}
