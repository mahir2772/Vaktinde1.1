import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Paylaşım kartı oranları:
/// - [post]: 4:5 (360×450 → 3x = 1080×1350 px) gönderi / WhatsApp görseli
/// - [story]: 9:16 (360×640 → 3x = 1080×1920 px) Instagram Hikâye / WhatsApp Durum
enum ShareCardFormat {
  post(
    id: 'post',
    ratioLabel: '4:5',
    size: Size(360, 450),
    contentPadding: EdgeInsets.fromLTRB(38, 44, 38, 30),
  ),
  story(
    id: 'story',
    ratioLabel: '9:16',
    size: Size(360, 640),
    // Instagram Hikâye / WhatsApp Durum üst-alt arayüz güvenli alanları
    contentPadding: EdgeInsets.fromLTRB(38, 86, 38, 92),
  );

  final String id;
  final String ratioLabel;
  final Size size;
  final EdgeInsets contentPadding;

  const ShareCardFormat({
    required this.id,
    required this.ratioLabel,
    required this.size,
    required this.contentPadding,
  });

  static ShareCardFormat fromId(String? id) =>
      values.firstWhere((f) => f.id == id, orElse: () => ShareCardFormat.post);
}

/// 6 hazır tema kimliği (SharedPreferences ve Analytics anahtarı olarak kullanılır)
enum ShareCardThemeId {
  emerald('emerald'),
  ivory('ivory'),
  midnight('midnight'),
  sage('sage'),
  terracotta('terracotta'),
  graphite('graphite');

  final String id;

  const ShareCardThemeId(this.id);

  static ShareCardThemeId fromId(String? id) => values.firstWhere(
    (t) => t.id == id,
    orElse: () => ShareCardThemeId.emerald,
  );
}

/// Arka plan vektörel motif türü
enum ShareCardMotif {
  starLattice,
  mihrab,
  botanical,
  steppedFrame,
  editorialFrame,
}

/// Tamamen kodla üretilen paylaşım kartı renk ve motif tanımı.
/// Tüm metin ve vurgu renkleri zemin üzerinde WCAG AA (>= 4.5:1) kontrast sağlar.
@immutable
class ShareCardTheme {
  final ShareCardThemeId id;
  final Color backgroundStart;
  final Color backgroundEnd;
  final Color foreground;
  final Color secondary;
  final Color accent;
  final Color ornament;
  final ShareCardMotif motif;
  final bool isDark;

  const ShareCardTheme({
    required this.id,
    required this.backgroundStart,
    required this.backgroundEnd,
    required this.foreground,
    required this.secondary,
    required this.accent,
    required this.ornament,
    required this.motif,
    required this.isDark,
  });

  /// Seçili tema ve metin yönüne göre uygun vektörel arka plan çizicisi
  CustomPainter createPainter({
    TextDirection textDirection = TextDirection.ltr,
  }) => switch (motif) {
    ShareCardMotif.starLattice => StarLatticePainter(
      color: ornament,
      highlightColor: accent,
      isDark: isDark,
    ),
    ShareCardMotif.mihrab => MihrabFramePainter(
      color: ornament,
      accentColor: accent,
      isDark: isDark,
    ),
    ShareCardMotif.botanical => BotanicalCornerPainter(
      color: ornament,
      textDirection: textDirection,
    ),
    ShareCardMotif.steppedFrame => GeometricFramePainter(
      color: ornament,
      accentColor: accent,
      stepped: true,
    ),
    ShareCardMotif.editorialFrame => GeometricFramePainter(
      color: ornament,
      accentColor: accent,
      stepped: false,
    ),
  };

  /// Tüm temalar (varsayılan ilk sırada: Zümrüt)
  static const List<ShareCardTheme> all = [
    emerald,
    ivory,
    midnight,
    sage,
    terracotta,
    graphite,
  ];

  static const ShareCardTheme emerald = ShareCardTheme(
    id: ShareCardThemeId.emerald,
    backgroundStart: Color(0xFF0D302A),
    backgroundEnd: Color(0xFF17483F),
    foreground: Color(0xFFF5F2E9),
    secondary: Color(0xFFD5E0D7),
    accent: Color(0xFFD9BC7A),
    ornament: Color(0xFF8CB5A1),
    motif: ShareCardMotif.starLattice,
    isDark: true,
  );

  static const ShareCardTheme ivory = ShareCardTheme(
    id: ShareCardThemeId.ivory,
    backgroundStart: Color(0xFFF6F1E7),
    backgroundEnd: Color(0xFFEBE2D2),
    foreground: Color(0xFF242821),
    secondary: Color(0xFF55594F),
    accent: Color(0xFF79561F),
    ornament: Color(0xFFB8A27A),
    motif: ShareCardMotif.mihrab,
    isDark: false,
  );

  static const ShareCardTheme midnight = ShareCardTheme(
    id: ShareCardThemeId.midnight,
    backgroundStart: Color(0xFF0E192E),
    backgroundEnd: Color(0xFF1B2D4B),
    foreground: Color(0xFFF3F5F8),
    secondary: Color(0xFFCDD6E4),
    accent: Color(0xFFD7B66D),
    ornament: Color(0xFFC9AC6B),
    motif: ShareCardMotif.mihrab,
    isDark: true,
  );

  static const ShareCardTheme sage = ShareCardTheme(
    id: ShareCardThemeId.sage,
    backgroundStart: Color(0xFFEBF1EA),
    backgroundEnd: Color(0xFFDCE7DC),
    foreground: Color(0xFF20352C),
    secondary: Color(0xFF475C50),
    accent: Color(0xFF345C46),
    ornament: Color(0xFF7A9C86),
    motif: ShareCardMotif.botanical,
    isDark: false,
  );

  static const ShareCardTheme terracotta = ShareCardTheme(
    id: ShareCardThemeId.terracotta,
    backgroundStart: Color(0xFFF4EAE3),
    backgroundEnd: Color(0xFFE8D4C7),
    foreground: Color(0xFF382820),
    secondary: Color(0xFF624A3F),
    accent: Color(0xFF873C29),
    ornament: Color(0xFFBA8B74),
    motif: ShareCardMotif.steppedFrame,
    isDark: false,
  );

  static const ShareCardTheme graphite = ShareCardTheme(
    id: ShareCardThemeId.graphite,
    backgroundStart: Color(0xFF1B1F1E),
    backgroundEnd: Color(0xFF2D3431),
    foreground: Color(0xFFF2F0EA),
    secondary: Color(0xFFCFD4CD),
    accent: Color(0xFFD8AE78),
    ornament: Color(0xFFB89264),
    motif: ShareCardMotif.editorialFrame,
    isDark: true,
  );

  static ShareCardTheme byId(ShareCardThemeId id) => switch (id) {
    ShareCardThemeId.emerald => emerald,
    ShareCardThemeId.ivory => ivory,
    ShareCardThemeId.midnight => midnight,
    ShareCardThemeId.sage => sage,
    ShareCardThemeId.terracotta => terracotta,
    ShareCardThemeId.graphite => graphite,
  };

  /// Mevcut tema hariç rastgele başka bir tema döndürür
  static ShareCardTheme randomOther(ShareCardTheme current, math.Random rng) {
    final others = all.where((t) => t.id != current.id).toList();
    return others[rng.nextInt(others.length)];
  }
}

/// 1. Sekiz köşeli geometrik yıldız dokusu (merkez metin alanı ferah kalır)
class StarLatticePainter extends CustomPainter {
  final Color color;
  final Color highlightColor;
  final bool isDark;

  const StarLatticePainter({
    required this.color,
    required this.highlightColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final isStory = size.height / size.width > 1.5;
    final topInset = isStory ? 44.0 : 18.0;
    final bottomInset = isStory ? 48.0 : 18.0;

    // Üst merkezde çok hafif derinlik ışığı
    final glowRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.55),
        radius: 0.9,
        colors: [
          highlightColor.withValues(alpha: isDark ? 0.08 : 0.06),
          highlightColor.withValues(alpha: 0),
        ],
      ).createShader(glowRect);
    canvas.drawRect(glowRect, glowPaint);

    // Çevre yıldız dokusu (merkezden kenarlara doğru yumuşak opaklık)
    const spacing = 52.0;
    final rows = (size.height / spacing).ceil() + 1;
    final cols = (size.width / spacing).ceil() + 1;
    final cx = size.width / 2;
    final cy = size.height / 2;

    for (var r = 0; r <= rows; r++) {
      final y = r * spacing;
      final xOffset = r.isEven ? 0.0 : spacing / 2;
      for (var c = 0; c <= cols; c++) {
        final center = Offset(c * spacing + xOffset, y);

        // Merkeze normalize uzaklık: 0 = tam merkez, >= 1 = kenar
        final nx = (center.dx - cx).abs() / (size.width * 0.44);
        final ny = (center.dy - cy).abs() / (size.height * 0.42);
        final edgeFactor = math.max(nx, ny);
        if (edgeFactor < 0.72) continue;

        final fade = ((edgeFactor - 0.72) / 0.35).clamp(0.0, 1.0);
        final alpha = (isDark ? 0.16 : 0.14) * fade;

        final starPaint = Paint()
          ..color = color.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.85
          ..isAntiAlias = true;

        final dotPaint = Paint()
          ..color = highlightColor.withValues(alpha: alpha * 0.9)
          ..style = PaintingStyle.fill
          ..isAntiAlias = true;

        canvas.drawPath(_eightPointStar(center, 8.2, 3.6), starPaint);
        canvas.drawCircle(center, 1.0, dotPaint);
      }
    }

    // Zarif ince çerçeve
    final frameRect = RRect.fromLTRBR(
      18,
      topInset,
      size.width - 18,
      size.height - bottomInset,
      const Radius.circular(10),
    );
    final framePaint = Paint()
      ..color = highlightColor.withValues(alpha: isDark ? 0.24 : 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..isAntiAlias = true;
    canvas.drawRRect(frameRect, framePaint);
  }

  Path _eightPointStar(Offset center, double outerR, double innerR) {
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final angle = -math.pi / 2 + i * (math.pi / 8);
      final r = i.isEven ? outerR : innerR;
      final pt = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant StarLatticePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.highlightColor != highlightColor ||
      oldDelegate.isDark != isDark;
}

/// 2. İnce çift mihrap kemeri + tepe elmas detayı
class MihrabFramePainter extends CustomPainter {
  final Color color;
  final Color accentColor;
  final bool isDark;

  const MihrabFramePainter({
    required this.color,
    required this.accentColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final isStory = size.height / size.width > 1.5;
    final outerLeft = size.width * 0.06;
    final outerRight = size.width * 0.94;
    final outerTop = isStory ? 42.0 : 18.0;
    final outerBottom = size.height - (isStory ? 46.0 : 18.0);
    final outerShoulder = outerTop + (isStory ? 66.0 : 54.0);
    final centerX = size.width / 2;

    final outerPaint = Paint()
      ..color = color.withValues(alpha: isDark ? 0.36 : 0.48)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final innerPaint = Paint()
      ..color = color.withValues(alpha: isDark ? 0.22 : 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final accentPaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.65 : 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // Dış kemer
    canvas.drawPath(
      _archPath(
        centerX: centerX,
        left: outerLeft,
        right: outerRight,
        top: outerTop,
        shoulder: outerShoulder,
        bottom: outerBottom,
      ),
      outerPaint,
    );

    // İç kemer
    const gap = 8.0;
    canvas.drawPath(
      _archPath(
        centerX: centerX,
        left: outerLeft + gap,
        right: outerRight - gap,
        top: outerTop + gap,
        shoulder: outerShoulder + gap * 0.5,
        bottom: outerBottom - gap,
      ),
      innerPaint,
    );

    // Alt taban birleştirici ince çizgiler
    canvas.drawLine(
      Offset(outerLeft, outerBottom),
      Offset(outerRight, outerBottom),
      outerPaint,
    );
    canvas.drawLine(
      Offset(outerLeft + gap, outerBottom - gap),
      Offset(outerRight - gap, outerBottom - gap),
      innerPaint,
    );

    // Kemer tepesinde küçük elmas detayı
    final diamondY = outerTop + 16.0;
    final diamond = Path()
      ..moveTo(centerX, diamondY - 4.5)
      ..lineTo(centerX + 3.8, diamondY)
      ..lineTo(centerX, diamondY + 4.5)
      ..lineTo(centerX - 3.8, diamondY)
      ..close();
    canvas.drawPath(diamond, accentPaint);
  }

  Path _archPath({
    required double centerX,
    required double left,
    required double right,
    required double top,
    required double shoulder,
    required double bottom,
  }) {
    final controlX = (centerX - left) * 0.26;
    final curveH = shoulder - top;
    return Path()
      ..moveTo(left, bottom)
      ..lineTo(left, shoulder)
      ..cubicTo(
        left,
        top + curveH * 0.34,
        centerX - controlX,
        top,
        centerX,
        top,
      )
      ..cubicTo(
        centerX + controlX,
        top,
        right,
        top + curveH * 0.34,
        right,
        shoulder,
      )
      ..lineTo(right, bottom);
  }

  @override
  bool shouldRepaint(covariant MihrabFramePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.isDark != isDark;
}

/// 3. Köşelerde minimalist ince botanik çizgiler (metin alanı tamamen boş)
class BotanicalCornerPainter extends CustomPainter {
  final Color color;
  final TextDirection textDirection;

  const BotanicalCornerPainter({
    required this.color,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final isStory = size.height / size.width > 1.5;
    final top = isStory ? 44.0 : 18.0;
    final bottom = size.height - (isStory ? 48.0 : 18.0);

    // Dış ince çerçeve (simetrik)
    final framePaint = Paint()
      ..color = color.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..isAntiAlias = true;
    canvas.drawRRect(
      RRect.fromLTRBR(
        18,
        top,
        size.width - 18,
        bottom,
        const Radius.circular(8),
      ),
      framePaint,
    );

    // Asimetrik köşe dalları: RTL'de sadece süs katmanı aynalanır
    canvas.save();
    if (textDirection == TextDirection.rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final stemPaint = Paint()
      ..color = color.withValues(alpha: 0.36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final leafPaint = Paint()
      ..color = color.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // Sağ üst köşe dalı
    _drawCornerBranch(
      canvas,
      origin: Offset(size.width - 18, top + 6),
      flipX: -1,
      flipY: 1,
      stemPaint: stemPaint,
      leafPaint: leafPaint,
    );

    // Sol alt köşe dalı
    _drawCornerBranch(
      canvas,
      origin: Offset(18, bottom - 6),
      flipX: 1,
      flipY: -1,
      stemPaint: stemPaint,
      leafPaint: leafPaint,
    );

    canvas.restore();
  }

  void _drawCornerBranch(
    Canvas canvas, {
    required Offset origin,
    required double flipX,
    required double flipY,
    required Paint stemPaint,
    required Paint leafPaint,
  }) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(flipX, flipY);

    final stem = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(18, 22, 54, 48);
    canvas.drawPath(stem, stemPaint);

    _drawLeaf(canvas, const Offset(12, 13), 0.15, 17, 5.2, leafPaint);
    _drawLeaf(canvas, const Offset(22, 22), 1.30, 16, 4.8, leafPaint);
    _drawLeaf(canvas, const Offset(35, 34), 0.30, 15, 4.5, leafPaint);
    _drawLeaf(canvas, const Offset(48, 44), 0.95, 13, 4.0, leafPaint);

    canvas.restore();
  }

  void _drawLeaf(
    Canvas canvas,
    Offset base,
    double angle,
    double length,
    double halfWidth,
    Paint paint,
  ) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);

    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.45, -halfWidth, length, 0)
      ..quadraticBezierTo(length * 0.45, halfWidth, 0, 0);
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset.zero, Offset(length * 0.68, 0), paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BotanicalCornerPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.textDirection != textDirection;
}

/// 4. Basamaklı klasik çerçeve (Toprak) veya modern editoryal köşe çerçevesi (Antrasit)
class GeometricFramePainter extends CustomPainter {
  final Color color;
  final Color accentColor;
  final bool stepped;

  const GeometricFramePainter({
    required this.color,
    required this.accentColor,
    required this.stepped,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final isStory = size.height / size.width > 1.5;
    final top = isStory ? 44.0 : 18.0;
    final bottom = size.height - (isStory ? 48.0 : 18.0);
    const left = 18.0;
    final right = size.width - 18.0;

    if (stepped) {
      _paintStepped(canvas, left, top, right, bottom);
    } else {
      _paintEditorial(canvas, left, top, right, bottom);
    }
  }

  void _paintStepped(Canvas canvas, double l, double t, double r, double b) {
    const n = 14.0;
    final outerPaint = Paint()
      ..color = color.withValues(alpha: 0.46)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..strokeJoin = StrokeJoin.miter
      ..isAntiAlias = true;

    final innerPaint = Paint()
      ..color = color.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..isAntiAlias = true;

    final dotPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawPath(_steppedRect(l, t, r, b, n), outerPaint);
    canvas.drawPath(
      _steppedRect(l + 6, t + 6, r - 6, b - 6, n - 3),
      innerPaint,
    );

    // Dört dış köşe oyuğunda küçük vurgu noktası
    for (final pt in [
      Offset(l + n * 0.45, t + n * 0.45),
      Offset(r - n * 0.45, t + n * 0.45),
      Offset(r - n * 0.45, b - n * 0.45),
      Offset(l + n * 0.45, b - n * 0.45),
    ]) {
      canvas.drawCircle(pt, 1.8, dotPaint);
    }
  }

  Path _steppedRect(double l, double t, double r, double b, double n) => Path()
    ..moveTo(l + n, t)
    ..lineTo(r - n, t)
    ..lineTo(r - n, t + n)
    ..lineTo(r, t + n)
    ..lineTo(r, b - n)
    ..lineTo(r - n, b - n)
    ..lineTo(r - n, b)
    ..lineTo(l + n, b)
    ..lineTo(l + n, b - n)
    ..lineTo(l, b - n)
    ..lineTo(l, t + n)
    ..lineTo(l + n, t + n)
    ..close();

  void _paintEditorial(Canvas canvas, double l, double t, double r, double b) {
    final basePaint = Paint()
      ..color = color.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..isAntiAlias = true;

    final cornerPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.square
      ..isAntiAlias = true;

    canvas.drawRect(Rect.fromLTRB(l, t, r, b), basePaint);

    // Dört köşede belirgin bakır/altın L köşebentler
    const arm = 18.0;
    final corners = Path()
      // Sol üst
      ..moveTo(l, t + arm)
      ..lineTo(l, t)
      ..lineTo(l + arm, t)
      // Sağ üst
      ..moveTo(r - arm, t)
      ..lineTo(r, t)
      ..lineTo(r, t + arm)
      // Sağ alt
      ..moveTo(r, b - arm)
      ..lineTo(r, b)
      ..lineTo(r - arm, b)
      // Sol alt
      ..moveTo(l + arm, b)
      ..lineTo(l, b)
      ..lineTo(l, b - arm);
    canvas.drawPath(corners, cornerPaint);

    // Üst ve alt orta kısa vurgu çizgisi
    final cx = (l + r) / 2;
    canvas.drawLine(Offset(cx - 22, t), Offset(cx + 22, t), cornerPaint);
    canvas.drawLine(Offset(cx - 22, b), Offset(cx + 22, b), cornerPaint);
  }

  @override
  bool shouldRepaint(covariant GeometricFramePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.stepped != stepped;
}
