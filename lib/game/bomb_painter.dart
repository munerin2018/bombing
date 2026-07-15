// =============================================================
// bomb_painter.dart
// 爆撃の描画担当（CustomPainter）。
//   ・空・地面
//   ・飛行機・落下中の爆弾
//   ・地上目標（建物。破壊済みは瓦礫として低く表示）
// ワールド座標を画面サイズへ拡大して描きます。
// =============================================================

import 'package:flutter/material.dart';

import 'models.dart';

class BombPainter extends CustomPainter {
  final double planeX;
  final List<Bomb> bombs;
  final List<Target> targets;

  BombPainter({required this.planeX, required this.bombs, required this.targets});

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / World.width;
    Offset sp(double x, double y) => Offset(x * scale, y * scale);

    // 空
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF90CAF9));
    // 地面
    final gTop = World.groundY * scale;
    canvas.drawRect(Rect.fromLTWH(0, gTop, size.width, size.height - gTop),
        Paint()..color = const Color(0xFF7CB342));

    // 目標（建物）
    for (final t in targets) {
      final h = t.destroyed ? 8.0 : 36.0; // 破壊済みは低い瓦礫
      final color = t.destroyed ? Colors.grey : const Color(0xFF455A64);
      canvas.drawRect(
        Rect.fromLTWH(
          (t.x - t.halfWidth) * scale,
          (World.groundY - h) * scale,
          t.halfWidth * 2 * scale,
          h * scale,
        ),
        Paint()..color = color,
      );
    }

    // 飛行機（簡単な三角＋胴体）
    final px = planeX * scale;
    final py = World.planeY * scale;
    final body = Paint()..color = const Color(0xFF37474F);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(px - 16 * scale, py - 5 * scale, 32 * scale, 10 * scale),
          Radius.circular(5 * scale)),
      body,
    );

    // 爆弾
    final bombPaint = Paint()..color = Colors.black;
    for (final b in bombs) {
      canvas.drawCircle(sp(b.pos.x, b.pos.y), 5 * scale, bombPaint);
    }
  }

  @override
  bool shouldRepaint(covariant BombPainter oldDelegate) => true;
}
