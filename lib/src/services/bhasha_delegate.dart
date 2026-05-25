import 'package:flutter/material.dart';
import '../controller/bhasha_controller.dart';

/// Flutter [LocalizationsDelegate] that integrates [BhashaController] with
/// Flutter's built-in localization infrastructure.
///
/// Add this to [MaterialApp.localizationsDelegates] alongside the standard
/// Flutter delegates.
class BhashaDelegate extends LocalizationsDelegate<BhashaController> {
  const BhashaDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<BhashaController> load(Locale locale) async {
    final controller = BhashaController.instance;
    final code = locale.countryCode != null
        ? '${locale.languageCode}_${locale.countryCode}'
        : locale.languageCode;
    await controller.setLocaleByCode(code);
    return controller;
  }

  @override
  bool shouldReload(BhashaDelegate old) => false;
}
