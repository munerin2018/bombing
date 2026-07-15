// =============================================================
// logic.dart
// 爆撃の計算部分（純粋なロジック）。
//   ・爆弾を1フレーム分落とす（重力＋横速度）
//   ・地面に到達したか
//   ・地上目標への命中判定
//   ・全目標を破壊したか
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'models.dart';

// 爆弾を dt 秒ぶん進める（bomb を直接書き換える）。
void stepBomb(Bomb bomb, double dt, double gravity) {
  bomb.vel.y += gravity * dt;
  bomb.pos.x += bomb.vel.x * dt;
  bomb.pos.y += bomb.vel.y * dt;
}

// 爆弾が地面の高さまで落ちたか。
bool reachedGround(Bomb bomb, double groundY) => bomb.pos.y >= groundY;

// 爆弾の x が、破壊されていない目標の範囲内にあるか。
bool hitsTarget(double bombX, Target target) {
  if (target.destroyed) return false;
  return (bombX - target.x).abs() <= target.halfWidth;
}

// すべての目標が破壊されたか。
bool allDestroyed(List<Target> targets) =>
    targets.every((t) => t.destroyed);

// 残っている目標の数。
int remainingTargets(List<Target> targets) =>
    targets.where((t) => !t.destroyed).length;
