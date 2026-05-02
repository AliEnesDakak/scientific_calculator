import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const ScientificCalculatorApp());
}

class ScientificCalculatorApp extends StatelessWidget {
  const ScientificCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scientific Calculator',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A), // slate-900
        fontFamily: 'Roboto', // Modern sans-serif default
      ),
      home: const CalculatorScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String userInput = '';
  String result = '0';

  void onButtonPressed(String text) {
    setState(() {
      if (text == 'C') {
        userInput = '';
        result = '0';
      } else if (text == '=') {
        _evaluateExpression();
      } else if (text == 'backspace') {
        if (userInput.isNotEmpty) {
          userInput = userInput.substring(0, userInput.length - 1);
        }
      } else {
        userInput += text;
      }
    });
  }

  void _evaluateExpression() {
    if (userInput.isEmpty) return;

    try {
      String finalUserInput = userInput;
      finalUserInput = finalUserInput.replaceAll('×', '*');
      finalUserInput = finalUserInput.replaceAll('÷', '/');
      finalUserInput = finalUserInput.replaceAll('log(', 'log(10,');

      final funcs = ['sin', 'cos', 'tan'];
      for (String func in funcs) {
        int i = 0;
        while ((i = finalUserInput.indexOf('$func(', i)) != -1) {
          int openParens = 1;
          int j = i + func.length + 1;
          while (j < finalUserInput.length && openParens > 0) {
            if (finalUserInput[j] == '(') openParens++;
            if (finalUserInput[j] == ')') openParens--;
            j++;
          }
          if (openParens == 0) {
            String inside = finalUserInput.substring(
              i + func.length + 1,
              j - 1,
            );
            String replacement = '$func((3.1415926535897932/180)*($inside))';
            finalUserInput =
                finalUserInput.substring(0, i) +
                replacement +
                finalUserInput.substring(j);
            i += replacement.length;
          } else {
            break;
          }
        }
      }

      Parser p = Parser();
      Expression exp = p.parse(finalUserInput);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      if (eval.abs() < 1e-10) eval = 0.0;
      if (eval.abs() > 1e15 && finalUserInput.contains('tan(')) {
        throw Exception('Undefined');
      }

      double roundedEval = double.parse(eval.toStringAsPrecision(12));
      if (roundedEval == roundedEval.toInt()) {
        result = roundedEval.toInt().toString();
      } else {
        result = roundedEval.toString();
      }
    } catch (e) {
      result = 'Error';
    }
  }

  Widget _buildButton(
    String text,
    Color bgColor,
    Color fgColor, {
    IconData? icon,
    int flex = 1,
    String? command,
  }) {
    final cmd = command ?? text;
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: bgColor,
            foregroundColor: fgColor,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24), // Highly rounded corners
            ),
            padding: const EdgeInsets.symmetric(vertical: 22),
          ),
          onPressed: () => onButtonPressed(cmd),
          child: icon != null
              ? Icon(icon, color: fgColor, size: 28)
              : Text(
                  text,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Custom Color Palette inspired by modern UI (Tailwind colors)
    const Color bgScientific = Color(0xFF334155); // slate-700
    const Color fgScientific = Color(0xFFCBD5E1); // slate-300

    const Color bgNumber = Color(0xFF1E293B); // slate-800
    const Color fgNumber = Color(0xFFF8FAFC); // slate-50

    const Color bgOperator = Color(0xFF3B82F6); // blue-500
    const Color fgOperator = Colors.white;

    const Color bgClear = Color(0xFFEF4444); // red-500
    const Color fgClear = Colors.white;

    const Color bgBackspace = Color(0xFF334155); // slate-700
    const Color fgBackspace = Color(0xFFFCA5A5); // red-300

    const Color bgEquals = Color(0xFF10B981); // emerald-500
    const Color fgEquals = Colors.white;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Panel (Header and Display)
            Expanded(
              flex: 3, // Increased flex slightly for a more spacious display
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Scientific Calculator',
                      style: TextStyle(
                        color: Color(0xFF64748B), // slate-500
                        fontSize: 18,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Container(
                      alignment: Alignment.bottomRight,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            userInput,
                            style: const TextStyle(
                              color: Color(0xFF94A3B8), // slate-400
                              fontSize: 32,
                              fontWeight: FontWeight.w400,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            result,
                            style: const TextStyle(
                              color: Color(0xFFF8FAFC), // slate-50
                              fontSize: 72,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -1.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Button Grid
            Expanded(
              flex: 7,
              child: Container(
                padding: const EdgeInsets.all(12.0),
                decoration: const BoxDecoration(
                  color: Color(
                    0xFF020617,
                  ), // slate-950 background for keypad area
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),
                child: Column(
                  children: [
                    // Row 1
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildButton('sin(', bgScientific, fgScientific),
                          _buildButton('cos(', bgScientific, fgScientific),
                          _buildButton('tan(', bgScientific, fgScientific),
                          _buildButton('log(', bgScientific, fgScientific),
                        ],
                      ),
                    ),
                    // Row 2
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildButton('sqrt(', bgScientific, fgScientific),
                          _buildButton('^', bgScientific, fgScientific),
                          _buildButton('(', bgScientific, fgScientific),
                          _buildButton(')', bgScientific, fgScientific),
                        ],
                      ),
                    ),
                    // Row 3
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildButton('7', bgNumber, fgNumber),
                          _buildButton('8', bgNumber, fgNumber),
                          _buildButton('9', bgNumber, fgNumber),
                          _buildButton('÷', bgOperator, fgOperator),
                        ],
                      ),
                    ),
                    // Row 4
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildButton('4', bgNumber, fgNumber),
                          _buildButton('5', bgNumber, fgNumber),
                          _buildButton('6', bgNumber, fgNumber),
                          _buildButton('×', bgOperator, fgOperator),
                        ],
                      ),
                    ),
                    // Row 5
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildButton('1', bgNumber, fgNumber),
                          _buildButton('2', bgNumber, fgNumber),
                          _buildButton('3', bgNumber, fgNumber),
                          _buildButton('-', bgOperator, fgOperator),
                        ],
                      ),
                    ),
                    // Row 6
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildButton('0', bgNumber, fgNumber),
                          _buildButton('.', bgNumber, fgNumber),
                          _buildButton(
                            '',
                            bgBackspace,
                            fgBackspace,
                            icon: Icons.backspace_outlined,
                            command: 'backspace',
                          ),
                          _buildButton('+', bgOperator, fgOperator),
                        ],
                      ),
                    ),
                    // Row 7 (Bottom row - C and =)
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildButton('C', bgClear, fgClear, flex: 2),
                          _buildButton('=', bgEquals, fgEquals, flex: 2),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
