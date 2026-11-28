import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// STAGE 1 — a flat box that launches in a random direction and bounces
/// off the screen edges. No AnimationController, no Tween, no Curve:
/// just a raw Ticker and two Offsets (position + velocity).
class Stage1BouncingBox extends StatefulWidget {
  const Stage1BouncingBox({super.key});

  @override
  State<Stage1BouncingBox> createState() => _Stage1BouncingBoxState();
}

class _Stage1BouncingBoxState extends State<Stage1BouncingBox>
    with SingleTickerProviderStateMixin {
  static const double boxSize = 100; // width & height, logical pixels
  static const double speed = 260; // logical pixels per second

  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  Offset _position = const Offset(40, 120); // top-left corner of the box
  late Offset _velocity; // logical pixels per second, per axis

  Size _bounds = Size.zero; // playfield size, filled in by LayoutBuilder

  @override
  void initState() {
    super.initState();
    // Launch on a random DIAGONAL (40°–65° from horizontal, into a random
    // corner). A near-flat angle would just slide the box along one edge;
    // a diagonal makes it sweep the whole screen.
    final rng = Random();
    final theta = (40 + rng.nextDouble() * 25) * pi / 180;
    _velocity = Offset(cos(theta) * (rng.nextBool() ? 1 : -1),
                       sin(theta) * (rng.nextBool() ? 1 : -1)) *
        speed;
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    // Seconds since the PREVIOUS frame — not a constant!
    // ~16.6 ms on a 60 Hz screen, ~8.3 ms at 120 Hz.
    double dt = (elapsed - _lastElapsed).inMicroseconds / 1e6;
    _lastElapsed = elapsed;
    // If the app was paused, one giant dt would teleport the box.
    dt = min(dt, 1 / 20);

    // The very first tick fires before the first layout — no bounds yet.
    if (_bounds == Size.zero) return;

    var pos = _position + _velocity * dt;
    var vel = _velocity;

    // Bounce: crossed an edge? Snap back onto it and point the velocity
    // away from the wall. abs() guarantees we can never get stuck.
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
                child: Container(
                  width: boxSize,
                  height: boxSize,
                  decoration: BoxDecoration(
                    color: const Color(0xFF42A5F5),
                    borderRadius: BorderRadius.circular(12),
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
