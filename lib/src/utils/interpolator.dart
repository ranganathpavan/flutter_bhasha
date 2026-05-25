/// Replaces `{paramName}` placeholders inside a translated string.
///
/// Example:
///   interpolate("Welcome {name}!", {"name": "Ranganath Pavan"}) → "Welcome Ranganath Pavan!"
class Interpolator {
  const Interpolator._();

  static final _pattern = RegExp(r'\{(\w+)\}');

  static String interpolate(
    String template,
    Map<String, dynamic>? params,
  ) {
    if (params == null || params.isEmpty) return template;
    return template.replaceAllMapped(_pattern, (m) {
      final key = m.group(1)!;
      return params.containsKey(key) ? params[key].toString() : m.group(0)!;
    });
  }
}
