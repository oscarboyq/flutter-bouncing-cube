import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'stage1_bouncing_box.dart';
import 'stage2_spinning_card.dart';
import 'stage3_cube.dart';

/// Which demo to run: 1 = bouncing box, 2 = spinning card, 3 = full 3D cube.
/// Pick at launch: flutter run --release --dart-define=STAGE=2
const int stage = int.fromEnvironment('STAGE', defaultValue: 3);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Hide the status bar and navigation for clean screen recordings.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const DemoApp());
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: switch (stage) {
        1 => const Stage1BouncingBox(),
        2 => const Stage2SpinningCard(),
        _ => const Stage3BouncingCube(),
      },
    );
  }
}
