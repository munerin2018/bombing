// ロジック（logic.dart）の自動テストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:bombing/game/logic.dart';
import 'package:bombing/game/models.dart';

void main() {
  group('爆弾の落下', () {
    test('重力で下向き速度が増え、横は等速', () {
      final b = Bomb(pos: Vec2(0, 0), vel: Vec2(100, 0));
      stepBomb(b, 0.1, 500);
      expect(b.vel.y, closeTo(50, 1e-6));
      expect(b.pos.x, closeTo(10, 1e-6));
    });
    test('地面到達の判定', () {
      final b = Bomb(pos: Vec2(0, World.groundY), vel: Vec2(0, 0));
      expect(reachedGround(b, World.groundY), isTrue);
      final high = Bomb(pos: Vec2(0, 0), vel: Vec2(0, 0));
      expect(reachedGround(high, World.groundY), isFalse);
    });
  });

  group('命中判定', () {
    test('範囲内なら命中', () {
      final t = Target(x: 100, halfWidth: 20);
      expect(hitsTarget(110, t), isTrue);
      expect(hitsTarget(125, t), isFalse);
    });
    test('破壊済みは命中しない', () {
      final t = Target(x: 100, halfWidth: 20, destroyed: true);
      expect(hitsTarget(100, t), isFalse);
    });
  });

  group('クリア判定', () {
    test('全部破壊でクリア', () {
      final ts = [
        Target(x: 10, halfWidth: 5, destroyed: true),
        Target(x: 30, halfWidth: 5, destroyed: true),
      ];
      expect(allDestroyed(ts), isTrue);
      expect(remainingTargets(ts), 0);
    });
    test('残りがあれば未クリア', () {
      final ts = [
        Target(x: 10, halfWidth: 5, destroyed: true),
        Target(x: 30, halfWidth: 5),
      ];
      expect(allDestroyed(ts), isFalse);
      expect(remainingTargets(ts), 1);
    });
  });
}
