import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// STAGE 2 — the same bouncing box, but now it rotates in 3D.
/// One Matrix4 with a perspective entry turns a flat widget into
/// something that visibly has depth.
class Stage2SpinningCard extends StatefulWidget {
  const Stage2SpinningCard({super.key});

  @override
  State<Stage2SpinningCard> createState() => _Stage2SpinningCardState();
}

class _Stage2SpinningCardState extends State<Stage2SpinningCard>
    with SingleTickerProviderStateMixin {
  static const double boxSize = 110; // width & height, logical pixels
  static const double speed = 260; // logical pixels per second
  static const double spinSpeedX = 0.9; // radians per second
  static const double spinSpeedY = 1.4; // radians per second

  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  Offset _position = const Offset(40, 120); // top-left corner of the card
  late Offset _velocity; // logical pixels per second, per axis
  double _rotX = 0; // rotation around the x-axis, radians
  double _rotY = 0; // rotation around the y-axis, radians

  Size _bounds = Size.zero; // playfield size, filled in by LayoutBuilder

  @override
  void initState() {
    super.initState();
    // Launch on a random diagonal (40°–65°, random corner) so the card
    // sweeps the whole screen instead of sliding flat along one edge.
    final rng = Random();
    final theta = (40 + rng.nextDouble() * 25) * pi / 180;
    _velocity = Offset(cos(theta) * (rng.nextBool() ? 1 : -1),
                       sin(theta) * (rng.nextBool() ? 1 : -1)) *
        speed;
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    double dt = (elapsed - _lastElapsed).inMicroseconds / 1e6;
    _lastElapsed = elapsed;
    dt = min(dt, 1 / 20);

    if (_bounds == Size.zero) return;

    var pos = _position + _velocity * dt;
    var vel = _velocity;

    if (pos.dx < 0) {
      pos = Offset(0, pos.dy);
      vel = Offset(vel.dx.abs(), vel.dy);
    } else if (pos.dx > _bounds.width - boxSize) {
      pos = Offset(_bounds.width - boxSize, pos.dy);
      vel = Offset(-vel.dx.abs(), vel.dy);
    }
    if (pos.dy < 0) {
      pos = Offset(pos.dx, 0);
      vel = Offset(vel.dx, vel.dy.abs());
    } else if (pos.dy > _bounds.height - boxSize) {
      pos = Offset(pos.dx, _bounds.height - boxSize);
      vel = Offset(vel.dx, -vel.dy.abs());
    }

    setState(() {
      _position = pos;
      _velocity = vel;
      // Angles just keep growing — rotation wraps around naturally.
      _rotX += spinSpeedX * dt;
      _rotY += spinSpeedY * dt;
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: LayoutBuilder(
        builder: (context, constraints) {
          _bounds = constraints.biggest;
          return Stack(
            children: [
              Positioned(
                left: _position.dx,
                top: _position.dy,
                child: Transform(
                  alignment: Alignment.center, // rotate around the middle
                  transform: Matrix4.identity()
                    // The magic line: entry (row 3, col 2) feeds each
                    // point's z-distance into the scale — farther away
                    // means smaller. That's what makes it look 3D.
                    ..setEntry(3, 2, 0.001)
                    ..rotateX(_rotX)
                    ..rotateY(_rotY),
                  child: Container(
                    width: boxSize,
                    height: boxSize,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF42A5F5), Color(0xFFAB47BC)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white24, width: 2),
                    ),
                    child: const Center(child: FlutterLogo(size: 56)),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
