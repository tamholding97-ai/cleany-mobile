import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/core/guest_mode_guard.dart';
import 'package:Cleany/features/home/data/models/available_solots_model.dart';
import 'package:Cleany/features/home/data/models/company_model.dart';
import 'package:Cleany/features/home/presentation/managers/home_provider.dart';
import 'package:Cleany/features/home/presentation/view/checkout_screen.dart';
import 'package:Cleany/features/home/presentation/view/models/checkout_booking_draft.dart';
import 'package:Cleany/features/home/presentation/view/models/service_booking_selection.dart';
import 'package:Cleany/features/home/presentation/view/widgets/available_slots_for_company_widget.dart';
import 'package:Cleany/features/home/presentation/view/widgets/booking_schedule_helpers.dart';
import 'package:Cleany/features/home/presentation/view/widgets/checkout_booking_form_card.dart';
import 'package:Cleany/features/home/presentation/view/widgets/service_selection_addons.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:Cleany/features/order/domain/repo/order_repo.dart';
import 'package:Cleany/features/order/domain/use_case/create_booking_use_case.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'dart:math' show min;

/// Saved UI state when switching between service type chips.
class _ServiceUiDraft {
  const _ServiceUiDraft({
    this.bookingSelection,
    this.selectedBookingHours = 5,
    this.serviceItemQuantities = const <int, int>{},
    this.blockDriverOptionIndex,
    this.selectedCleaners = 1,
    this.withMaterialSelected = false,
  });

  final ServiceBookingSelection? bookingSelection;
  final int selectedBookingHours;
  final Map<int, int> serviceItemQuantities;
  final int? blockDriverOptionIndex;
  final int selectedCleaners;
  final bool withMaterialSelected;
}

class ServiceSelectionScreen extends ConsumerStatefulWidget {
  const ServiceSelectionScreen({
    super.key,
    required this.services,
    required this.companyId,
    this.maxStaff,
    this.priceStaff,
  });

  final List<Service> services;
  final int companyId;
  /// From company details; falls back to slot row when null.
  final int? maxStaff;
  final int? priceStaff;

  @override
  ConsumerState<ServiceSelectionScreen> createState() =>
      _ServiceSelectionScreenState();
}


class _ServiceSelectionScreenState extends ConsumerState<ServiceSelectionScreen> {
  int _serviceTypeIndex = 0;
  int _bagQuantity = 2;

  static bool _containsWord(String haystack, String word) {
    final re = RegExp(r'\b' + RegExp.escape(word) + r'\b', caseSensitive: false);
    return re.hasMatch(haystack);
  }

  /// Picks an icon from the service name; falls back to a neutral “general service” icon.
  static IconData _iconForServiceName(String? name) {
    final n = (name ?? '').toLowerCase().trim();
    if (n.isEmpty) return Icons.work_outline_rounded;

    // Vehicle-related first (car wash / detailing / polish — avoid laundry “wash” icon).
    if (_containsWord(n, 'car') ||
        _containsWord(n, 'auto') ||
        _containsWord(n, 'vehicle') ||
        _containsWord(n, 'van') ||
        n.contains('سيارة')) {
      return Icons.directions_car_outlined;
    }
    if (n.contains('curtain')) {
      return Icons.curtains_outlined;
    }
    if (n.contains('shirt') ||
        n.contains('formal') ||
        n.contains('suit') ||
        n.contains('dress') ||
        n.contains('clothes') ||
        n.contains('cloth') ||
        n.contains('ملابس')) {
      return Icons.checkroom_outlined;
    }
    if (n.contains('dry clean') || n.contains('dryclean')) {
      return Icons.dry_cleaning_outlined;
    }
    if (n.contains('laundry') ||
        n.contains('wash') ||
        n.contains('iron') ||
        n.contains('bag') ||
        n.contains('غسيل')) {
      return Icons.local_laundry_service_outlined;
    }

    return Icons.work_outline_rounded;
  }

  static const double _pricePerBag = 15.0;
  static const double _originalTotalFallback = 25.0;

  bool _appointmentIsToday = false;
  String? _apiPrice;
  String? _apiPriceToday;
  ServiceBookingSelection? _bookingSelection;
  /// Minimum hours for hourly services when the slot window allows it (see [_clampBookingHoursToSlotWindow]).
  static const int _kMinBookingHours = 5;
  int _selectedBookingHours = _kMinBookingHours;

  /// Per [ServiceLineItem.id] → quantity (0 allowed).
  final Map<int, int> _serviceItemQuantities = {};
  /// Selected index in [GetAvailableSlotsByComapny.driverServices] for the current price block.
  int? _blockDriverOptionIndex;
  int _selectedCleaners = 1;
  bool _withMaterialSelected = false;

  final Map<int, _ServiceUiDraft> _draftByServiceId = {};
  int? _selectedAddressId;

  late final TextEditingController _addressController;
  late final TextEditingController _notesController;
  String? _hoursFieldError;
  String? _addressFieldError;
  String? _deliveryFieldError;
  bool _bookingSubmitting = false;
  final GlobalKey _bookingFormKey = GlobalKey();
  final GlobalKey _serviceStepperSectionKey = GlobalKey();
  final GlobalKey _deliverySpeedSectionKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _chipLabel(Service svc, BuildContext context) {
    return localizedText(svc.name, svc.nameAr, context);
  }

  String _detailTitle(Service? svc, BuildContext context) {
    if (svc == null) return 'Service'.tr;
    final t = localizedText(svc.name, svc.nameAr, context).trim();
    return t.isEmpty ? 'Service'.tr : t;
  }

  CheckoutBookingDraft? _bookingDraft(Service svc, double estimatedTotal) {
    if (svc.id == null || _bookingSelection == null) return null;
    return CheckoutBookingDraft(
      companyId: widget.companyId,
      serviceId: svc.id!,
      serviceName: svc.name,
      serviceNameAr: svc.nameAr,
      bagQuantity: _bagQuantity,
      estimatedTotal: estimatedTotal,
      appointmentIsToday: _appointmentIsToday,
      selection: _bookingSelection!,
    );
  }

  CheckoutBookingDraft? _bookingDraftFrom(
    Service svc,
    GetAvailableSlotsByComapny? block,
    _ServiceUiDraft d,
  ) {
    if (svc.id == null || d.bookingSelection == null) return null;
    return CheckoutBookingDraft(
      companyId: widget.companyId,
      serviceId: svc.id!,
      serviceName: svc.name,
      serviceNameAr: svc.nameAr,
      bagQuantity: _bagQuantity,
      estimatedTotal: _estimatedTotalForDraft(block, d),
      appointmentIsToday:
          _sameCalDay(d.bookingSelection!.bookingDate, DateTime.now()),
      selection: d.bookingSelection!,
    );
  }

  static bool _sameCalDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _persistCurrent(int? serviceId) {
    if (serviceId == null) return;
    _draftByServiceId[serviceId] = _ServiceUiDraft(
      bookingSelection: _bookingSelection,
      selectedBookingHours: _selectedBookingHours,
      serviceItemQuantities: Map<int, int>.from(_serviceItemQuantities),
      blockDriverOptionIndex: _blockDriverOptionIndex,
      selectedCleaners: _selectedCleaners,
      withMaterialSelected: _withMaterialSelected,
    );
  }

  _ServiceUiDraft _effectiveDraft(Service svc, Service? current) {
    final id = svc.id;
    if (id == null) return const _ServiceUiDraft();
    if (current?.id == id) {
      return _ServiceUiDraft(
        bookingSelection: _bookingSelection,
        selectedBookingHours: _selectedBookingHours,
        serviceItemQuantities: Map<int, int>.from(_serviceItemQuantities),
        blockDriverOptionIndex: _blockDriverOptionIndex,
        selectedCleaners: _selectedCleaners,
        withMaterialSelected: _withMaterialSelected,
      );
    }
    return _draftByServiceId[id] ?? const _ServiceUiDraft();
  }

  bool _anyLineItemPositiveQtyWith(
    GetAvailableSlotsByComapny? block,
    Map<int, int> qty,
  ) {
    final items = block?.serviceItems;
    if (items == null || items.isEmpty) return false;
    for (final it in items) {
      final id = it.id;
      if (id == null) continue;
      if ((qty[id] ?? 0) > 0) return true;
    }
    return false;
  }

  bool _isServiceDraftComplete(
    Service svc,
    GetAvailableSlotsByComapny? block,
    _ServiceUiDraft d,
  ) {
    if (svc.id == null || d.bookingSelection == null) return false;
    final lineItems = block?.serviceItems ?? [];
    if (lineItems.isEmpty) {
      final maxH = spanWholeHoursBetween(
        d.bookingSelection!.availability.startTime,
        d.bookingSelection!.availability.endTime,
      );
      final draftCheckout = CheckoutBookingDraft(
        companyId: widget.companyId,
        serviceId: svc.id!,
        serviceName: svc.name,
        serviceNameAr: svc.nameAr,
        bagQuantity: _bagQuantity,
        estimatedTotal: 0,
        appointmentIsToday: _sameCalDay(
          d.bookingSelection!.bookingDate,
          DateTime.now(),
        ),
        selection: d.bookingSelection!,
      );
      final he = CheckoutBookingFormCard.validateBookingHours(
        draft: draftCheckout,
        hours: d.selectedBookingHours,
        maxHours: maxH,
      );
      return he == null;
    }
    return _anyLineItemPositiveQtyWith(block, d.serviceItemQuantities);
  }

  bool _atLeastOneReady(
    List<Service> services,
    List<GetAvailableSlotsByComapny> slotsList,
    Service? current,
  ) {
    for (final svc in services) {
      final d = _effectiveDraft(svc, current);
      final block = pickPriceBlockForService(slotsList, svc.name, svc.id);
      if (_isServiceDraftComplete(svc, block, d)) return true;
    }
    return false;
  }

  double _serviceLineItemsSubtotalForDraft(
    GetAvailableSlotsByComapny? block,
    Map<int, int> qty,
  ) {
    final items = block?.serviceItems;
    if (items == null || items.isEmpty) return 0;
    var sum = 0.0;
    for (final it in items) {
      final id = it.id;
      if (id == null) continue;
      final q = qty[id] ?? 0;
      if (q <= 0) continue;
      sum += _parseMoney(it.price) * q;
    }
    return sum;
  }

  double _staffAddonForDraft(GetAvailableSlotsByComapny? block, _ServiceUiDraft d) {
    final lineItems = block?.serviceItems ?? [];
    if (lineItems.isNotEmpty) return 0;
    final cap = _effectiveMaxStaff(block);
    final rate = _effectivePriceStaff(block);
    if (cap == null || rate == null || rate <= 0) return 0;
    return d.selectedCleaners * rate.toDouble();
  }

  double _driverAddonForDraft(GetAvailableSlotsByComapny? block, _ServiceUiDraft d) {
    if (!_anyLineItemPositiveQtyWith(block, d.serviceItemQuantities)) return 0;
    final drivers = block?.driverServices ?? const [];
    if (drivers.isEmpty) return 0;
    final idx = d.blockDriverOptionIndex;
    if (idx == null || idx < 0 || idx >= drivers.length) return 0;
    return _parseMoney(drivers[idx].price);
  }

  double _estimatedTotalForDraft(
    GetAvailableSlotsByComapny? block,
    _ServiceUiDraft d,
  ) {
    final lineItems = block?.serviceItems ?? [];
    final sel = d.bookingSelection;
    if (sel == null) return 0;
    final isToday = _sameCalDay(sel.bookingDate, DateTime.now());
    if (lineItems.isEmpty) {
      var unit = _parseMoney(block?.price);
      final todayP = _parseMoney(block?.priceToday);
      if (isToday && todayP > 0) unit = todayP;
      if (unit <= 0) unit = _pricePerBag;
      final hourly = unit * d.selectedBookingHours;
      final material =
          d.withMaterialSelected ? _materialAddon(block) : 0;
      return hourly +
          _staffAddonForDraft(block, d) +
          _serviceLineItemsSubtotalForDraft(block, d.serviceItemQuantities) +
          _driverAddonForDraft(block, d) +
          material;
    }
    return _serviceLineItemsSubtotalForDraft(block, d.serviceItemQuantities) +
        _driverAddonForDraft(block, d);
  }

  List<Map<String, dynamic>> _buildServicesPayload(
    List<GetAvailableSlotsByComapny> slotsList,
  ) {
    final out = <Map<String, dynamic>>[];
    for (final svc in widget.services) {
      final id = svc.id;
      if (id == null) continue;
      final d = _draftByServiceId[id];
      if (d == null) continue;
      final block = pickPriceBlockForService(slotsList, svc.name, svc.id);
      if (!_isServiceDraftComplete(svc, block, d)) continue;
      final lineItems = block?.serviceItems ?? [];
      final entry = <String, dynamic>{
        'service_id': id,
        'start_time': d.bookingSelection!.startTimeHour,
        'booking_date':
            DateFormat('yyyy-MM-dd').format(d.bookingSelection!.bookingDate),
      };
      if (lineItems.isEmpty) {
        entry['hours'] = d.selectedBookingHours;
        entry['count_staff'] = d.selectedCleaners;
        if (_materialAddon(block) > 0) {
          entry['with_material'] = d.withMaterialSelected ? 1 : 0;
        }
      } else {
        final packages = <Map<String, dynamic>>[];
        for (final it in lineItems) {
          final iid = it.id;
          if (iid == null) continue;
          final q = d.serviceItemQuantities[iid] ?? 0;
          if (q <= 0) continue;
          packages.add({
            'id': iid,
            'quantity': q,
            'price': _parseMoney(it.price),
          });
        }
        if (packages.isNotEmpty) entry['package_sizes'] = packages;
      }
      out.add(entry);
    }
    return out;
  }

  CheckoutBookingDraft? _checkoutDraftAfterSubmit(
    Service currentSvc,
    List<Map<String, dynamic>> servicesPayload,
    List<GetAvailableSlotsByComapny> slotsList,
  ) {
    bool inPayload(int? sid) =>
        sid != null &&
        servicesPayload.any((e) => e['service_id'] == sid);

    if (inPayload(currentSvc.id)) {
      final block =
          pickPriceBlockForService(slotsList, currentSvc.name, currentSvc.id);
      final d = _draftByServiceId[currentSvc.id!]!;
      return _bookingDraftFrom(currentSvc, block, d);
    }
    for (final svc in widget.services) {
      if (!inPayload(svc.id)) continue;
      final id = svc.id!;
      final d = _draftByServiceId[id]!;
      final block = pickPriceBlockForService(slotsList, svc.name, svc.id);
      return _bookingDraftFrom(svc, block, d);
    }
    return null;
  }

  Future<void> _submitBookingAndOpenCheckout(Service svc) async {
    final ctx = context;
    if (GuestModeGuard.blockIfNeedsSignIn(
      ctx,
      message: 'Please log in to complete your booking.'.tr,
    )) {
      return;
    }
    final slotsList = ref.read(fetchAvailableSlotsProvider(widget.companyId)).valueOrNull ??
        const <GetAvailableSlotsByComapny>[];

    setState(() {
      _hoursFieldError = null;
      _addressFieldError = null;
      _deliveryFieldError = null;
    });

    if (svc.id != null) _persistCurrent(svc.id);

    final servicesPayload = _buildServicesPayload(slotsList);
    if (servicesPayload.isEmpty) {
      Get.snackbar(
        'Booking',
        'Configure at least one service (schedule and hours or packages).'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (_selectedAddressId == null) {
      setState(
        () => _addressFieldError = 'Select a saved address'.tr,
      );
      _scrollBookingFormIntoView();
      return;
    }

    if (!_allDeliveryChoicesValid(slotsList, svc)) {
      setState(
        () => _deliveryFieldError = 'Select a delivery speed'.tr,
      );
      _scrollDeliverySpeedIntoView();
      Get.snackbar(
        'Booking',
        _deliveryFieldError!,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => _bookingSubmitting = true);

    final body = <String, dynamic>{
      'adress': '${_selectedAddressId!}',
      'note': _notesController.text.trim(),
      'services': servicesPayload,
    };
    final deliveryId = _pickRootDeliverySpeedId(slotsList);
    if (deliveryId != null) {
      body['delivery_speed'] = deliveryId;
    }

    final res = await getIt<CreateBookingUseCase>().call(
      CreateBookingParams.multiService(body),
    );

    if (!mounted) return;
    setState(() => _bookingSubmitting = false);

    final checkoutDraft =
        _checkoutDraftAfterSubmit(svc, servicesPayload, slotsList);

    res.fold(
      (f) => Get.snackbar(
        'Booking',
        f.message,
        snackPosition: SnackPosition.BOTTOM,
      ),
      (ok) {
        if (checkoutDraft == null) {
          Get.snackbar(
            'Booking',
            'Missing checkout summary.'.tr,
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }
        Get.to(
          () => CheckoutScreen(
            bookingDraft: checkoutDraft,
            confirmedBooking: ok,
          ),
        );
      },
    );
  }

  void _scrollBookingFormIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _bookingFormKey.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.15,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _scrollDeliverySpeedIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _deliverySpeedSectionKey.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.2,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _onSlotsPricing(AvailableSlotsPricingContext ctx) {
    setState(() {
      _appointmentIsToday = ctx.isAppointmentOnToday;
      _apiPrice = ctx.price;
      _apiPriceToday = ctx.priceToday;
    });
  }

  static double _parseMoney(String? s) {
    if (s == null) return 0;
    final t = s.trim();
    if (t.isEmpty) return 0;
    return double.tryParse(t) ?? 0;
  }

  bool _anyLineItemPositiveQty(GetAvailableSlotsByComapny? block) {
    final items = block?.serviceItems;
    if (items == null || items.isEmpty) return false;
    for (final it in items) {
      final id = it.id;
      if (id == null) continue;
      if ((_serviceItemQuantities[id] ?? 0) > 0) return true;
    }
    return false;
  }

  int? _effectiveMaxStaff(GetAvailableSlotsByComapny? block) {
    final w = widget.maxStaff;
    if (w != null && w >= 1) return w;
    final b = block?.maxStaff;
    if (b != null && b >= 1) return b;
    return null;
  }

  int? _effectivePriceStaff(GetAvailableSlotsByComapny? block) {
    final w = widget.priceStaff;
    if (w != null && w >= 0) return w;
    final b = block?.priceStaff;
    if (b != null && b >= 0) return b;
    return null;
  }

  double _staffAddon(GetAvailableSlotsByComapny? block) {
    final cap = _effectiveMaxStaff(block);
    final rate = _effectivePriceStaff(block);
    if (cap == null || rate == null || rate <= 0) return 0;
    return _selectedCleaners * rate.toDouble();
  }

  double _materialAddon(GetAvailableSlotsByComapny? block) =>
      _parseMoney(block?.withMaterial);

  double _serviceLineItemsSubtotal(GetAvailableSlotsByComapny? block) {
    final items = block?.serviceItems;
    if (items == null || items.isEmpty) return 0;
    var sum = 0.0;
    for (final it in items) {
      final id = it.id;
      if (id == null) continue;
      final q = _serviceItemQuantities[id] ?? 0;
      if (q <= 0) continue;
      sum += _parseMoney(it.price) * q;
    }
    return sum;
  }

  /// Block-level [GetAvailableSlotsByComapny.driverServices] add-on when any line qty > 0.
  double _driverAddon(GetAvailableSlotsByComapny? block) {
    if (!_anyLineItemPositiveQty(block)) return 0;
    final drivers = block?.driverServices ?? const [];
    if (drivers.isEmpty) return 0;
    final idx = _blockDriverOptionIndex;
    if (idx == null || idx < 0 || idx >= drivers.length) return 0;
    return _parseMoney(drivers[idx].price);
  }

  /// Block has delivery-speed options and at least one package line qty > 0.
  bool _serviceNeedsDriverChoice(
    GetAvailableSlotsByComapny? block,
    _ServiceUiDraft d,
  ) {
    final ds = block?.driverServices;
    if (ds == null || ds.isEmpty) return false;
    return _anyLineItemPositiveQtyWith(block, d.serviceItemQuantities);
  }

  bool _deliveryChoiceValidForDraft(
    GetAvailableSlotsByComapny? block,
    _ServiceUiDraft d,
  ) {
    if (!_serviceNeedsDriverChoice(block, d)) return true;
    final idx = d.blockDriverOptionIndex;
    final drivers = block?.driverServices ?? const [];
    if (idx == null || idx < 0 || idx >= drivers.length) return false;
    return drivers[idx].id != null;
  }

  int? _deliverySpeedIdFromDraft(
    GetAvailableSlotsByComapny? block,
    _ServiceUiDraft d,
  ) {
    if (!_serviceNeedsDriverChoice(block, d)) return null;
    final idx = d.blockDriverOptionIndex;
    final drivers = block?.driverServices ?? const [];
    if (idx == null || idx < 0 || idx >= drivers.length) return null;
    return drivers[idx].id;
  }

  /// Every **complete** service that shows delivery options has a valid pick.
  bool _allDeliveryChoicesValid(
    List<GetAvailableSlotsByComapny> slotsList,
    Service? current,
  ) {
    for (final svc in widget.services) {
      final d = _effectiveDraft(svc, current);
      final block = pickPriceBlockForService(slotsList, svc.name, svc.id);
      if (!_isServiceDraftComplete(svc, block, d)) continue;
      if (!_deliveryChoiceValidForDraft(block, d)) return false;
    }
    return true;
  }

  /// First completed package-booking’s selected `driver_services[].id` for root `delivery_speed`.
  int? _pickRootDeliverySpeedId(List<GetAvailableSlotsByComapny> slotsList) {
    for (final svc in widget.services) {
      final sid = svc.id;
      if (sid == null) continue;
      final d = _draftByServiceId[sid];
      if (d == null) continue;
      final block = pickPriceBlockForService(slotsList, svc.name, svc.id);
      if (!_isServiceDraftComplete(svc, block, d)) continue;
      final id = _deliverySpeedIdFromDraft(block, d);
      if (id != null) return id;
    }
    return null;
  }

  /// Uses [price_today] when the selected slot day is **today** and it is set; otherwise [price]; else fallback.
  double get _unitPrice {
    if (_appointmentIsToday &&
        _apiPriceToday != null &&
        _apiPriceToday!.trim().isNotEmpty) {
      final v = _parseMoney(_apiPriceToday);
      if (v > 0) return v;
    }
    final base = _parseMoney(_apiPrice);
    if (base > 0) return base;
    return _pricePerBag;
  }

  double get _hourlySubtotal => _unitPrice * _selectedBookingHours;

  /// Package flow: Σ(line qty × item price) + driver add-on only — no slot hourly rate.
  /// Hourly flow: (per-hour rate × hours) + staff + driver.
  double _estimatedTotalFor(GetAvailableSlotsByComapny? block) {
    final lineItems = block?.serviceItems ?? const <ServiceLineItem>[];
    if (lineItems.isNotEmpty) {
      return _serviceLineItemsSubtotal(block) + _driverAddon(block);
    }
    final material =
        _withMaterialSelected ? _materialAddon(block) : 0;
    return _hourlySubtotal +
        _staffAddon(block) +
        _driverAddon(block) +
        material;
  }

  int _maxHoursFor(ServiceBookingSelection? sel) {
    if (sel == null) return 1;
    return spanWholeHoursBetween(
      sel.availability.startTime,
      sel.availability.endTime,
    );
  }

  /// Keeps hours within the slot window; prefers at least [_kMinBookingHours] when the window allows.
  void _clampBookingHoursToSlotWindow() {
    final maxH = _maxHoursFor(_bookingSelection);
    if (maxH < 1) return;
    final lo = min(_kMinBookingHours, maxH);
    _selectedBookingHours = _selectedBookingHours.clamp(lo, maxH);
  }

  /// When booking **today** with a today rate lower than standard, show crossed standard line total.
  /// Only for hourly pricing (no `service_items` list).
  double? _strikethroughLineTotalFor(GetAvailableSlotsByComapny? block) {
    final lineItems = block?.serviceItems ?? const <ServiceLineItem>[];
    if (lineItems.isNotEmpty) return null;
    if (!_appointmentIsToday) return null;
    if (_apiPriceToday == null || _apiPriceToday!.trim().isEmpty) return null;
    final todayP = _parseMoney(_apiPriceToday);
    final regP = _parseMoney(_apiPrice);
    if (todayP <= 0 || regP <= 0 || todayP >= regP) return null;
    return regP * _selectedBookingHours;
  }

  double _savingFor(double estimatedTotal, GetAvailableSlotsByComapny? block) {
    final strike = _strikethroughLineTotalFor(block);
    if (strike != null && strike > _hourlySubtotal) {
      return strike - _hourlySubtotal;
    }
    final diff = _originalTotalFallback - estimatedTotal;
    return diff > 0 ? diff : 0;
  }

  String _serviceDetailSubtitle(
    GetAvailableSlotsByComapny? block,
    Service? service,
    BuildContext context,
  ) {
    final fromBlock = localizedText(
      block?.standardBags,
      block?.standardBagsAr,
      context,
    ).trim();
    if (fromBlock.isNotEmpty) return fromBlock;
    final fromService = localizedText(
      service?.standardBags,
      service?.standardBagsAr,
      context,
    ).trim();
    if (fromService.isNotEmpty) return fromService;
    return 'Up to 8kg of everyday clothes'.tr;
  }

  Widget _serviceTypeLeading(
    Service svc,
    IconData fallbackIcon,
    bool isSelected,
    String? networkImage,
  ) {
    final url = networkImage?.trim();
    if (url != null && url.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          url,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _iconCircle(fallbackIcon, isSelected),
        ),
      );
    }
    return _iconCircle(fallbackIcon, isSelected);
  }

  Widget _iconCircle(IconData icon, bool isSelected) {
    return Container(
      height: 48,
      width: 48,
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF57a4f0)
            : Colors.grey.shade200,
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: 28,
        color: isSelected ? Colors.white : Colors.grey.shade500,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.services;
    final selIndex = services.isEmpty
        ? 0
        : _serviceTypeIndex.clamp(0, services.length - 1);
    final selectedService = services.isEmpty ? null : services[selIndex];
    final slotsAsync = ref.watch(fetchAvailableSlotsProvider(widget.companyId));
    final slotsList = slotsAsync.valueOrNull ?? const <GetAvailableSlotsByComapny>[];
    final priceBlock = selectedService != null
        ? pickPriceBlockForService(
            slotsList,
            selectedService.name,
            selectedService.id,
          )
        : null;
    final estimatedTotal = _estimatedTotalFor(priceBlock);
    final strikeTotal = _strikethroughLineTotalFor(priceBlock);
    final saving = _savingFor(estimatedTotal, priceBlock);
    final maxStaffCap = _effectiveMaxStaff(priceBlock);
    final lineItems = priceBlock?.serviceItems ?? const <ServiceLineItem>[];

    final canContinue = selectedService?.id != null &&
        _selectedAddressId != null &&
        _atLeastOneReady(services, slotsList, selectedService) &&
        _allDeliveryChoicesValid(slotsList, selectedService);
    final reverseServiceTypeList =
        Directionality.of(context) == ui.TextDirection.rtl;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.arrow_back_ios_new,
              size: 20, color: Colors.grey.shade700),
        ),
        title: Text(
          'Service Selection'.tr,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CHOOSE SERVICE TYPE'.tr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 132,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      reverse: reverseServiceTypeList,
                      padding: EdgeInsets.zero,
                      itemCount: services.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final isSelected = selIndex == index;
                        final svc = services[index];
                        final chipLabel = _chipLabel(svc, context);
                        final serviceIcon = _iconForServiceName(chipLabel);
                        return SizedBox(
                          width: 100,
                          child: Material(
                            color: isSelected
                                ? const Color(0xFFf5fafe)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              onTap: () {
                                if (selectedService?.id != null) {
                                  _persistCurrent(selectedService!.id);
                                }
                                setState(() {
                                  _serviceTypeIndex = index;
                                  final next = services[index];
                                  final nid = next.id;
                                  if (nid != null) {
                                    final d = _draftByServiceId[nid];
                                    _bookingSelection = d?.bookingSelection;
                                    _selectedBookingHours =
                                        d?.selectedBookingHours ??
                                            _kMinBookingHours;
                                    _serviceItemQuantities
                                      ..clear()
                                      ..addAll(d?.serviceItemQuantities ?? {});
                                    _blockDriverOptionIndex = d?.blockDriverOptionIndex;
                                    _selectedCleaners = d?.selectedCleaners ?? 1;
                                    _withMaterialSelected =
                                        d?.withMaterialSelected ?? false;
                                    _clampBookingHoursToSlotWindow();
                                  }
                                  _hoursFieldError = null;
                                  _deliveryFieldError = null;
                                });
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 8,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFF57a4f0)
                                        : Colors.grey.shade300,
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    _serviceTypeLeading(
                                      svc,
                                      serviceIcon,
                                      isSelected,
                                      pickPriceBlockForService(
                                            slotsList,
                                            svc.name,
                                            svc.id,
                                          )
                                          ?.image,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      chipLabel,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? const Color(0xFF57a4f0)
                                            : Colors.grey.shade600,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (lineItems.isEmpty) ...[
                  const SizedBox(height: 24),
                  Container(
                    key: _serviceStepperSectionKey,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _detailTitle(selectedService, context),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _serviceDetailSubtitle(
                            priceBlock,
                            selectedService,
                            context,
                          ),
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        if (lineItems.isEmpty) ...[
                          if ((_apiPrice ?? '').trim().isNotEmpty ||
                              (_apiPriceToday ?? '').trim().isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 10,
                              runSpacing: 4,
                              children: [
                                if ((_apiPrice ?? '').trim().isNotEmpty)
                                  Text(
                                    'List: @price'.trParams({
                                      'price':
                                          '\$${_parseMoney(_apiPrice).toStringAsFixed(2)}',
                                    }),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                if ((_apiPriceToday ?? '').trim().isNotEmpty)
                                  Text(
                                    "Today's: @price".trParams({
                                      'price':
                                          '\$${_parseMoney(_apiPriceToday).toStringAsFixed(2)}',
                                    }),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _appointmentIsToday
                                          ? AppColor.backGroundColor
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text(
                                          '\$${_unitPrice.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF1F2937),
                                          ),
                                        ),
                                        Text(
                                          'per_hour_rate_suffix'.tr,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _bookingSelection == null
                                          ? 'Pick a time service to set hours'
                                              .tr
                                          : 'Up to @max h in this service'
                                              .trParams({
                                              'max':
                                                  '${_maxHoursFor(_bookingSelection)}',
                                            }),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    if (_hoursFieldError != null) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        _hoursFieldError!,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.red.shade700,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Builder(
                                builder: (context) {
                                  final maxH =
                                      _maxHoursFor(_bookingSelection);
                                  final minH = maxH >= 1
                                      ? min(_kMinBookingHours, maxH)
                                      : 1;
                                  final canDec = _selectedBookingHours > minH;
                                  final canInc =
                                      _selectedBookingHours < maxH;
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Hours'.tr,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        width: 122,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFf5fafe),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: AppColor.backGroundColor
                                                .withOpacity(0.07),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Material(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(22),
                                              child: InkWell(
                                                onTap: canDec
                                                    ? () {
                                                        setState(() {
                                                          _selectedBookingHours--;
                                                          _hoursFieldError = null;
                                                          if (selectedService
                                                                  ?.id !=
                                                              null) {
                                                            _persistCurrent(
                                                              selectedService!.id,
                                                            );
                                                          }
                                                        });
                                                      }
                                                    : null,
                                                borderRadius:
                                                    BorderRadius.circular(22),
                                                child: SizedBox(
                                                  width: 36,
                                                  height: 36,
                                                  child: Icon(
                                                    Icons.remove,
                                                    size: 20,
                                                    color: canDec
                                                        ? AppColor
                                                            .backGroundColor
                                                        : Colors.grey.shade400,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Container(
                                              width: 40,
                                              alignment: Alignment.center,
                                              child: Text(
                                                '$_selectedBookingHours',
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF1F2937),
                                                ),
                                              ),
                                            ),
                                            Material(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(22),
                                              child: InkWell(
                                                onTap: canInc
                                                    ? () {
                                                        setState(() {
                                                          _selectedBookingHours++;
                                                          _hoursFieldError = null;
                                                          if (selectedService
                                                                  ?.id !=
                                                              null) {
                                                            _persistCurrent(
                                                              selectedService!.id,
                                                            );
                                                          }
                                                        });
                                                      }
                                                    : null,
                                                borderRadius:
                                                    BorderRadius.circular(22),
                                                child: SizedBox(
                                                  width: 36,
                                                  height: 36,
                                                  child: Icon(
                                                    Icons.add,
                                                    size: 20,
                                                    color: canInc
                                                        ? AppColor
                                                            .backGroundColor
                                                        : Colors.grey.shade400,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                        if (maxStaffCap != null && lineItems.isEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            'Number of cleaners'.tr,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          if ((_effectivePriceStaff(priceBlock) ?? 0) > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Cleaner add-on: @amount'.trParams({
                                'amount':
                                    '\$${(_staffAddon(priceBlock)).toStringAsFixed(2)}',
                              }),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 48,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: maxStaffCap,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, i) {
                                final n = i + 1;
                                final sel = _selectedCleaners == n;
                                return SizedBox(
                                  width: 48,
                                  child: Material(
                                    color: sel
                                        ? const Color(0xFFf5fafe)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    child: InkWell(
                                      onTap: () => setState(() {
                                        _selectedCleaners = n;
                                        if (selectedService?.id != null) {
                                          _persistCurrent(selectedService!.id);
                                        }
                                      }),
                                      borderRadius: BorderRadius.circular(12),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: sel
                                                ? AppColor.backGroundColor
                                                : Colors.grey.shade300,
                                            width: sel ? 2 : 1,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            n.toString().padLeft(2, '0'),
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: sel
                                                  ? AppColor.backGroundColor
                                                  : const Color(0xFF1F2937),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                        if (_materialAddon(priceBlock) > 0) ...[
                          const SizedBox(height: 16),
                          Text(
                            'With material'.tr,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Material(
                            color: _withMaterialSelected
                                ? const Color(0xFFf5fafe)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _withMaterialSelected = !_withMaterialSelected;
                                  if (selectedService?.id != null) {
                                    _persistCurrent(selectedService!.id);
                                  }
                                });
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _withMaterialSelected
                                        ? AppColor.backGroundColor
                                        : Colors.grey.shade300,
                                    width: _withMaterialSelected ? 2 : 1,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'with_material_addon_hint'.tr,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1F2937),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '\$${_materialAddon(priceBlock).toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColor.backGroundColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ],
                  if (selectedService != null && lineItems.isNotEmpty) ...[
                    const Gap(12),
                    Container(
                      key: _serviceStepperSectionKey,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ServiceLineItemsAndDeliverySection(
                        careTitle: 'Care for your @name'.trParams({
                          'name': localizedText(
                            selectedService.name,
                            selectedService.nameAr,
                            context,
                          ),
                        }),
                        items: lineItems,
                        quantities: Map<int, int>.from(_serviceItemQuantities),
                        onQuantityChanged: (id, q) {
                          setState(() {
                            if (q <= 0) {
                              _serviceItemQuantities.remove(id);
                            } else {
                              _serviceItemQuantities[id] = q;
                            }
                            if (!_anyLineItemPositiveQty(priceBlock)) {
                              _blockDriverOptionIndex = null;
                              _deliveryFieldError = null;
                            }
                            final sid = selectedService.id;
                            if (sid != null) _persistCurrent(sid);
                          });
                        },
                      ),
                    ),
                  ],
                  if (selectedService != null && lineItems.isNotEmpty) ...[
                    () {
                      final ds = priceBlock?.driverServices;
                      if (ds == null || ds.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Gap(12),
                          Container(
                            key: _deliverySpeedSectionKey,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (_deliveryFieldError != null) ...[
                                  Text(
                                    _deliveryFieldError!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.red.shade700,
                                    ),
                                  ),
                                  const Gap(8),
                                ],
                                BlockDeliverySpeedSection(
                                  drivers: ds,
                                  selectedIndex: _blockDriverOptionIndex,
                                  onOptionChanged: (idx) {
                                    setState(() {
                                      _blockDriverOptionIndex = idx;
                                      _deliveryFieldError = null;
                                      final sid = selectedService.id;
                                      if (sid != null) _persistCurrent(sid);
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }(),
                  ],
                  const Gap(20),

                  if (selectedService != null)
                    AvailableSlotsForCompanyWidget(
                      key: ValueKey(
                        '${widget.companyId}_${selectedService.name}_${selectedService.id}',
                      ),
                      companyId: widget.companyId,
                      selectedServiceName: selectedService.name,
                      selectedServiceId: selectedService.id,
                      initialBookingSelection: selectedService.id != null
                          ? (_draftByServiceId[selectedService.id!]
                                  ?.bookingSelection ??
                              _bookingSelection)
                          : null,
                      onPricingContextChanged: _onSlotsPricing,
                      onBookingSelectionChanged: (sel) {
                        setState(() {
                          _bookingSelection = sel;
                          _clampBookingHoursToSlotWindow();
                          _hoursFieldError = null;
                          final sid = selectedService.id;
                          if (sid != null) _persistCurrent(sid);
                        });
                      },
                    ),
                  if (selectedService != null && _bookingSelection != null) ...[
                    if (_bookingDraft(selectedService, estimatedTotal) != null) ...[
                    CheckoutBookingFormCard(
                      key: _bookingFormKey,
                      draft: _bookingDraft(selectedService, estimatedTotal)!,
                      addressController: _addressController,
                      notesController: _notesController,
                      addressFieldError: _addressFieldError,
                      onAddressChanged: () {
                        if (_addressFieldError != null) {
                          setState(() => _addressFieldError = null);
                        }
                      },
                      onSelectedAddressIdChanged: (id) {
                        setState(() => _selectedAddressId = id);
                      },
                    ),
                    ],
                  ],
                  ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ESTIMATED TOTAL'.tr,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '\$${estimatedTotal.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              if (strikeTotal != null) ...[
                                const SizedBox(width: 8),
                                Text(
                                  '\$${strikeTotal.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey.shade500,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (saving > 0)
                            Text(
                              'SAVING @amount TODAY'.trParams({
                                'amount':
                                    '\$${saving.toStringAsFixed(2)}',
                              }),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF10B981),
                              ),
                            ),
                          // const SizedBox(height: 2),
                          // Text(
                          //   '$_bagQuantity items in bag',
                          //   style: TextStyle(
                          //     fontSize: 12,
                          //     color: Colors.grey.shade600,
                          //   ),
                          // ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: canContinue && !_bookingSubmitting
                          ? () => _submitBookingAndOpenCheckout(selectedService!)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.backGroundColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                        disabledBackgroundColor: Colors.grey.shade300,
                        disabledForegroundColor: Colors.white70,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_bookingSubmitting)
                            const Padding(
                              padding: EdgeInsets.only(right: 10),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: AccentButtonShimmerLoader(size: 20),
                              ),
                            ),
                          Text(
                            _bookingSubmitting
                                ? 'Creating booking…'.tr
                                : 'Continue to Payment'.tr,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (!_bookingSubmitting) ...[
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 20),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
