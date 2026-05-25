import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controller/bhasha_controller.dart';

/// Automatically wraps [child] in a [Directionality] widget that matches
/// the currently active locale's text direction (RTL or LTR).
///
/// Place this around your [MaterialApp] or any sub-tree that must respond
/// to RTL changes at runtime.
class RtlWrapper extends StatelessWidget {
  const RtlWrapper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BhashaController>();
    return Directionality(
      textDirection: controller.textDirection,
      child: child,
    );
  }
}
