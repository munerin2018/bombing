// =============================================================
// models.dart
// 爆撃のデータと固定値。
//   ・物理（落下）・命中判定 は logic.dart
//   ・画面（ループ・入力・UI）は game_screen.dart
//   ・描画は bomb_painter.dart
// 座標はワールド座標で統一します。
// =============================================================

enum GameState { ready, playing, cleared, gameOver }

class World {
  static const double width = 400;
  static const double height = 300;
  static const double gravity = 500;
  static const double planeY = 36; // 飛行機の高さ
  static const double groundY = 270; // 地面の高さ
  static const int bombsTotal = 12; // 残弾
}

// 2次元ベクトル
class Vec2 {
  double x;
  double y;
  Vec2(this.x, this.y);
}

// 爆弾。投下時の飛行機の横速度を引き継ぐ。
class Bomb {
  Vec2 pos;
  Vec2 vel;
  Bomb({required this.pos, required this.vel});
}

// 地上目標（建物）。
//   x         … 中心
//   halfWidth … 横幅の半分
//   destroyed … 破壊済みか
class Target {
  final double x;
  final double halfWidth;
  bool destroyed;
  Target({required this.x, required this.halfWidth, this.destroyed = false});
}
