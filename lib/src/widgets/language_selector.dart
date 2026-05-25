import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controller/bhasha_controller.dart';
import '../models/bhasha_locale.dart';

/// A ready-to-use dropdown widget that lets the user pick a supported locale.
///
/// ```dart
/// LanguageSelectorDropdown()
/// ```
class LanguageSelectorDropdown extends StatelessWidget {
  const LanguageSelectorDropdown({
    super.key,
    this.style,
    this.icon,
    this.underline,
    this.onChanged,
  });

  final TextStyle? style;
  final Widget? icon;
  final Widget? underline;
  final void Function(BhashaLocale)? onChanged;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BhashaController>();
    return DropdownButton<BhashaLocale>(
      value: controller.currentLocale,
      icon: icon ?? const Icon(Icons.language),
      underline: underline ?? const SizedBox.shrink(),
      style: style,
      items: controller.supportedLocales.map((locale) {
        return DropdownMenuItem<BhashaLocale>(
          value: locale,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (locale.flagEmoji != null) ...[
                Text(locale.flagEmoji!, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 6),
              ],
              Text(locale.nativeName ?? locale.displayName),
            ],
          ),
        );
      }).toList(),
      onChanged: (selected) {
        if (selected != null) {
          controller.setLocale(selected);
          onChanged?.call(selected);
        }
      },
    );
  }
}

/// A list-tile based language picker suitable for settings screens.
class LanguageSelectorListTile extends StatelessWidget {
  const LanguageSelectorListTile({
    super.key,
    this.title,
    this.onChanged,
  });

  final String? title;
  final void Function(BhashaLocale)? onChanged;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BhashaController>();
    return ListTile(
      leading: const Icon(Icons.translate),
      title: Text(title ?? 'Language'),
      trailing: DropdownButton<BhashaLocale>(
        value: controller.currentLocale,
        underline: const SizedBox.shrink(),
        items: controller.supportedLocales.map((locale) {
          return DropdownMenuItem<BhashaLocale>(
            value: locale,
            child: Text(locale.nativeName ?? locale.displayName),
          );
        }).toList(),
        onChanged: (selected) {
          if (selected != null) {
            controller.setLocale(selected);
            onChanged?.call(selected);
          }
        },
      ),
    );
  }
}
