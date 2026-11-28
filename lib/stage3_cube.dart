import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;

/// STAGE 3 — a real cube: six faces, each its own widget, placed in 3D
/// with Matrix4 transforms. Flutter has no depth buffer, so we cull the
/// faces that point away from the camera — a cube is convex, so the
/// remaining faces can never overlap each other.
class Stage3BouncingCube extends StatefulWidget {
  const Stage3BouncingCube({super.key});

  @override
  State<Stage3BouncingCube> createState() => _Stage3BouncingCubeState();
}

class _Stage3BouncingCubeState extends State<Stage3BouncingCube>
    with SingleTickerProviderStateMixin {
  static const double cubeSize = 120; // edge length, logical pixels
  static const double speed = 260; // logical pixels per second
  static const double spinSpeedX = 0.9; // radians per second
  static const double spinSpeedY = 1.4; // radians per second

  // A rotating cube is wider than its face: the farthest corner sits half
  // the space diagonal from the center (√3/2 ≈ 0.87 × size). Rounded up a
  // little because perspective magnifies the near corners.
  static const double radius = cubeSize * 0.9;

  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  Offset _center = const Offset(140, 220); // center of the cube this time
  late Offset _velocity; // logical pixels per second, per axis
  double _rotX = 0; // rotation around the x-axis, radians
  double _rotY = 0; // rotation around the y-axis, radians

  Size _bounds = Size.zero; // playfield size, filled in by LayoutBuilder

  @override
  void initState() {
    super.initState();
    // Launch on a random diagonal (40°–65°, random corner) so the cube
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

    var center = _center + _velocity * dt;
    var vel = _velocity;

    if (center.dx < radius) {
      center = Offset(radius, center.dy);
      vel = Offset(vel.dx.abs(), vel.dy);
    } else if (center.dx > _bounds.width - radius) {
      center = Offset(_bounds.width - radius, center.dy);
      vel = Offset(-vel.dx.abs(), vel.dy);
    }
    if (center.dy < radius) {
      center = Offset(center.dx, radius);
      vel = Offset(vel.dx, vel.dy.abs());
    } else if (center.dy > _bounds.height - radius) {
      center = Offset(center.dx, _bounds.height - radius);
      vel = Offset(vel.dx, -vel.dy.abs());
    }

    setState(() {
      _center = center;
      _velocity = vel;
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
                left: _center.dx - cubeSize / 2,
                top: _center.dy - cubeSize / 2,
                child: Cube(size: cubeSize, rotX: _rotX, rotY: _rotY),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Draws a cube of the given edge length, rotated by [rotX] and [rotY].
class Cube extends StatelessWidget {
  const Cube({
    super.key,
    required this.size,
    required this.rotX,
    required this.rotY,
  });

  final double size;
  final double rotX;
  final double rotY;

  /// Each face starts life as the FRONT face (facing the camera) and is
  /// rotated into position around the cube's center.
  static final List<Matrix4> _faceRotations = [
    Matrix4.identity(), // front
    Matrix4.rotationY(pi), // back
    Matrix4.rotationY(pi / 2), // left
    Matrix4.rotationY(-pi / 2), // right
    Matrix4.rotationX(pi / 2), // bottom (y points DOWN in Flutter)
    Matrix4.rotationX(-pi / 2), // top
  ];

  /// One distinct colour per face, in the same order as _faceRotations —
  /// makes the cube far easier to read as it tumbles.
  static const List<Color> _faceColors = [
    Color(0xFFEF5350), // front  — red
    Color(0xFF66BB6A), // back   — green
    Color(0xFF42A5F5), // left   — blue
    Color(0xFFFFA726), // right  — orange
    Color(0xFFAB47BC), // bottom — purple
    Color(0xFF26C6DA), // top    — cyan
  ];

  @override
  Widget build(BuildContext context) {
    // The cube's current orientation — same order as the paint transform
    // below, but WITHOUT perspective: this one is only for the math.
    final cubeRotation = Matrix4.identity()
      ..rotateX(rotX)
      ..rotateY(rotY);

    final faces = <Widget>[];
    for (var i = 0; i < _faceRotations.length; i++) {
      final faceRotation = _faceRotations[i];
      // The face's outward normal: its own "minus z" axis (toward the
      // camera), pushed through every rotation it inherits.
      final normal =
          cubeRotation.multiplied(faceRotation).transform3(Vector3(0, 0, -1));

      // Back-face culling: normal.z >= 0 means the face points away from
      // the camera, so nothing of it can be visible. Skip it entirely.
      if (normal.z >= 0) continue;

      // Each face keeps its OWN colour, shaded by how directly it looks at
      // the camera: full colour when it faces us, darkened when edge-on.
      final shade = 0.4 + 0.6 * -normal.z; // 0.4 (edge-on) .. 1.0 (facing)
      final color = Color.lerp(Colors.black, _faceColors[i], shade)!;

      faces.add(
        Transform(
          alignment: Alignment.center,
          // Slide the face forward by half an edge, then rotate it into
          // place. Combined with the outer transform this becomes:
          // perspective ∘ cube rotation ∘ face placement.
          transform: faceRotation.clone()
            ..translateByVector3(Vector3(0, 0, -size / 2)),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: Colors.white24, width: 1.5),
            ),
          ),
        ),
      );
    }

    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) // perspective, same trick as Stage 2
        ..rotateX(rotX)
        ..rotateY(rotY),
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(clipBehavior: Clip.none, children: faces),
      ),
    );
  }
}
