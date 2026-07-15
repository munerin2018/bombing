// =============================================================
// game_screen.dart
// 爆撃本体（画面・ループ・入力・UI）。
//   ・飛行機が上を左右に飛ぶ。タップで爆弾を投下
//   ・爆弾は飛行機の横速度を引き継いで落下、地上目標に命中で破壊
//   ・全目標を壊せばクリア、残弾が尽きたら終了
// 計算は logic.dart、描画は bomb_painter.dart に分けています。
// =============================================================

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'bomb_painter.dart';
import 'logic.dart';
import 'models.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();

  double _planeX = 0;
  double _planeSpeed = 120;
  final List<Bomb> _bombs = [];
  List<Target> _targets = [];
  int _bombsLeft = World.bombsTotal;
  int _score = 0;
  GameState _state = GameState.ready;

  Timer? _timer;
  static const double _dt = 0.016;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    _planeX = 0;
    _planeSpeed = 120;
    _bombs.clear();
    _bombsLeft = World.bombsTotal;
    _score = 0;
    _targets = _makeTargets();
    _state = GameState.playing;

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) => _tick());
    setState(() {});
  }

  // 地上にランダムな幅で建物を並べる
  List<Target> _makeTargets() {
    final list = <Target>[];
    double x = 40;
    while (x < World.width - 30) {
      final hw = 14 + _random.nextDouble() * 16;
      list.add(Target(x: x + hw, halfWidth: hw));
      x += hw * 2 + 20 + _random.nextDouble() * 30;
    }
    return list;
  }

  void _tick() {
    if (_state != GameState.playing) return;

    // 飛行機の移動（端で折り返し）
    _planeX += _planeSpeed * _dt;
    if (_planeX > World.width) _planeX = 0; // 右端→左端へループ

    // 爆弾の落下＆命中
    for (final b in _bombs) {
      stepBomb(b, _dt, World.gravity);
    }
    _resolveBombs();

    // 勝敗
    if (allDestroyed(_targets)) {
      _state = GameState.cleared;
      _timer?.cancel();
    } else if (_bombsLeft <= 0 && _bombs.isEmpty) {
      _state = GameState.gameOver;
      _timer?.cancel();
    }
    setState(() {});
  }

  void _resolveBombs() {
    _bombs.removeWhere((b) {
      if (reachedGround(b, World.groundY)) {
        // 命中した目標を探す
        for (final t in _targets) {
          if (hitsTarget(b.pos.x, t)) {
            t.destroyed = true;
            _score += 100;
            break;
          }
        }
        return true; // 着弾した爆弾は消す
      }
      // 画面外（横）に出たら消す
      return b.pos.x < -10 || b.pos.x > World.width + 10;
    });
  }

  // タップ＝投下
  void _drop() {
    if (_state == GameState.ready ||
        _state == GameState.cleared ||
        _state == GameState.gameOver) {
      _start();
      return;
    }
    if (_bombsLeft <= 0) return;
    _bombsLeft--;
    _bombs.add(Bomb(
      pos: Vec2(_planeX, World.planeY + 6),
      vel: Vec2(_planeSpeed, 0), // 飛行機の横速度を引き継ぐ
    ));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF90CAF9),
      body: SafeArea(
        child: Column(
          children: [
            _buildStatusBar(),
            Expanded(child: Center(child: _buildField())),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('SCORE $_score',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text('💣 残弾 $_bombsLeft'),
          Text('目標 ${remainingTargets(_targets)}'),
        ],
      ),
    );
  }

  Widget _buildField() {
    return AspectRatio(
      aspectRatio: World.width / World.height,
      child: GestureDetector(
        onTapDown: (_) => _drop(),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: BombPainter(
                  planeX: _planeX,
                  bombs: _bombs,
                  targets: _targets,
                ),
              ),
            ),
            if (_state == GameState.ready)
              _buildOverlay('💣 爆撃', 'Start（タップ）'),
            if (_state == GameState.cleared)
              _buildOverlay('🎉 全目標を破壊！ SCORE $_score', 'もう一度'),
            if (_state == GameState.gameOver)
              _buildOverlay('終了（残り目標 ${remainingTargets(_targets)}）', 'もう一度'),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlay(String title, String button) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.55),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _start,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                  textStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
                child: Text(button),
              ),
              const SizedBox(height: 10),
              const Text('タップで爆弾を投下。飛行機の速度で前に落ちるよ',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
