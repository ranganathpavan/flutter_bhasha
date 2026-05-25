import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controller/bhasha_controller.dart';

/// BuildContext extensions — the primary developer-facing API.
///
/// Usage:
///   context.tr("hello")
///   context.tr("welcome", params: {"name": "Ranganath Pavan"})
///   context.setLocale(teLocale)
extension BhashaContextExtension on BuildContext {
  /// Translates [key] using the active locale.
  String tr(String key, {Map<String, dynamic>? params}) =>
      read<BhashaController>().translate(key, params: params);

  /// Returns the active [BhashaController] without subscribing to changes.
  BhashaController get bhasha => read<BhashaController>();

  /// Returns the active [BhashaController] and subscribes to locale changes.
  BhashaController get bhashaWatch => watch<BhashaController>();

  /// Switches to [locale].
  Future<void> setLocale(locale) => read<BhashaController>().setLocale(locale);
}

/// String extension — call translations directly on key strings.
///
/// Requires [BhashaController] to be initialized before use.
///
/// Usage:
///   "hello".tr()
///   "welcome".tr(params: {"name": "Ranganath Pavan"})
extension BhashaStringExtension on String {
  String tr({Map<String, dynamic>? params}) =>
      BhashaController.instance.translate(this, params: params);
}
