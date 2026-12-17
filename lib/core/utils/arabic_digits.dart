/// Digit formatting for counters and times.
///
/// The designs use Arabic-Indic digits; until the user settles that question
/// the app shows Western digits, so [of] returns the number unchanged. Switching
/// back is a one-line change here.
abstract final class ArabicDigits {
  static String of(int value) => value.toString();
}
