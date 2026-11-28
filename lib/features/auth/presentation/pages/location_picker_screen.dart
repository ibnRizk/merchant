import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/services/location/device_location_service.dart';
import '../../../../core/services/maps/maps_availability.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/primary_button.dart';
import '../widgets/auth_app_bar.dart';

/// Full-screen map with a fixed centre pin. The merchant pans the map under
/// the pin; "confirm" pops the route with the pin's [LatLng].
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({
    super.key,
    required this.locationService,
    required this.mapsAvailability,
    this.initialLocation,
  });

  /// Zone 7 (Mansoura), the zone new stores register in.
  static const LatLng defaultLocation = LatLng(31.0300, 31.3850);

  /// Previously picked location, if the merchant is changing it.
  final LatLng? initialLocation;

  final DeviceLocationService locationService;

  /// Gate for the map: on iOS creating one without an API key closes the app.
  final MapsAvailability mapsAvailability;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  static const double _initialZoom = 15;

  // Owned and disposed by the GoogleMap widget itself.
  GoogleMapController? _mapController;

  late final Future<bool> _mapAvailable = widget.mapsAvailability
      .isConfigured();

  // Notifiers rather than setState: onCameraMove fires every frame while
  // dragging, and only the label / button need to rebuild — never the map.
  late final ValueNotifier<LatLng> _target = ValueNotifier<LatLng>(
    widget.initialLocation ?? LocationPickerScreen.defaultLocation,
  );
  final ValueNotifier<bool> _isGettingLocation = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _target.dispose();
    _isGettingLocation.dispose();
    super.dispose();
  }

  Future<void> _goToCurrentLocation() async {
    _isGettingLocation.value = true;
    final DeviceLocationResult result = await widget.locationService
        .currentLocation();
    // The merchant may have left while waiting for a fix.
    if (!mounted) return;
    _isGettingLocation.value = false;

    switch (result) {
      case DeviceLocationFound(:final double latitude, :final double longitude):
        final LatLng target = LatLng(latitude, longitude);
        _target.value = target;
        unawaited(
          _mapController?.animateCamera(CameraUpdate.newLatLng(target)),
        );
      case DeviceLocationServiceDisabled():
        showToast(Strings.locationServiceDisabled, kind: ToastKind.warning);
        unawaited(widget.locationService.openLocationSettings());
      case DeviceLocationPermissionDenied():
        showToast(Strings.locationPermissionDenied, kind: ToastKind.warning);
      case DeviceLocationPermissionDeniedForever():
        showToast(
          Strings.locationPermissionDeniedForever,
          kind: ToastKind.warning,
        );
        unawaited(widget.locationService.openAppSettings());
      case DeviceLocationUnavailable():
        showToast(Strings.locationUnavailable, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AuthAppBar(),
      body: FutureBuilder<bool>(
        future: _mapAvailable,
        builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
          final bool? available = snapshot.data;
          return Column(
            children: <Widget>[
              Expanded(
                child: switch (available) {
                  null => Center(
                    child: CircularProgressIndicator(color: colors.primary),
                  ),
                  false => const _MapUnavailableView(),
                  true => _buildMap(colors),
                },
              ),
              _buildFooter(colors, available),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMap(AppColors colors) {
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: _target.value,
            zoom: _initialZoom,
          ),
          onMapCreated: (GoogleMapController controller) =>
              _mapController = controller,
          onCameraMove: (CameraPosition position) =>
              _target.value = position.target,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
        ),
        // Lifted by half its height so the pin's tip marks the centre.
        IgnorePointer(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 44),
            child: Icon(Icons.location_on, size: 44, color: colors.primary),
          ),
        ),
        Positioned(
          bottom: 16,
          right: 16,
          child: ValueListenableBuilder<bool>(
            valueListenable: _isGettingLocation,
            builder: (_, bool isGetting, __) => FloatingActionButton(
              heroTag: 'myLocation',
              onPressed: isGetting ? null : _goToCurrentLocation,
              backgroundColor: colors.surface,
              foregroundColor: colors.primary,
              child: isGetting
                  ? const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Icon(Icons.my_location),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(AppColors colors, bool? available) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (available ?? false) ...<Widget>[
              Text(
                Strings.moveMapToPlacePin,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.5,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              ValueListenableBuilder<LatLng>(
                valueListenable: _target,
                builder: (_, LatLng target, __) => Text(
                  formatLatLng(target),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            switch (available) {
              // Without a map there is no pin, so nothing to confirm.
              false => PrimaryButton(
                label: Strings.cancel,
                onPressed: () => context.pop(),
              ),
              _ => PrimaryButton(
                label: Strings.confirmLocation,
                isLoading: available == null,
                onPressed: () => context.pop<LatLng>(_target.value),
              ),
            },
          ],
        ),
      ),
    );
  }
}

class _MapUnavailableView extends StatelessWidget {
  const _MapUnavailableView();

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.map_outlined, size: 48, color: colors.textSecondary),
            const SizedBox(height: 12),
            Text(
              Strings.mapUnavailable,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `31.030000, 31.385000` — 6 decimals is ~0.1 m, plenty for a storefront.
String formatLatLng(LatLng latLng) =>
    '${latLng.latitude.toStringAsFixed(6)}, '
    '${latLng.longitude.toStringAsFixed(6)}';
