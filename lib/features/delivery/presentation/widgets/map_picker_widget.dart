import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:kissanfresh/core/observable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:kissanfresh/core/utils/app_theme.dart';
import 'package:kissanfresh/features/delivery/application/address_controller.dart';

class MapPickerWidget extends ConsumerStatefulWidget {
  final AddressController controller;

  const MapPickerWidget({super.key, required this.controller});

  @override
  ConsumerState<MapPickerWidget> createState() => _MapPickerWidgetState();
}

class _MapPickerWidgetState extends ConsumerState<MapPickerWidget> {
  late CameraPosition _initialPosition;

  @override
  void initState() {
    super.initState();
    _initialPosition = CameraPosition(
      target: widget.controller.selectedLocation.value,
      zoom: 15.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return FieldBuilder(() {
      final controller = ref.read(addressControllerProvider);
      controller.changes.value;
      return GoogleMap(
        key: const ValueKey('map_picker_stable'),
        style: isDarkMode ? AppTheme.darkMapStyle : null,
        onMapCreated: controller.onMapCreated,
        initialCameraPosition: _initialPosition,
        onTap: controller.onMapTap,
        markers: {
          Marker(
            markerId: const MarkerId('selected-location'),
            position: controller.selectedLocation.value,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
          ),
        },
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        compassEnabled: true,
        mapToolbarEnabled: false,
        mapType: MapType.normal,
      );
    });
  }
}
