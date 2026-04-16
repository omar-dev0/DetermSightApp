import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/entities/navigation_instruction.dart';
import 'direction_overlay_banner.dart';

/// Map strip with a stacked directions card (Google Maps–style).
class MapsWithDirectionsStack extends StatelessWidget {
  const MapsWithDirectionsStack({super.key, required this.instructions});

  final List<NavigationInstruction> instructions;

  static const LatLng _fallbackTarget = LatLng(37.4219999, -122.0840575);

  @override
  Widget build(BuildContext context) {
    final primary = instructions.isNotEmpty ? instructions.first : null;

    return Semantics(
      container: true,
      label: 'Map and directions area',
      child: Stack(
        fit: StackFit.expand,
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: _fallbackTarget,
              zoom: 16,
            ),
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
          ),
          if (primary != null)
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: DirectionOverlayBanner(instruction: primary),
            ),
        ],
      ),
    );
  }
}
