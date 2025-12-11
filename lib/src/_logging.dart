// ignore_for_file: avoid_print // Internal logging utility - print acceptable for debugging when enabled.

/// Internal logging utility that respects the logging configuration.
///
/// This function is used internally to conditionally log messages based on
/// the channel's logging configuration. It uses print which is acceptable
/// for internal debugging utilities.
void logIfEnabled({
  required final bool enabled,
  required final String message,
}) {
  if (enabled) {
    print(message);
  }
}
