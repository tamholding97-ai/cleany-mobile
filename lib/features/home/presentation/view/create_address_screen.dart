import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/helper/locale_helper.dart';
import 'package:Cleany/features/home/presentation/manager/create_address_zones_controller.dart';
import 'package:Cleany/features/home/presentation/providers/saved_address_providers.dart';
import 'package:Cleany/features/address/domain/use_cases/address_use_cases.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/shared_widgets/custom_filled_button.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:flutter/foundation.dart' show Factory, kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:location/location.dart' as loc;
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Lets the map claim drags (mouse / trackpad / touch) instead of losing them
/// to a parent [ScrollView] or browser scroll on web.
final Set<Factory<OneSequenceGestureRecognizer>> _mapPanGestureRecognizers =
    <Factory<OneSequenceGestureRecognizer>>{
  Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
};

class CreateAddressScreen extends ConsumerStatefulWidget {
  const CreateAddressScreen({super.key});

  @override
  ConsumerState<CreateAddressScreen> createState() =>
      _CreateAddressScreenState();
}

class _CreateAddressScreenState extends ConsumerState<CreateAddressScreen>
    with SingleTickerProviderStateMixin {
  late final CreateAddressZonesController _zonesController;

  final FocusNode addressNode = FocusNode();
  final FocusNode cityNode = FocusNode();
  final FocusNode countryNode = FocusNode();
  final FocusNode nameNode = FocusNode();

  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  static const LatLng _defaultCairo = LatLng(30.0444, 31.2357);
  LatLng? _selectedLocation;
  GoogleMapController? _mapController;
  bool _isLoadingLocation = false;
  late final ValueNotifier<LatLng> _cameraCenter;
  late final AnimationController _pinAnimController;
  late final Animation<double> _pinPulse;

  @override
  void initState() {
    super.initState();
    _zonesController = Get.put(
      CreateAddressZonesController(),
      permanent: false,
    );
    _cameraCenter = ValueNotifier<LatLng>(_selectedLocation ?? _defaultCairo);
    _pinAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pinPulse = CurvedAnimation(
      parent: _pinAnimController,
      curve: Curves.easeInOut,
    );
  }

  void _updateSelectedLocation(LatLng position) {
    setState(() => _selectedLocation = position);
  }

  void _onCameraMove(CameraPosition pos) {
    _cameraCenter.value = pos.target;
  }

  void _confirmCenterLocation() {
    _updateSelectedLocation(_cameraCenter.value);
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      final location = loc.Location();
      var serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          if (mounted) {
            UIHelper.showAlert(
              'create_address_enable_location_service'.tr,
              type: DialogType.warning,
            );
          }
          return;
        }
      }
      var permission = await location.hasPermission();
      if (permission == loc.PermissionStatus.denied) {
        permission = await location.requestPermission();
      }
      if (permission != loc.PermissionStatus.granted) {
        if (mounted) {
          UIHelper.showAlert(
            'create_address_allow_location'.tr,
            type: DialogType.warning,
          );
        }
        return;
      }
      final data = await location.getLocation();
      final lat = data.latitude;
      final lng = data.longitude;
      if (lat == null || lng == null) {
        throw StateError('no coordinates');
      }
      if (mounted) {
        final latLng = LatLng(lat, lng);
        setState(() => _selectedLocation = latLng);
        _cameraCenter.value = latLng;
        _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(latLng, 16),
        );
      }
    } catch (e) {
      if (mounted) {
        UIHelper.showAlert(
          'create_address_location_failed'.trParams({'error': e.toString()}),
          type: DialogType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  @override
  void dispose() {
    if (Get.isRegistered<CreateAddressZonesController>()) {
      Get.delete<CreateAddressZonesController>();
    }
    _mapController?.dispose();
    _cameraCenter.dispose();
    _pinAnimController.dispose();
    addressNode.dispose();
    cityNode.dispose();
    countryNode.dispose();
    nameNode.dispose();
    addressController.dispose();
    cityController.dispose();
    countryController.dispose();
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textDir =
        LocaleHelper.isArabic() ? TextDirection.rtl : TextDirection.ltr;
    final fieldAlign = TextAlign.start;

    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text('create_address_title'.tr)),
      ),
      body: Directionality(
        textDirection: textDir,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'create_address_pick_on_map'.tr,
                  textAlign: fieldAlign,
                  style: const TextStyle(
                    color: Color(0xFF111111),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              const Gap(8),
              Container(
                height: 340,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    width: 1,
                    color: const Color(0xFFF2F2F2),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Obx(() {
                      final loading = _zonesController.isLoadingZones.value;
                      final err = _zonesController.zonesLoadError.value;
                      final markers = <Marker>{..._zonesController.zoneMarkers};
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: _selectedLocation ?? _defaultCairo,
                              zoom: 15,
                            ),
                            gestureRecognizers: _mapPanGestureRecognizers,
                            webGestureHandling: kIsWeb
                                ? WebGestureHandling.greedy
                                : null,
                            onMapCreated: (controller) {
                              _mapController = controller;
                              final initial = _selectedLocation ?? _defaultCairo;
                              _cameraCenter.value = initial;
                            },
                            onCameraMove: _onCameraMove,
                            polygons: _zonesController.polygons.toSet(),
                            markers: markers,
                            zoomControlsEnabled: false,
                            myLocationButtonEnabled: false,
                            scrollGesturesEnabled: true,
                            zoomGesturesEnabled: true,
                            rotateGesturesEnabled: false,
                            tiltGesturesEnabled: false,
                          ),
                          if (loading)
                            ColoredBox(
                              color: Colors.black.withValues(alpha: 0.08),
                              child: const Center(
                                child: SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            ),
                          if (err != null && err.isNotEmpty)
                            Positioned(
                              left: 8,
                              right: 8,
                              bottom: 8,
                              child: Material(
                                color: Colors.orange.shade50,
                                elevation: 1,
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  child: Text(
                                    'create_address_zones_error'
                                        .trParams({'err': err}),
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.orange.shade900,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    }),

                    // Fixed center pin (crosshair pattern).
                    IgnorePointer(
                      child: Center(
                        child: AnimatedBuilder(
                          animation: _pinPulse,
                          builder: (context, _) {
                            final t = _pinPulse.value;
                            final scale = 1.0 + (t * 0.06);
                            final shadowOpacity = 0.18 + (t * 0.10);
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Transform.scale(
                                  scale: scale,
                                  child: const Icon(
                                    Icons.location_pin,
                                    size: 46,
                                    color: AppColor.backGroundColor
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  width: 20 + (t * 8),
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: Colors.black
                                        .withValues(alpha: shadowOpacity),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),

                    Positioned(
                      top: 8,
                      left: 8,
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        elevation: 2,
                        child: InkWell(
                          onTap: _isLoadingLocation ? null : _useCurrentLocation,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_isLoadingLocation)
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                else
                                  const Icon(
                                    Icons.my_location,
                                    size: 20,
                                    color: AppColor.backGroundColor
                                  ),
                                const SizedBox(width: 6),
                                Text(
                                  'create_address_my_location'.tr,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _isLoadingLocation
                                        ? Colors.grey
                                        :  AppColor.backGroundColor
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        elevation: 2,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: () async {
                                final picked = await Navigator.of(context)
                                    .push<LatLng?>(
                                  MaterialPageRoute<LatLng?>(
                                    fullscreenDialog: true,
                                    builder: (_) => _CenterPinMapPickerFullScreen(
                                      initial: _cameraCenter.value,
                                      zonesController: _zonesController,
                                    ),
                                  ),
                                );
                                if (picked != null) {
                                  _cameraCenter.value = picked;
                                  _updateSelectedLocation(picked);
                                  _mapController?.animateCamera(
                                    CameraUpdate.newLatLngZoom(picked, 16),
                                  );
                                }
                              },
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(Icons.fullscreen, size: 20),
                              ),
                            ),
                            Container(
                              height: 1,
                              width: 20,
                              color: Colors.grey.shade300,
                            ),
                            InkWell(
                              onTap: () {
                                _mapController?.animateCamera(
                                  CameraUpdate.zoomIn(),
                                );
                              },
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(Icons.add, size: 20),
                              ),
                            ),
                            Container(
                              height: 1,
                              width: 20,
                              color: Colors.grey.shade300,
                            ),
                            InkWell(
                              onTap: () {
                                _mapController?.animateCamera(
                                  CameraUpdate.zoomOut(),
                                );
                              },
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(8),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(Icons.remove, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Confirm button (captures current center coordinates).
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: ElevatedButton(
                        onPressed: _confirmCenterLocation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:  AppColor.backGroundColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'create_address_use_this_location'.tr,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(8),
              ValueListenableBuilder<LatLng>(
                valueListenable: _cameraCenter,
                builder: (context, center, _) {
                  final selected = _selectedLocation;
                  final show = selected ?? center;
                  return Text(
                    selected == null
                        ? 'create_address_coords_moving'.trParams({
                            'lat': show.latitude.toStringAsFixed(5),
                            'lng': show.longitude.toStringAsFixed(5),
                          })
                        : 'create_address_coords_selected'.trParams({
                            'lat': show.latitude.toStringAsFixed(5),
                            'lng': show.longitude.toStringAsFixed(5),
                          }),
                    textAlign: fieldAlign,
                    style: TextStyle(
                      color: selected == null
                          ? const Color(0xFF666666)
                          :  AppColor.backGroundColor,
                      fontSize: 12,
                      fontWeight:
                          selected == null ? FontWeight.w400 : FontWeight.w700,
                    ),
                  );
                },
              ),
              const Gap(30),
              Text(
                'create_address_enter_name'.tr,
                textAlign: fieldAlign,
                style: const TextStyle(
                  color: Color(0xFF111111),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(8),
              TextField(
                controller: nameController,
                textAlign: fieldAlign,
                textDirection: textDir,
                focusNode: nameNode,
                keyboardType: TextInputType.streetAddress,
                maxLines: 1,
                style: TextStyle(
                  color: const Color(0xFF111111),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.50,
                ),
                decoration: InputDecoration(
                  hintText: 'create_address_name_hint'.tr,
                  hintStyle: TextStyle(
                    color: const Color(0xFF999999),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.50,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFFFFBF6),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  constraints: BoxConstraints(minHeight: 44, maxHeight: 44),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFFF2F2F2),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFFF2F2F2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFF111111),
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(width: 1, color: Colors.red),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(width: 1, color: Colors.red),
                  ),
                ),
              ),
              const Gap(16),
              SizedBox(
                width: 350,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'create_address_phone_label'.tr,
                        style: TextStyle(
                          color: const Color(0xFF111111),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: '*',
                        style: TextStyle(
                          color: const Color(0xFFFF0000),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  textAlign: fieldAlign,
                ),
              ),
              TextField(
                controller: phoneController,
                textAlign: fieldAlign,
                textDirection: textDir,
                keyboardType: TextInputType.phone,
                maxLines: 1,
                style: TextStyle(
                  color: const Color(0xFF111111),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.50,
                ),
                decoration: InputDecoration(
                  hintText: 'create_address_phone_hint'.tr,
                  hintStyle: TextStyle(
                    color: const Color(0xFF999999),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.50,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFFFFBF6),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  constraints: BoxConstraints(minHeight: 44, maxHeight: 44),
                  prefixIcon: Icon(Icons.phone, color: Color(0xFF999999)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFFF2F2F2),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFFF2F2F2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFF111111),
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(width: 1, color: Colors.red),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(width: 1, color: Colors.red),
                  ),
                ),
              ),
              const Gap(16),
              Text(
                'create_address_enter_street'.tr,
                textAlign: fieldAlign,
                style: const TextStyle(
                  color: Color(0xFF111111),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(8),
              TextField(
                controller: addressController,
                textAlign: fieldAlign,
                textDirection: textDir,
                focusNode: addressNode,
                keyboardType: TextInputType.streetAddress,
                maxLines: 1,
                style: TextStyle(
                  color: const Color(0xFF111111),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.50,
                ),
                decoration: InputDecoration(
                  hintText: 'create_address_street_hint'.tr,
                  hintStyle: TextStyle(
                    color: const Color(0xFF999999),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.50,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFFFFBF6),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  constraints: BoxConstraints(minHeight: 44, maxHeight: 44),
                  prefixIcon: Icon(
                    Icons.location_on_outlined,
                    color: Color(0xFF999999),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFFF2F2F2),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFFF2F2F2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFF111111),
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(width: 1, color: Colors.red),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(width: 1, color: Colors.red),
                  ),
                ),
              ),
              const Gap(16),
              Text(
                'create_address_enter_country'.tr,
                textAlign: fieldAlign,
                style: const TextStyle(
                  color: Color(0xFF111111),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(8),
              TextField(
                controller: countryController,
                textAlign: fieldAlign,
                textDirection: textDir,
                focusNode: countryNode,
                keyboardType: TextInputType.text,
                maxLines: 1,
                style: TextStyle(
                  color: const Color(0xFF111111),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.50,
                ),
                decoration: InputDecoration(
                  hintText: 'create_address_country_hint'.tr,
                  hintStyle: TextStyle(
                    color: const Color(0xFF999999),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.50,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFFFFBF6),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  constraints: BoxConstraints(minHeight: 44, maxHeight: 44),
                  prefixIcon: Icon(
                    Icons.flag_outlined,
                    color: Color(0xFF999999),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFFF2F2F2),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFFF2F2F2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFF111111),
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(width: 1, color: Colors.red),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(width: 1, color: Colors.red),
                  ),
                ),
              ),
              const Gap(16),
              Text(
                'create_address_enter_city'.tr,
                textAlign: fieldAlign,
                style: const TextStyle(
                  color: Color(0xFF111111),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(8),
              TextField(
                controller: cityController,
                textAlign: fieldAlign,
                textDirection: textDir,
                focusNode: cityNode,
                keyboardType: TextInputType.text,
                maxLines: 1,
                style: TextStyle(
                  color: const Color(0xFF111111),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.50,
                ),
                decoration: InputDecoration(
                  hintText: 'create_address_city_hint'.tr,
                  hintStyle: TextStyle(
                    color: const Color(0xFF999999),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.50,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFFFFBF6),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  constraints: BoxConstraints(minHeight: 44, maxHeight: 44),
                  prefixIcon: Icon(
                    Icons.location_city_outlined,
                    color: Color(0xFF999999),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFFF2F2F2),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFFF2F2F2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      width: 1,
                      color: const Color(0xFF111111),
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(width: 1, color: Colors.red),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(width: 1, color: Colors.red),
                  ),
                ),
              ),
              const Gap(16),
          
              Consumer(
                builder: (context, ref, _) {
                  final isLoading = ref.watch(addAddressesProvider);
                  return Center(
                    child: CustomFilledButton(
                      isLoading: isLoading,
                      color: AppColor.backGroundColor,
                      width: 350,
                      text: 'create_address_submit'.tr,
                      onPressed: () async {
                        if (nameController.text.trim().isEmpty) {
                          UIHelper.showAlert(
                            'create_address_validation_name'.tr,
                            type: DialogType.warning,
                          );
                          return;
                        }
                        if (phoneController.text.trim().isEmpty) {
                          UIHelper.showAlert(
                            'create_address_validation_phone'.tr,
                            type: DialogType.warning,
                          );
                          return;
                        }
                        if (addressController.text.trim().isEmpty) {
                          UIHelper.showAlert(
                            'create_address_validation_street'.tr,
                            type: DialogType.warning,
                          );
                          return;
                        }
                        if (countryController.text.trim().isEmpty) {
                          UIHelper.showAlert(
                            'create_address_validation_country'.tr,
                            type: DialogType.warning,
                          );
                          return;
                        }
                        if (cityController.text.trim().isEmpty) {
                          UIHelper.showAlert(
                            'create_address_validation_city'.tr,
                            type: DialogType.warning,
                          );
                          return;
                        }

                        final loc = _selectedLocation ?? _cameraCenter.value;
                        ref.read(addAddressesProvider.notifier).state = true;
                        try {
                          final payload = <String, String>{
                            'name': nameController.text.trim(),
                            'phone': phoneController.text.trim(),
                            'address': addressController.text.trim(),
                            'country': countryController.text.trim(),
                            'city': cityController.text.trim(),
                            'postal_code': '',
                            'latitude': loc.latitude.toString(),
                            'longitude': loc.longitude.toString(),
                          };
                          final res = await getIt<CreateSavedAddressUseCase>()
                              .call(payload);
                          if (!context.mounted) return;
                          res.fold(
                            (f) => UIHelper.showAlert(
                              f.message,
                              type: DialogType.error,
                            ),
                            (_) {
                              ref.invalidate(fetchSavedAddressesProvider);
                              Navigator.of(context).pop();
                            },
                          );
                        } catch (e) {
                          if (context.mounted) {
                            UIHelper.showAlert(
                              e.toString(),
                              type: DialogType.error,
                            );
                          }
                        } finally {
                          if (context.mounted) {
                            ref.read(addAddressesProvider.notifier).state =
                                false;
                          }
                        }
                      },
                    ),
                  );
                },
              ),
              const Gap(20),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _CenterPinMapPickerFullScreen extends StatefulWidget {
  const _CenterPinMapPickerFullScreen({
    required this.initial,
    required this.zonesController,
  });

  final LatLng initial;
  final CreateAddressZonesController zonesController;

  @override
  State<_CenterPinMapPickerFullScreen> createState() =>
      _CenterPinMapPickerFullScreenState();
}

class _CenterPinMapPickerFullScreenState
    extends State<_CenterPinMapPickerFullScreen>
    with SingleTickerProviderStateMixin {
  GoogleMapController? _controller;
  late final ValueNotifier<LatLng> _center;
  late final AnimationController _pinAnimController;
  late final Animation<double> _pinPulse;

  @override
  void initState() {
    super.initState();
    _center = ValueNotifier<LatLng>(widget.initial);
    _pinAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pinPulse = CurvedAnimation(
      parent: _pinAnimController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    _center.dispose();
    _pinAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor:  AppColor.backGroundColor,
        foregroundColor: Colors.white,
        title: Text('create_address_map_picker_title'.tr),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_center.value),
            child: Text(
              'create_address_confirm'.tr,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: widget.initial,
              zoom: 16,
            ),
            gestureRecognizers: _mapPanGestureRecognizers,
            webGestureHandling: kIsWeb
                ? WebGestureHandling.greedy
                : null,
            onMapCreated: (c) => _controller = c,
            onCameraMove: (pos) => _center.value = pos.target,
            polygons: widget.zonesController.polygons.toSet(),
            markers: {...widget.zonesController.zoneMarkers},
            zoomControlsEnabled: false,
            myLocationButtonEnabled: false,
            scrollGesturesEnabled: true,
            zoomGesturesEnabled: true,
            rotateGesturesEnabled: false,
            tiltGesturesEnabled: false,
          ),
          IgnorePointer(
            child: Center(
              child: AnimatedBuilder(
                animation: _pinPulse,
                builder: (context, _) {
                  final t = _pinPulse.value;
                  final scale = 1.0 + (t * 0.06);
                  final shadowOpacity = 0.18 + (t * 0.10);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.scale(
                        scale: scale,
                        child: const Icon(
                          Icons.location_pin,
                          size: 54,
                          color: AppColor.backGroundColor
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        width: 24 + (t * 10),
                        height: 7,
                        decoration: BoxDecoration(
                          color:
                              Colors.black.withValues(alpha: shadowOpacity),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: SafeArea(
              top: false,
              child: Material(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: ValueListenableBuilder<LatLng>(
                    valueListenable: _center,
                    builder: (context, v, _) => Text(
                      '${v.latitude.toStringAsFixed(5)}, ${v.longitude.toStringAsFixed(5)}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}