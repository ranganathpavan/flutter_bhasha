import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controller/bhasha_controller.dart';

/// Wraps the widget tree with a [ChangeNotifierProvider] for [BhashaController].
///
/// Place this at the root of your app, above [MaterialApp].
///
/// ```dart
/// BhashaProvider(
///   controller: controller,
///   child: MaterialApp(...),
/// )
/// ```
class BhashaProvider extends StatelessWidget {
  const BhashaProvider({
    super.key,
    required this.controller,
    required this.child,
  });

  final BhashaController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BhashaController>.value(
      value: controller,
      child: child,
    );
  }
}

/// Convenience builder that rebuilds whenever the locale changes.
///
/// ```dart
/// BhashaBuilder(
///   builder: (context, controller, _) => Text(controller.translate("hello")),
/// )
/// ```
class BhashaBuilder extends StatelessWidget {
  const BhashaBuilder({super.key, required this.builder});

  final Widget Function(
    BuildContext context,
    BhashaController controller,
    Widget? child,
  ) builder;

  @override
  Widget build(BuildContext context) {
    return Consumer<BhashaController>(builder: builder);
  }
}
