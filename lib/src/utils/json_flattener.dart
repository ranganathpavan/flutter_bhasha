/// Flattens a nested JSON map into dot-notation keys.
///
/// Example:
///   { "auth": { "login": "Login", "logout": "Logout" } }
///   →  { "auth.login": "Login", "auth.logout": "Logout" }
class JsonFlattener {
  const JsonFlattener._();

  static Map<String, String> flatten(
    Map<String, dynamic> json, {
    String prefix = '',
  }) {
    final result = <String, String>{};
    for (final entry in json.entries) {
      final key = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
      final value = entry.value;
      if (value is Map<String, dynamic>) {
        result.addAll(flatten(value, prefix: key));
      } else if (value is String) {
        result[key] = value;
      } else {
        // Coerce numbers / booleans to string so the engine never crashes.
        result[key] = value.toString();
      }
    }
    return result;
  }
}
