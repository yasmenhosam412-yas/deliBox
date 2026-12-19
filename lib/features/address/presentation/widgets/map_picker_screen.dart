import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../../core/resources/color_manager.dart';
import '../../../../../core/resources/styles_manager.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen>
    with WidgetsBindingObserver {
  static const LatLng _fallback = LatLng(30.0444, 31.2357);

  LatLng selectedLocation = _fallback;
  GoogleMapController? _mapController;
  bool isLoading = true;
  bool _hasLocationPermission = false;
  bool _awaitingSettingsReturn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _goToCurrentLocation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _mapController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _awaitingSettingsReturn) {
      _awaitingSettingsReturn = false;
      _goToCurrentLocation();
    }
  }

  Future<void> _goToCurrentLocation() async {
    if (mounted) setState(() => isLoading = true);

    final position = await _resolveCurrentPosition();
    if (!mounted) return;

    final target = position == null
        ? selectedLocation
        : LatLng(position.latitude, position.longitude);

    setState(() {
      selectedLocation = target;
      isLoading = false;
    });

    await _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: target, zoom: 16),
      ),
    );
  }

  Future<bool> _ensureLocationReady() async {
    var serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      final opened = await _promptEnableLocation(
        title: 'تشغيل الموقع',
        message:
            'خدمة الموقع متوقفة على جهازك. فعّلها من الإعدادات حتى نتمكن من تحديد موقعك.',
        openSettings: Geolocator.openLocationSettings,
      );
      if (!opened || !mounted) return false;
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      if (!mounted) return false;
      await _showInfoDialog(
        title: 'إذن الموقع مطلوب',
        message: 'لن نتمكن من عرض موقعك الحالي بدون السماح بالوصول إلى الموقع.',
      );
      return false;
    }

    if (permission == LocationPermission.deniedForever) {
      final opened = await _promptEnableLocation(
        title: 'إذن الموقع معطّل',
        message:
            'تم رفض إذن الموقع بشكل دائم. افتح إعدادات التطبيق وفعّل إذن الموقع.',
        openSettings: Geolocator.openAppSettings,
      );
      if (!opened || !mounted) return false;
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return false;
      }
    }

    _hasLocationPermission = true;
    return true;
  }

  Future<bool> _promptEnableLocation({
    required String title,
    required String message,
    required Future<bool> Function() openSettings,
  }) async {
    if (!mounted) return false;

    final shouldOpen = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            title,
            style: getBoldStyle(fontSize: 18, color: ColorManager.gradientDark),
          ),
          content: Text(
            message,
            style: getRegularStyle(fontSize: 14, color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                'لاحقاً',
                style: getBoldStyle(fontSize: 14, color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                'فتح الإعدادات',
                style: getBoldStyle(
                  fontSize: 14,
                  color: ColorManager.gradientDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (shouldOpen != true) return false;

    _awaitingSettingsReturn = true;
    return openSettings();
  }

  Future<void> _showInfoDialog({
    required String title,
    required String message,
  }) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            title,
            style: getBoldStyle(fontSize: 18, color: ColorManager.gradientDark),
          ),
          content: Text(
            message,
            style: getRegularStyle(fontSize: 14, color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'حسناً',
                style: getBoldStyle(
                  fontSize: 14,
                  color: ColorManager.gradientDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Position?> _resolveCurrentPosition() async {
    try {
      final ready = await _ensureLocationReady();
      if (!ready) return null;

      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 8),
          ),
        ).then((fresh) {
          if (!mounted) return;
          final refined = LatLng(fresh.latitude, fresh.longitude);
          selectedLocation = refined;
          _mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(target: refined, zoom: 16),
            ),
          );
        }).catchError((_) {});
        return lastKnown;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: selectedLocation, zoom: 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "اختر الموقع على الخريطة",
          style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: ColorManager.gradientDark,
              ),
            )
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: selectedLocation,
                    zoom: 16,
                  ),
                  onMapCreated: _onMapCreated,
                  onCameraMove: (position) {
                    selectedLocation = position.target;
                  },
                  myLocationEnabled: _hasLocationPermission,
                  myLocationButtonEnabled: _hasLocationPermission,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                  compassEnabled: true,
                ),
                const Center(
                  child: Icon(Icons.location_pin, size: 45, color: Colors.red),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 24.h +
                      110.h +
                      MediaQueryData.fromView(View.of(context)).padding.bottom,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorManager.gradientDark,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context, selectedLocation);
                    },
                    child: Text(
                      "تأكيد هذا الموقع",
                      style: getBoldStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
