import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// ScrollBehavior yang memungkinkan drag-to-scroll di semua perangkat pointer
/// (mouse, touch, trackpad, stylus), sehingga di web atau desktop bisa digulir
/// dengan mengklik dan menggeser seperti layar sentuh HP atau tablet.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}
