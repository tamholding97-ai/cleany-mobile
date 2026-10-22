import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Placeholder for future delivery-zone overlays. Map UIs work with empty sets.
class CreateAddressZonesController extends GetxController {
  final RxBool isLoadingZones = false.obs;
  final RxnString zonesLoadError = RxnString();
  final RxList<Polygon> polygons = <Polygon>[].obs;
  final RxSet<Marker> zoneMarkers = <Marker>{}.obs;
}
