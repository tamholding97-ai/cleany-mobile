import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/widgets/app_image.dart';
import '../../domain/entities/shop_entities.dart';

part 'product_art_glyphs.dart';

// The Cleany product illustrations: `ui/productArt.js`, drawn after Cleany's
// own packaging. Each piece has its own coordinates (the bottom of the
// product at y = h); [_scene] places them on a ground line.

const _navy = 'url(#gNavy)';
const _white = 'url(#gWhite)';

const _defs =
    '<defs>'
    '<linearGradient id="gWhite" x1="0" x2="1"><stop offset="0" stop-color="#d7dce5"/><stop offset=".22" stop-color="#ffffff"/><stop offset=".6" stop-color="#f6f7fa"/><stop offset="1" stop-color="#cfd5df"/></linearGradient>'
    '<linearGradient id="gNavy" x1="0" x2="1"><stop offset="0" stop-color="#11296a"/><stop offset=".35" stop-color="#1f4596"/><stop offset=".7" stop-color="#1a3c86"/><stop offset="1" stop-color="#0f2560"/></linearGradient>'
    '<linearGradient id="gBlue" x1="0" x2="1"><stop offset="0" stop-color="#1546b0"/><stop offset=".45" stop-color="#3b7be6"/><stop offset="1" stop-color="#143f9e"/></linearGradient>'
    '<linearGradient id="gYellow" x1="0" x2="1"><stop offset="0" stop-color="#e3a900"/><stop offset=".45" stop-color="#ffd84a"/><stop offset="1" stop-color="#d79f00"/></linearGradient>'
    '<linearGradient id="gSilver" x1="0" x2="1"><stop offset="0" stop-color="#9aa3b0"/><stop offset=".45" stop-color="#eef1f5"/><stop offset="1" stop-color="#8a93a0"/></linearGradient>'
    '<linearGradient id="gGlass" x1="0" x2="1"><stop offset="0" stop-color="#2b7fc0" stop-opacity=".92"/><stop offset=".4" stop-color="#7cc8ee" stop-opacity=".92"/><stop offset="1" stop-color="#2471b2" stop-opacity=".95"/></linearGradient>'
    '<linearGradient id="gLemon" x1="0" x2="1"><stop offset="0" stop-color="#e6b91d"/><stop offset=".42" stop-color="#fbe58a"/><stop offset="1" stop-color="#dcaa12"/></linearGradient>'
    '<linearGradient id="gLavender" x1="0" x2="1"><stop offset="0" stop-color="#9c95d1"/><stop offset=".42" stop-color="#ddd9f6"/><stop offset="1" stop-color="#9089c9"/></linearGradient>'
    '<linearGradient id="gAqua" x1="0" x2="1"><stop offset="0" stop-color="#2c96a4"/><stop offset=".42" stop-color="#94dfe7"/><stop offset="1" stop-color="#26899a"/></linearGradient>'
    '<linearGradient id="gAmber" x1="0" x2="1"><stop offset="0" stop-color="#b4864a" stop-opacity=".72"/><stop offset=".4" stop-color="#f3e2bd" stop-opacity=".82"/><stop offset="1" stop-color="#a87a40" stop-opacity=".75"/></linearGradient>'
    '<linearGradient id="gWood" x1="0" x2="0" y2="1"><stop offset="0" stop-color="#d9a46c"/><stop offset="1" stop-color="#a5703f"/></linearGradient>'
    '<linearGradient id="gGold" x1="0" x2="1"><stop offset="0" stop-color="#b28a50"/><stop offset=".5" stop-color="#f1dfb8"/><stop offset="1" stop-color="#a67e44"/></linearGradient>'
    '<linearGradient id="gKraft" x1="0" x2="1"><stop offset="0" stop-color="#e3d3b4"/><stop offset=".45" stop-color="#f6ecd8"/><stop offset="1" stop-color="#dcc9a6"/></linearGradient>'
    '<linearGradient id="gCandle" x1="0" x2="1"><stop offset="0" stop-color="#cdbb9c" stop-opacity=".7"/><stop offset=".45" stop-color="#fbf4e6" stop-opacity=".85"/><stop offset="1" stop-color="#c3ae8d" stop-opacity=".75"/></linearGradient>'
    '<radialGradient id="gFlame" cx=".5" cy=".7" r=".6"><stop offset="0" stop-color="#fff6c8"/><stop offset=".55" stop-color="#ffc24a"/><stop offset="1" stop-color="#ff8a1f" stop-opacity="0"/></radialGradient>'
    '<radialGradient id="gShadow"><stop offset="0" stop-color="#17120e" stop-opacity=".30"/><stop offset="1" stop-color="#17120e" stop-opacity="0"/></radialGradient>'
    '</defs>';

class _Piece {
  const _Piece(this.w, this.h, this.svg);

  final double w, h;
  final String svg;
}

/// A line of text, drawn from outlines: `<text>` in the prototype. The
/// outlines are `product_art_glyphs.dart`; [italic] is the browser's
/// synthetic slant.
String _text(
  String text,
  double x,
  double y, {
  required double size,
  required String fill,
  bool italic = false,
  double letterSpacing = 0,
  double opacity = 1,
  bool semi = false,
}) {
  final glyphs = semi ? _semi : _bold;
  final kern = semi ? _semiKern : _boldKern;
  final em = semi ? _semiEm : _boldEm;
  final s = size / em;
  var width = 0.0;
  for (var i = 0; i < text.length; i++) {
    width += glyphs[text[i]]!.$2 * s + letterSpacing;
    if (i + 1 < text.length) {
      width += (kern['${text[i]}${text[i + 1]}'] ?? 0) * s;
    }
  }
  var pen = x - (width - letterSpacing) / 2;
  final out = StringBuffer();
  final skew = italic ? 0.25 * s : 0.0;
  final alpha = opacity == 1 ? '' : ' opacity="$opacity"';
  for (var i = 0; i < text.length; i++) {
    final g = glyphs[text[i]]!;
    if (g.$1.isNotEmpty) {
      out.write(
        '<path transform="matrix($s 0 $skew ${-s} $pen $y)" d="${g.$1}" fill="$fill"$alpha/>',
      );
    }
    pen += g.$2 * s + letterSpacing;
    if (i + 1 < text.length) pen += (kern['${text[i]}${text[i + 1]}'] ?? 0) * s;
  }
  return out.toString();
}

/// The navy label: the italic Cleany wordmark, the product name in yellow,
/// a yellow band at the bottom.
String _label(
  double x,
  double y,
  double w,
  double h,
  List<String> lines, {
  double r = 8,
  double? fs,
  double? ns,
  String? fill,
}) {
  final cx = x + w / 2;
  final f = fs ?? (w * 0.27).clamp(0.0, 24.0).clamp(10.0, 24.0);
  final n = ns ?? (f * 0.42 < 6.2 ? 6.2 : f * 0.42);
  final band = h * 0.12 < 8 ? 8.0 : h * 0.12;
  final rb = r < band ? r : band;
  final by = y + h - band;
  final ty = y + h * 0.36;
  final names = StringBuffer();
  for (var i = 0; i < lines.length; i++) {
    names.write(
      _text(
        lines[i],
        cx,
        ty + f * 0.62 + n * 1.25 * (i + 1),
        size: n,
        fill: '#ffd84a',
      ),
    );
  }
  final circleR = 3 > w * 0.07 ? 3.0 : w * 0.07;
  return '<rect x="$x" y="$y" width="$w" height="$h" rx="$r" fill="${fill ?? _navy}"/>'
      '<path d="M$x $by H${x + w} V${y + h - rb} A$rb $rb 0 0 1 ${x + w - rb} ${y + h} H${x + rb} A$rb $rb 0 0 1 $x ${y + h - rb} Z" fill="url(#gYellow)"/>'
      '<circle cx="$cx" cy="${y + h * 0.15}" r="$circleR" fill="none" stroke="#7fa0dc" stroke-width="1.1"/>'
      '${_text('Cleany', cx, ty + f * 0.35, size: f, fill: '#fff', italic: true, letterSpacing: -0.3)}$names';
}

String _shine(double x, double y, double h, [double w = 6, double o = 0.55]) =>
    '<rect x="$x" y="$y" width="$w" height="$h" rx="${w / 2}" fill="#fff" opacity="$o"/>';

String _shadow(double cx, double y, double rx) =>
    '<ellipse cx="$cx" cy="$y" rx="$rx" ry="${rx * 0.13}" fill="url(#gShadow)"/>';

_Piece _spray({
  String body = _white,
  String trigger = '#ffffff',
  String collar = 'url(#gYellow)',
  String nozzle = '#e6e9ee',
  List<String> lines = const ['All-Purpose', 'Degreaser'],
}) => _Piece(
  112,
  232,
  '${_shadow(51, 229, 54)}'
  '<path d="M60 31 C62 47 70 60 77 68 L71 71 C62 61 55 47 54 33 Z" fill="$trigger" stroke="#c9ced8" stroke-width=".8"/>'
  '<path d="M8 94 Q8 78 22 74 L34 68 Q38 66 38 60 L38 50 L64 50 L64 60 Q64 66 68 68 L80 74 Q94 78 94 94 L94 214 Q94 228 80 228 L22 228 Q8 228 8 214 Z" fill="$body" stroke="rgba(0,0,0,.08)"/>'
  '<rect x="35" y="40" width="32" height="14" rx="3" fill="$collar"/>'
  '<path d="M30 13 Q30 4 39 4 L88 4 Q99 4 101 12 L104 21 Q105 28 98 28 L70 28 L70 40 L36 40 L36 28 Q30 27 30 20 Z" fill="$trigger" stroke="#c9ced8" stroke-width=".8"/>'
  '<rect x="99" y="9" width="11" height="11" rx="2.5" fill="$nozzle" stroke="#c9ced8" stroke-width=".8"/>'
  '${_label(16, 108, 70, 104, lines)}${_shine(14, 84, 128)}',
);

_Piece _aerosol({
  String cap = 'url(#gBlue)',
  List<String> lines = const ['Room Spray'],
}) => _Piece(
  72,
  234,
  '${_shadow(36, 231, 36)}'
  '<rect x="23" y="8" width="26" height="22" rx="5" fill="$cap"/>'
  '<path d="M5 52 Q5 30 36 26 Q67 30 67 52 Z" fill="url(#gSilver)"/>'
  '<rect x="5" y="44" width="62" height="186" rx="10" fill="$_navy"/>'
  '${_label(5, 44, 62, 186, lines, r: 10, fs: 15, ns: 7.4)}'
  '<rect x="5" y="44" width="62" height="5" fill="#9aa3b0" opacity=".7"/>${_shine(11, 54, 168, 5, 0.32)}',
);

_Piece _jug({List<String> lines = const ['Laundry Detergent']}) => _Piece(
  192,
  202,
  '${_shadow(95, 199, 92)}'
  '<path d="M32 54 L32 32 Q32 18 46 18 L96 18 Q110 18 110 32 L110 54" fill="none" stroke="url(#gBlue)" stroke-width="15" stroke-linecap="round"/>'
  '<path d="M10 72 Q10 54 26 52 L134 52 Q152 52 158 64 L178 98 Q182 106 182 116 L182 186 Q182 200 168 200 L24 200 Q10 200 10 186 Z" fill="$_white" stroke="rgba(0,0,0,.08)"/>'
  '<rect x="128" y="28" width="36" height="28" rx="5" fill="url(#gBlue)"/>'
  '<path d="M134 33 L134 52 M141 33 L141 52 M148 33 L148 52 M155 33 L155 52" stroke="#0f3a9a" stroke-width="1.4" opacity=".6"/>'
  '${_label(26, 92, 140, 92, lines, fs: 25, ns: 10)}${_shine(16, 64, 120, 7, 0.6)}',
);

_Piece _bottle({
  String cap = 'url(#gBlue)',
  String body = 'url(#gLavender)',
  List<String> lines = const ['Fabric', 'Softener'],
}) => _Piece(
  92,
  236,
  '${_shadow(46, 233, 46)}'
  '<rect x="30" y="8" width="32" height="30" rx="5" fill="$cap"/>'
  '<path d="M30 16 L62 16 M30 24 L62 24" stroke="rgba(0,0,0,.15)" stroke-width="1"/>'
  '<path d="M8 84 Q8 60 30 48 L32 38 L60 38 L62 48 Q84 60 84 84 L84 216 Q84 232 68 232 L24 232 Q8 232 8 216 Z" fill="$body" stroke="rgba(0,0,0,.08)"/>'
  '${_label(15, 110, 62, 100, lines)}${_shine(13, 70, 150, 6, 0.5)}',
);

_Piece _squeeze({
  String body = 'url(#gLemon)',
  List<String> lines = const ['Dishwashing', 'Liquid'],
}) => _Piece(
  82,
  234,
  '${_shadow(41, 231, 40)}'
  '<rect x="35" y="6" width="12" height="16" rx="3" fill="#ffffff" stroke="#c9ced8" stroke-width=".8"/>'
  '<rect x="24" y="18" width="34" height="28" rx="7" fill="#ffffff" stroke="#c9ced8" stroke-width=".8"/>'
  '<path d="M14 66 Q14 48 30 44 L52 44 Q68 48 68 66 L70 200 Q70 230 41 230 Q12 230 12 200 Z" fill="$body" stroke="rgba(0,0,0,.08)"/>'
  '${_label(18, 106, 46, 88, lines, fs: 11.5, ns: 6.2)}${_shine(17, 58, 140, 5, 0.6)}',
);

_Piece _duck({List<String> lines = const ['Toilet', 'Cleaner']}) => _Piece(
  112,
  234,
  '${_shadow(52, 231, 50)}'
  '<g transform="rotate(24 60 86)"><rect x="49" y="18" width="22" height="74" rx="7" fill="$_white" stroke="rgba(0,0,0,.08)"/>'
  '<rect x="50" y="6" width="20" height="18" rx="5" fill="url(#gBlue)"/></g>'
  '<path d="M8 112 Q8 94 24 90 L46 84 Q52 82 56 76 L74 76 Q78 86 84 92 Q96 98 96 114 L96 214 Q96 230 80 230 L24 230 Q8 230 8 214 Z" fill="$_white" stroke="rgba(0,0,0,.08)"/>'
  '${_label(16, 118, 72, 96, lines)}${_shine(14, 100, 116)}',
);

_Piece _cloths() => _Piece(
  196,
  140,
  '${_shadow(98, 136, 96)}'
  '<rect x="10" y="92" width="176" height="42" rx="13" fill="#e9dcc2"/><rect x="18" y="100" width="160" height="26" rx="9" fill="none" stroke="#cdbb98" stroke-dasharray="3 3"/>'
  '<rect x="16" y="54" width="166" height="42" rx="13" fill="#9db3cc"/><rect x="24" y="62" width="150" height="26" rx="9" fill="none" stroke="#7f97b4" stroke-dasharray="3 3"/>'
  '<rect x="6" y="14" width="172" height="44" rx="13" fill="#2f5fb8"/><rect x="14" y="22" width="156" height="28" rx="9" fill="none" stroke="#5c86d2" stroke-dasharray="3 3"/>'
  '<path d="M6 27 Q6 14 19 14 L28 14 L28 58 L19 58 Q6 58 6 45 Z" fill="#244c99"/>'
  '<rect x="74" y="8" width="52" height="128" rx="5" fill="$_navy"/>'
  '${_text('Cleany', 100, 66, size: 13, fill: '#fff', italic: true)}'
  '${_text('MICROFIBER', 100, 80, size: 6.4, fill: '#ffd84a')}'
  '<rect x="74" y="120" width="52" height="10" fill="url(#gYellow)"/>',
);

_Piece _brush() {
  final bristles = StringBuffer();
  for (var i = 0; i < 24; i++) {
    bristles.write(
      '<line x1="${40 + i * 5}" y1="66" x2="${39 + i * 5}" y2="94" stroke="${i.isOdd ? '#1f4596' : '#2b58b0'}" stroke-width="3.2" stroke-linecap="round"/>',
    );
  }
  return _Piece(
    176,
    104,
    '${_shadow(92, 100, 84)}'
    '<path d="M62 46 Q62 12 98 12 Q134 12 134 46" fill="none" stroke="url(#gWood)" stroke-width="13" stroke-linecap="round"/>'
    '$bristles'
    '<rect x="30" y="40" width="134" height="30" rx="14" fill="url(#gWood)"/>'
    '<rect x="38" y="46" width="118" height="5" rx="2.5" fill="#fff" opacity=".25"/>'
    '${_text('Cleany', 97, 62, size: 11, fill: '#7a4d24', italic: true, opacity: 0.75)}',
  );
}

_Piece _sponge() {
  const pores = [
    [20, 40],
    [36, 54],
    [52, 38],
    [70, 56],
    [88, 42],
    [104, 58],
    [28, 62],
    [96, 34],
    [62, 48],
  ];
  final dots = pores
      .map(
        (p) =>
            '<circle cx="${p[0]}" cy="${p[1]}" r="2.6" fill="#e3a91f" opacity=".7"/>',
      )
      .join();
  return _Piece(
    128,
    78,
    '${_shadow(64, 75, 62)}'
    '<rect x="6" y="26" width="116" height="44" rx="10" fill="#f6c63b"/>'
    '$dots'
    '<rect x="6" y="10" width="116" height="22" rx="9" fill="#2f8f5b"/><rect x="12" y="14" width="104" height="5" rx="2.5" fill="#fff" opacity=".18"/>',
  );
}

_Piece _wipes() => _Piece(
  178,
  116,
  '${_shadow(89, 112, 86)}'
  '<rect x="6" y="20" width="166" height="90" rx="28" fill="$_navy"/>'
  '<rect x="44" y="30" width="90" height="32" rx="13" fill="#fff"/>'
  '${_text('Cleany', 89, 51, size: 14, fill: '#1a3c86', italic: true)}'
  '${_text('Disinfectant Wipes', 89, 82, size: 9.5, fill: '#ffd84a')}'
  '<rect x="30" y="92" width="118" height="7" rx="3.5" fill="url(#gYellow)"/>${_shine(18, 34, 60, 5, 0.25)}',
);

_Piece _diffuser() {
  const reeds = [
    [22, 8],
    [40, 0],
    [62, 2],
    [84, 10],
    [100, 26],
    [12, 30],
  ];
  final lines = reeds
      .map(
        (p) =>
            '<line x1="58" y1="122" x2="${p[0]}" y2="${p[1]}" stroke="#7a5532" stroke-width="2.6" stroke-linecap="round"/>',
      )
      .join();
  return _Piece(
    118,
    252,
    '${_shadow(58, 249, 52)}$lines'
    '<rect x="45" y="104" width="28" height="14" rx="3" fill="url(#gGold)"/>'
    '<path d="M12 152 Q12 130 34 128 L46 128 L46 116 L72 116 L72 128 L84 128 Q106 130 106 152 L106 230 Q106 246 90 246 L28 246 Q12 246 12 230 Z" fill="url(#gAmber)" stroke="rgba(120,85,40,.25)"/>'
    '<path d="M14 182 L104 182 L104 230 Q104 244 90 244 L28 244 Q14 244 14 230 Z" fill="#a0702e" opacity=".28"/>'
    '${_label(30, 168, 58, 50, const ['Reed Diffuser'], fs: 12.5, ns: 6.2)}${_shine(18, 136, 100, 5, 0.6)}',
  );
}

_Piece _candle() => _Piece(
  84,
  112,
  '${_shadow(42, 109, 40)}'
  '<ellipse cx="42" cy="14" rx="9" ry="16" fill="url(#gFlame)"/><line x1="42" y1="24" x2="42" y2="34" stroke="#3a2a1a" stroke-width="2"/>'
  '<rect x="6" y="32" width="72" height="76" rx="10" fill="url(#gCandle)" stroke="rgba(120,90,50,.25)"/>'
  '<ellipse cx="42" cy="38" rx="32" ry="6" fill="#f3e6cf"/>'
  '<rect x="16" y="62" width="52" height="26" rx="5" fill="$_navy"/>'
  '${_text('Cleany', 42, 80, size: 11, fill: '#fff', italic: true)}',
);

/// The Cleany Shop bag. The logo is an image: see [BagArt].
_Piece _bag() => _Piece(
  160,
  196,
  '${_shadow(80, 192, 76)}'
  '<path d="M50 60 Q50 16 80 16 Q110 16 110 60" fill="none" stroke="url(#gGold)" stroke-width="7" stroke-linecap="round"/>'
  '<path d="M18 56 L142 56 L152 188 L8 188 Z" fill="url(#gKraft)" stroke="rgba(120,90,50,.25)"/>'
  '<path d="M18 56 L142 56 L141 66 L19 66 Z" fill="#000" opacity=".06"/>'
  '${_text('CLEANY SHOP', 80, 146, size: 8.5, fill: '#7d5e2b', letterSpacing: 2, semi: true)}',
);

final Map<String, _Piece Function()> _art = {
  'degreaser': () => _spray(lines: const ['All-Purpose', 'Degreaser']),
  'surface': () =>
      _spray(lines: const ['Multi-Surface', 'Cleaner'], collar: 'url(#gBlue)'),
  'glass': () => _spray(
    body: 'url(#gGlass)',
    lines: const ['Glass', 'Cleaner'],
    collar: '#ffffff',
  ),
  'disinfectant': () =>
      _aerosol(lines: const ['Disinfectant', 'Spray'], cap: '#ffffff'),
  'detergent': () => _jug(lines: const ['Laundry Detergent']),
  'softener': () => _bottle(lines: const ['Fabric', 'Softener']),
  'stain': () => _spray(
    lines: const ['Stain', 'Remover'],
    collar: 'url(#gBlue)',
    trigger: '#ffffff',
  ),
  'dish': () => _squeeze(lines: const ['Dishwashing', 'Liquid']),
  'kitchen': () =>
      _spray(lines: const ['Kitchen', 'Degreaser'], collar: 'url(#gLemon)'),
  'cloths': _cloths,
  'brush': _brush,
  'sponge': _sponge,
  'roomspray': () =>
      _aerosol(lines: const ['Room Spray', 'Oud & Amber'], cap: 'url(#gGold)'),
  'diffuser': _diffuser,
  'candle': _candle,
  'toilet': () => _duck(lines: const ['Toilet', 'Cleaner']),
  'bathroom': () => _spray(
    body: 'url(#gAqua)',
    lines: const ['Bathroom', 'Cleaner'],
    collar: '#ffffff',
  ),
  'wipes': _wipes,
  'bag': _bag,
};

class _Item {
  const _Item(this.art, this.x, this.s, [this.z = 0, this.dy = 0]);

  final String art;
  final double x, s;
  final int z;
  final double dy;
}

final _cache = <String, String>{};

/// `scene`: items on the ground line, back to front by z.
String _scene(
  List<_Item> items, {
  double w = 400,
  double h = 300,
  double ground = 270,
}) {
  final key = [
    for (final i in items) '${i.art},${i.x},${i.s},${i.z},${i.dy}',
    w,
    h,
    ground,
  ].join('|');
  return _cache.putIfAbsent(key, () {
    final ordered = [...items]..sort((a, b) => a.z.compareTo(b.z));
    final parts = StringBuffer();
    for (final i in ordered) {
      final p = _art[i.art]!();
      parts.write(
        '<g transform="translate(${i.x - (p.w * i.s) / 2} ${ground - p.h * i.s + i.dy}) scale(${i.s})">${p.svg}</g>',
      );
    }
    return '<svg viewBox="0 0 $w $h" xmlns="http://www.w3.org/2000/svg">$_defs$parts</svg>';
  });
}

String _single(String art, double s) =>
    _scene([_Item(art, 200, s)], ground: 284);

const _artScale = {
  'detergent': 1.12,
  'cloths': 1.2,
  'brush': 1.25,
  'sponge': 1.3,
  'wipes': 1.2,
  'candle': 1.35,
  'diffuser': 1.0,
};

/// Other shops' category keys drawn with the closest still life.
const _sceneAlias = <String, String>{
  'dish': 'kitchen',
  'floor': 'solutions',
  'paper': 'bathroom',
  'fresh': 'fragrance',
};

final _categoryScenes = <String, List<_Item>>{
  'solutions': const [
    _Item('disinfectant', 118, 0.92, 0),
    _Item('degreaser', 204, 1.06, 2),
    _Item('glass', 292, 0.94, 1),
  ],
  'laundry': const [
    _Item('detergent', 160, 1.02, 1),
    _Item('softener', 272, 0.98, 2),
    _Item('stain', 334, 0.74, 3),
  ],
  'kitchen': const [
    _Item('kitchen', 128, 0.98, 1),
    _Item('dish', 214, 1.04, 2),
    _Item('sponge', 296, 0.84, 3),
  ],
  'tools': const [
    _Item('cloths', 214, 1.16, 1, -14),
    _Item('brush', 112, 0.8, 2, 10),
    _Item('sponge', 300, 0.8, 3, 8),
  ],
  'fragrance': const [
    _Item('candle', 108, 0.94, 2),
    _Item('diffuser', 204, 1.04, 1),
    _Item('roomspray', 292, 0.9, 2),
  ],
  'bathroom': const [
    _Item('toilet', 124, 0.98, 1),
    _Item('bathroom', 214, 1.02, 2),
    _Item('wipes', 300, 0.82, 3),
  ],
};

const _collectionScene = [
  _Item('roomspray', 150, 0.62, 1),
  _Item('degreaser', 228, 0.72, 2),
  _Item('cloths', 318, 0.55, 3),
];

/// `.sp-art`: the SVG fills its box, sitting at the bottom centre
/// (`xMidYMax meet`).
class _Svg extends StatelessWidget {
  const _Svg(this.svg);

  final String svg;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SvgPicture.string(
      svg,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
    ),
  );
}

/// One product, centred. `ProductArt`. A [photo] from the dashboard
/// shows instead of the drawing, falling back to it if it can't load.
class ProductArt extends ConsumerWidget {
  const ProductArt({super.key, required this.art, this.scale, this.photo});

  final String art;
  final double? scale;
  final String? photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Against the API a product without a photo shows the neutral Cleany
    // placeholder, never a drawing that looks like the product (V-16).
    if (ref.watch(useApiProvider)) {
      final src = photo;
      return src == null || !src.startsWith('http')
          ? const CleanyImagePlaceholder(pulse: false)
          : AppImage(src, fit: BoxFit.contain);
    }
    final drawing = _Svg(
      _single(
        _art.containsKey(art) ? art : 'bag',
        (scale ?? 1.02) * (_artScale[art] ?? 1),
      ),
    );
    final src = photo;
    if (src == null || !src.startsWith('http')) return drawing;
    return AppImage(src, fit: BoxFit.contain, errorBuilder: (_, _) => drawing);
  }
}

/// A category's still life. `SceneArt`.
class SceneArt extends StatelessWidget {
  const SceneArt({super.key, required this.categoryKey});

  final String categoryKey;

  @override
  Widget build(BuildContext context) => _Svg(
    _scene(
      _categoryScenes[categoryKey] ??
          _categoryScenes[_sceneAlias[categoryKey]] ??
          _categoryScenes['solutions']!,
    ),
  );
}

/// The Cleany Collection, on the promo card.
class CollectionArt extends StatelessWidget {
  const CollectionArt({super.key});

  @override
  Widget build(BuildContext context) =>
      _Svg(_scene(_collectionScene, ground: 296));
}

/// The Cleany Shop bag, at `.sp-eta-bag`'s 72 × 76, with its logo image.
class BagArt extends StatelessWidget {
  const BagArt({super.key});

  // 400 × 300 box, xMidYMax meet: scale .18, 22 down from the top. The
  // bag's scale is 1.38; its origin (89.6, 19.52); the logo at (38, 98),
  // 84 × 30.
  static const _s = 0.18;
  static const _left = (89.6 + 38 * 1.38) * _s;
  static const _top = 22 + (19.52 + 98 * 1.38) * _s;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 72,
    height: 76,
    child: Stack(
      children: [
        Positioned.fill(
          child: _Svg(_scene(const [_Item('bag', 200, 1.38)], ground: 290)),
        ),
        Positioned(
          left: _left,
          top: _top,
          width: 84 * 1.38 * _s,
          height: 30 * 1.38 * _s,
          child: Image.asset(
            'assets/images/logo-ink.webp',
            fit: BoxFit.contain,
          ),
        ),
      ],
    ),
  );
}

/// `tintOf(cat)`: the soft gradient behind a category's products:
/// `radial-gradient(circle at 50% <cy>, t2, t1)`.
Gradient tintOf(String? category, {double cy = 0.7}) {
  final c = ShopTints.of(category);
  return CssRadialGradient.circle(
    cy: cy,
    colors: c == null
        ? const [CustomColors.paper3, CustomColors.paper2]
        : [Color(c.$2), Color(c.$1)],
    stops: const [0, 1],
  );
}

/// CSS `grayscale(amount)`, as a [ColorFilter].
ColorFilter grayscale(double amount) {
  final p = 1 - amount;
  return ColorFilter.matrix([
    0.2126 + 0.7874 * p,
    0.7152 - 0.7152 * p,
    0.0722 - 0.0722 * p,
    0,
    0,
    0.2126 - 0.2126 * p,
    0.7152 + 0.2848 * p,
    0.0722 - 0.0722 * p,
    0,
    0,
    0.2126 - 0.2126 * p,
    0.7152 - 0.7152 * p,
    0.0722 + 0.9278 * p,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ]);
}
