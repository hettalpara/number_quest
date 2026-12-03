/// Pure Dart arithmetic evaluation engine for SumBuddy.
///
/// Rules:
/// - Normal mathematical precedence (Multiplication and Division before Addition and Subtraction).
/// - Equal-precedence operators evaluated strictly left-to-right.
/// - Whole numbers only, strictly within [1, 999].
/// - Reject zero tiles, negative intermediate or final values.
/// - Reject division by zero and inexact division (no remainders or decimals).
/// - Reject any intermediate or final result below 1 or above 999.
/// - Zero Flutter UI or widget dependencies.
library;

const int kMinValidNumber = 1;
const int kMaxValidNumber = 999;

/// Normalizes operator representations to canonical symbols: '+', '-', '*', '/'.
String? normalizeOperator(String rawOp) {
  final trimmed = rawOp.trim();
  switch (trimmed) {
    case '+':
      return '+';
    case '-':
    case '−':
      return '-';
    case '*':
    case 'x':
    case 'X':
    case '×':
      return '*';
    case '/':
    case '÷':
      return '/';
    default:
      return null;
  }
}

/// Tokenizes an expression string (e.g. "8 - 3 * 2") into a list of numbers and operators.
List<dynamic>? tokenize(String expression) {
  final tokens = <dynamic>[];
  final buffer = StringBuffer();

  for (var i = 0; i < expression.length; i++) {
    final char = expression[i];
    if (char.trim().isEmpty) {
      if (buffer.isNotEmpty) {
        final val = int.tryParse(buffer.toString());
        if (val == null) return null;
        tokens.add(val);
        buffer.clear();
      }
      continue;
    }

    final normOp = normalizeOperator(char);
    if (normOp != null) {
      if (buffer.isNotEmpty) {
        final val = int.tryParse(buffer.toString());
        if (val == null) return null;
        tokens.add(val);
        buffer.clear();
      }
      tokens.add(normOp);
    } else {
      buffer.write(char);
    }
  }

  if (buffer.isNotEmpty) {
    final val = int.tryParse(buffer.toString());
    if (val == null) return null;
    tokens.add(val);
  }

  return tokens.isEmpty ? null : tokens;
}

/// Evaluates a list of tokens according to SumBuddy mathematical precedence rules.
///
/// Accepts:
/// - List of tokens e.g. [8, '-', 3, '*', 2] or ['8', '-', '3', '*', '2']
/// - Returns integer result in [1, 999], or `null` if the expression is invalid.
int? evaluate(dynamic input) {
  List<dynamic>? tokens;

  if (input is String) {
    tokens = tokenize(input);
  } else if (input is List) {
    tokens = List.from(input);
  } else {
    return null;
  }

  if (tokens == null || tokens.isEmpty || tokens.length.isEven) {
    return null;
  }

  // Parse and validate initial token format: alternating [number, op, number, op, ...]
  final working = <dynamic>[];
  for (var i = 0; i < tokens.length; i++) {
    final t = tokens[i];
    if (i.isEven) {
      int? numVal;
      if (t is int) {
        numVal = t;
      } else if (t is String) {
        numVal = int.tryParse(t);
      }
      if (numVal == null || numVal < kMinValidNumber || numVal > kMaxValidNumber) {
        return null; // Must be whole number within 1..999
      }
      working.add(numVal);
    } else {
      if (t is! String) return null;
      final op = normalizeOperator(t);
      if (op == null) return null;
      working.add(op);
    }
  }

  // PASS 1: Multiplication and Division (equal precedence, evaluated left to right)
  var idx = 0;
  while (idx < working.length) {
    final token = working[idx];
    if (token == '*' || token == '/') {
      final left = working[idx - 1] as int;
      final right = working[idx + 1] as int;
      int result;

      if (token == '*') {
        result = left * right;
        if (result < kMinValidNumber || result > kMaxValidNumber) {
          return null; // Reject intermediate result outside [1, 999]
        }
      } else {
        // Division
        if (right == 0) return null; // Reject division by zero
        if (left % right != 0) return null; // Reject inexact division
        result = left ~/ right;
        if (result < kMinValidNumber || result > kMaxValidNumber) {
          return null; // Reject intermediate result outside [1, 999]
        }
      }

      // Replace [left, op, right] with result
      working.removeRange(idx - 1, idx + 2);
      working.insert(idx - 1, result);
      idx -= 1; // Re-check from previous position
    } else {
      idx++;
    }
  }

  // PASS 2: Addition and Subtraction (equal precedence, evaluated left to right)
  idx = 0;
  while (idx < working.length) {
    final token = working[idx];
    if (token == '+' || token == '-') {
      final left = working[idx - 1] as int;
      final right = working[idx + 1] as int;
      int result;

      if (token == '+') {
        result = left + right;
        if (result < kMinValidNumber || result > kMaxValidNumber) {
          return null; // Reject result outside [1, 999]
        }
      } else {
        // Subtraction
        result = left - right;
        if (result < kMinValidNumber) {
          return null; // Reject negative or zero intermediate/final results
        }
        if (result > kMaxValidNumber) {
          return null;
        }
      }

      working.removeRange(idx - 1, idx + 2);
      working.insert(idx - 1, result);
      idx -= 1;
    } else {
      idx++;
    }
  }

  if (working.length == 1 && working[0] is int) {
    final finalResult = working[0] as int;
    if (finalResult >= kMinValidNumber && finalResult <= kMaxValidNumber) {
      return finalResult;
    }
  }

  return null;
}

/// Evaluates a 3-term single strip equation: `a op b == c`.
bool evalStrip(int a, String op, int b, int c) {
  final result = evaluate([a, op, b]);
  return result != null && result == c;
}
