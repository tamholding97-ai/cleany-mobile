import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../app/providers/app_providers.dart';
import '../../../../core/services/places_service.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/toast.dart';

const _doha = LatLng(25.2854, 51.5310);

/// The address form's real map: search a place, or move the map under the
/// fixed pin; each time it settles, [onPlaced] gets the point and what
/// Google calls it. Opens on [lat]/[lng] when the address has a pin.
class AddressMap extends ConsumerStatefulWidget {
  const AddressMap({super.key, this.lat, this.lng, required this.onPlaced});

  final double? lat, lng;
  final ValueChanged<PlaceSpot> onPlaced;

  @override
  ConsumerState<AddressMap> createState() => _AddressMapState();
}

class _AddressMapState extends ConsumerState<AddressMap>
    with WidgetsBindingObserver {
  final _map = Completer<GoogleMapController>();

  /// Sent to the phone's settings: look again on coming back.
  bool _inSettings = false;
  late LatLng _target = widget.lat != null && widget.lng != null
      ? LatLng(widget.lat!, widget.lng!)
      : _doha;
  late final bool _hasPin = widget.lat != null && widget.lng != null;

  /// The first idle is the map opening, not the customer moving it.
  bool _opened = false;
  bool _moving = false;
  bool _naming = false;
  String _line = '';
  int _seq = 0;

  PlacesService get _places => ref.read(placesServiceProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // A saved pin opens where it is; a new address opens where the
    // customer is.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _hasPin ? _name(notify: false) : _myLocation(auto: true),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_map.future.then((c) => c.dispose()));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _inSettings) {
      _inSettings = false;
      unawaited(_myLocation(auto: true));
    }
  }

  Future<void> _name({bool notify = true}) async {
    final seq = ++_seq;
    final at = _target;
    setState(() => _naming = true);
    final spot = await _places.describe(
      at.latitude,
      at.longitude,
      lang: context.isRtl ? 'ar' : 'en',
    );
    if (!mounted || seq != _seq) return;
    setState(() {
      _naming = false;
      _line = spot.formatted;
    });
    if (notify) widget.onPlaced(spot);
  }

  void _onIdle() {
    if (!mounted) return;
    setState(() => _moving = false);
    if (!_opened) {
      _opened = true;
      return;
    }
    unawaited(_name());
  }

  /// Waits for the map (at most 10 s: a map that never loads mustn't keep
  /// the screen loader up).
  Future<void> _goTo(LatLng to) async {
    try {
      final map = await _map.future.timeout(const Duration(seconds: 10));
      await map.animateCamera(CameraUpdate.newLatLngZoom(to, 17));
    } on TimeoutException {
      return;
    }
  }

  Future<void> _search() async {
    // The box only opens the search; it never keeps the focus.
    FocusManager.instance.primaryFocus?.unfocus();
    final to = await showSheet<LatLng>(
      context,
      tall: true,
      label: context.l10n.mapSearchPh,
      builder: (context, close) => _PlaceSearch(close: close),
    );
    if (to != null) await _goTo(to);
  }

  /// Moves the map to where the customer is. Asks for the permission
  /// when it hasn't been decided; when it's blocked (or location is off)
  /// an alert offers the phone's settings. [auto]: opening a new
  /// address, so a plain "no" stays quiet.
  Future<void> _myLocation({bool auto = false}) async {
    if (!auto) Haptics.tap();
    final l = context.l10n;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (!mounted) return;
        final go = await showAppDialog(
          context,
          icon: AppIcon.target,
          title: l.locOffT,
          message: l.locOffMsg,
          confirmLabel: l.openSettings,
          cancelLabel: l.notNow,
        );
        if (go) {
          _inSettings = true;
          await Geolocator.openLocationSettings();
        }
        return;
      }
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) {
        p = await Geolocator.requestPermission();
      }
      if (p == LocationPermission.deniedForever) {
        if (!mounted) return;
        final go = await showAppDialog(
          context,
          icon: AppIcon.pin,
          title: l.locBlockedT,
          message: l.locBlockedMsg,
          confirmLabel: l.openSettings,
          cancelLabel: l.notNow,
        );
        if (go) {
          _inSettings = true;
          await Geolocator.openAppSettings();
        }
        return;
      }
      if (p == LocationPermission.denied ||
          p == LocationPermission.unableToDetermine) {
        if (!auto) AppToast.show(l.mapLocationOff, icon: AppIcon.warning);
        return;
      }
      // A fresh fix: the last known one can be another city. That one
      // only when no fix comes in time.
      // The screen loader while the phone finds where it is (a few
      // seconds) and the map moves there.
      final loader = ref.read(screenLoaderServiceProvider)..show();
      try {
        Position? here;
        try {
          here = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 12),
            ),
          );
        } on Exception {
          here = await Geolocator.getLastKnownPosition();
        }
        if (!mounted || here == null) return;
        await _goTo(LatLng(here.latitude, here.longitude));
      } finally {
        loader.hide();
      }
    } on Exception {
      if (mounted && !auto) {
        AppToast.show(l.mapLocationOff, icon: AppIcon.warning);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        AppTextInput(
          readOnly: true,
          icon: AppIcon.search,
          placeholder: l.mapSearchPh,
          onTap: _search,
        ),
        CssBox(
          height: 260,
          radius: const BorderRadius.all(Radius.circular(20)),
          shadows: const [CssShadow.line(CustomColors.line2)],
          clip: true,
          child: Stack(
            children: [
              Positioned.fill(
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _target,
                    zoom: _hasPin ? 17 : 12,
                  ),
                  onMapCreated: (c) {
                    if (!_map.isCompleted) _map.complete(c);
                  },
                  onCameraMoveStarted: () => setState(() => _moving = true),
                  onCameraMove: (p) => _target = p.target,
                  onCameraIdle: _onIdle,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                  compassEnabled: false,
                  rotateGesturesEnabled: false,
                  tiltGesturesEnabled: false,
                  // The map has the drag, not the page's scroll.
                  gestureRecognizers: {
                    Factory<OneSequenceGestureRecognizer>(
                      EagerGestureRecognizer.new,
                    ),
                  },
                ),
              ),
              // The pin's point sits on the map's middle; it lifts while
              // the map moves.
              IgnorePointer(
                child: Center(
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 160),
                    offset: Offset(0, _moving ? -0.62 : -0.5),
                    child: const Ic(
                      AppIcon.pinFill,
                      size: 44,
                      color: CustomColors.ink,
                    ),
                  ),
                ),
              ),
              IgnorePointer(
                child: Center(
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: CustomColors.gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                end: 12,
                bottom: 12,
                child: PressScale(
                  onTap: () => unawaited(_myLocation()),
                  child: Semantics(
                    button: true,
                    label: l.mapMyLocation,
                    child: const CssBox(
                      width: 44,
                      height: 44,
                      color: CustomColors.card,
                      radius: BorderRadius.all(Radius.circular(22)),
                      shadows: [
                        CssShadow(y: 4, blur: 12, color: Color(0x33000000)),
                      ],
                      alignment: Alignment.center,
                      child: Ic(AppIcon.target, size: 22),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Ic(
                AppIcon.pin,
                size: 18,
                color: _line.isEmpty ? CustomColors.ink3 : CustomColors.ink,
              ),
            ),
            Expanded(
              child: Text(
                _naming
                    ? l.mapFinding
                    : _line.isEmpty
                    ? l.mapDragHint
                    : _line,
                style: type.small.copyWith(
                  color: _line.isEmpty || _naming
                      ? CustomColors.ink3
                      : CustomColors.ink2,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The search sheet: places in Qatar as the customer types. Answers the
/// chosen place's point.
class _PlaceSearch extends ConsumerStatefulWidget {
  const _PlaceSearch({required this.close});

  final void Function([LatLng? result]) close;

  @override
  ConsumerState<_PlaceSearch> createState() => _PlaceSearchState();
}

class _PlaceSearchState extends ConsumerState<_PlaceSearch> {
  final _session = '${DateTime.now().microsecondsSinceEpoch}';
  Timer? _debounce;
  List<PlaceSuggestion> _rows = const [];
  String _query = '';
  bool _busy = false;
  int _seq = 0;

  String get _lang => context.isRtl ? 'ar' : 'en';

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _changed(String q) {
    _query = q;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _find(q));
  }

  Future<void> _find(String q) async {
    final seq = ++_seq;
    setState(() => _busy = true);
    final rows = await ref
        .read(placesServiceProvider)
        .search(q, lang: _lang, session: _session);
    if (!mounted || seq != _seq) return;
    setState(() {
      _busy = false;
      _rows = rows;
    });
  }

  Future<void> _pick(PlaceSuggestion p) async {
    Haptics.tap();
    setState(() => _busy = true);
    final at = await ref
        .read(placesServiceProvider)
        .locate(p.id, lang: _lang, session: _session);
    if (!mounted) return;
    if (at == null) {
      setState(() => _busy = false);
      AppToast.show(context.l10n.errGeneric, icon: AppIcon.warning);
      return;
    }
    widget.close(LatLng(at.lat, at.lng));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: l.mapSearchT, onClose: widget.close),
        SheetBody(
          gap: 6,
          children: [
            AppTextInput(
              autofocus: true,
              icon: AppIcon.search,
              placeholder: l.mapSearchPh,
              textInputAction: TextInputAction.search,
              onChanged: _changed,
              onSubmitted: _find,
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else if (_rows.isEmpty && _query.trim().length >= 2)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l.mapNoResults,
                  textAlign: TextAlign.center,
                  style: type.small.copyWith(color: CustomColors.ink3),
                ),
              ),
            for (final p in _rows)
              PressScale(
                scale: 0.99,
                onTap: () => unawaited(_pick(p)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    spacing: 12,
                    children: [
                      const CssBox(
                        width: 38,
                        height: 38,
                        color: CustomColors.paper2,
                        radius: BorderRadius.all(Radius.circular(12)),
                        alignment: Alignment.center,
                        child: Ic(AppIcon.pin, size: 19),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: type.body.copyWith(
                                color: CustomColors.ink,
                              ),
                            ),
                            if (p.sub.isNotEmpty)
                              Text(
                                p.sub,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: type.small.copyWith(
                                  color: CustomColors.ink3,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
