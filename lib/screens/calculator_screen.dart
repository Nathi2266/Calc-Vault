import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_screen.dart'; // Import the SettingsScreen
import 'hidden_menu_screen.dart'; // Import the HiddenMenuScreen

class CalculatorScreen extends StatefulWidget {
  static const routeName = '/calculator';

  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _output = "0";
  String _input = "";
  double num1 = 0.0;
  double num2 = 0.0;
  String operand = "";

  String _secretPin = "1234"; // Existing secret PIN for hidden menu
  static const String _settingsSecretCode = "661404"; // New secret code for settings screen

  @override
  void initState() {
    super.initState();
    _loadSecretPin();
  }

  Future<void> _loadSecretPin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _secretPin = prefs.getString('secretPin') ?? "1234"; // Default PIN
    });
  }

  void _buttonPressed(String buttonText) {
    setState(() {
      if (buttonText == "CLEAR") {
        _output = "0";
        _input = "";
        num1 = 0.0;
        num2 = 0.0;
        operand = "";
      } else if (buttonText == "+" ||
          buttonText == "-" ||
          buttonText == "/" ||
          buttonText == "X") {
        num1 = double.parse(_output);
        operand = buttonText;
        _input = _input + buttonText;
        _output = "0";
      } else if (buttonText == ".") {
        if (_output.contains(".")) {
          return;
        } else {
          _output = _output + buttonText;
          _input = _input + buttonText;
        }
      } else if (buttonText == "=") {
        num2 = double.parse(_output);

        if (operand == "+") {
          _output = (num1 + num2).toString();
        }
        if (operand == "-") {
          _output = (num1 - num2).toString();
        }
        if (operand == "X") {
          _output = (num1 * num2).toString();
        }
        if (operand == "/") {
          _output = (num1 / num2).toString();
        }

        num1 = 0.0;
        num2 = 0.0;
        operand = "";
        // Check for secret codes when '=' is pressed
        if (_input == _settingsSecretCode) {
          Navigator.pushNamed(context, SettingsScreen.routeName);
          _input = ""; // Clear input after navigation
          _output = "0";
          return; // Exit to prevent further processing as calculator input
        } else if (_input == _secretPin) {
          Navigator.pushNamed(context, HiddenMenuScreen.routeName);
          _input = ""; // Clear input after navigation
          _output = "0";
          return; // Exit to prevent further processing as calculator input
        }
        // If not a secret code, display the result of the calculation.
        _input = _output; // Display the result in the input field as well
      } else { // Handle number buttons and secret codes
        _input = _input + buttonText;

        // If not a secret code/PIN, process as regular calculator input
        if (_output == "0") {
          _output = buttonText;
        } else {
          _output = _output + buttonText;
        }
      }
    });
  }

  Widget _buildButton(String buttonText, {
    Color? textColor = Colors.white,
    Color? buttonColor = Colors.grey,
    double buttonHeight = 1.0
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(8.0),
        child: MaterialButton(
          padding: EdgeInsets.symmetric(vertical: 20.0 * buttonHeight),
          color: buttonColor,
          textColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          onPressed: () => _buttonPressed(buttonText),
          child: Text(
            buttonText,
            style: const TextStyle(
              fontSize: 24.0,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Removed the title to hide the "Calculator" text
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: 24.0,
                horizontal: 12.0,
              ),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    _input, // Display the current input string (including potential PIN)
                    style: const TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    _output, // Display the calculator output
                    style: const TextStyle(
                      fontSize: 48.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  _buildButton("CLEAR", buttonColor: Colors.redAccent),
                  _buildButton("X", buttonColor: Colors.blueAccent),
                  _buildButton("/", buttonColor: Colors.blueAccent),
                ],
              ),
              Row(
                children: <Widget>[
                  _buildButton("7"),
                  _buildButton("8"),
                  _buildButton("9"),
                  _buildButton("-", buttonColor: Colors.blueAccent),
                ],
              ),
              Row(
                children: <Widget>[
                  _buildButton("4"),
                  _buildButton("5"),
                  _buildButton("6"),
                  _buildButton("+", buttonColor: Colors.blueAccent),
                ],
              ),
              Row(
                children: <Widget>[
                  _buildButton("1"),
                  _buildButton("2"),
                  _buildButton("3"),
                  _buildButton("=", buttonColor: Colors.orangeAccent, buttonHeight: 2.0),
                ],
              ),
              Row(
                children: <Widget>[
                  _buildButton("0", buttonHeight: 1.0),
                  _buildButton("."),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }
}
