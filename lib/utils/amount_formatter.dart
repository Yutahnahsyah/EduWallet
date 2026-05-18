import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class AmountTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    int baseOffset = newValue.selection.baseOffset;

    String cleanText = newValue.text.replaceAll(',', '');

    if (cleanText == '.') {
      return newValue.copyWith(
        text: '0.',
        selection: const TextSelection.collapsed(offset: 2),
      );
    }

    try {
      double value = double.parse(cleanText);
      String formatted;

      if (cleanText.contains('.')) {
        List<String> parts = cleanText.split('.');
        String integerPart = parts[0];
        String decimalPart = parts[1];

        if (decimalPart.length > 2) return oldValue;

        double intVal = double.tryParse(integerPart) ?? 0.0;
        final intFormatter = NumberFormat("#,##0", "en_US");
        formatted = "${intFormatter.format(intVal)}.$decimalPart";
      } else {
        formatted = NumberFormat("#,##0", "en_US").format(value);
      }

      int basicTextLength = newValue.text.length;
      int formattedTextLength = formatted.length;

      int layoutDifference = formattedTextLength - basicTextLength;
      int newSelectionOffset = baseOffset + layoutDifference;

      if (newSelectionOffset < 0) {
        newSelectionOffset = 0;
      } else if (newSelectionOffset > formattedTextLength) {
        newSelectionOffset = formattedTextLength;
      }

      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: newSelectionOffset),
      );
    } catch (e) {
      return oldValue;
    }
  }
}
