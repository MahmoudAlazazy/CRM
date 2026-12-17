/// Converts Western digits to the Arabic-Indic digits used in the designs.
abstract final class ArabicDigits {
  static const List<String> _western = <String>[
    '0',
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
  ];
  static const List<String> _arabic = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];

  static String of(int value) {
    final StringBuffer buffer = StringBuffer();
    for (final String digit in value.toString().split('')) {
      final int index = _western.indexOf(digit);
      buffer.write(index == -1 ? digit : _arabic[index]);
    }
    return buffer.toString();
  }
}
