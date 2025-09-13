import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PinEntryScreen extends StatefulWidget {
  static const routeName = '/pin-entry';

  const PinEntryScreen({super.key});

  @override
  State<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends State<PinEntryScreen> {
  String _enteredPin = "";
  String _secretPin = "1234"; // Default PIN

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _secretPin = prefs.getString('secretPin') ?? "1234"; // Default PIN
    });
  }

  void _onPinDigitPressed(String digit) {
    setState(() {
      if (_enteredPin.length < _secretPin.length) {
        _enteredPin += digit;
      }
    });
  }

  void _onClearPressed() {
    setState(() {
      _enteredPin = "";
    });
  }

  void _onBackspacePressed() {
    setState(() {
      if (_enteredPin.isNotEmpty) {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      }
    });
  }

  void _onConfirmPressed() {
    if (_enteredPin == _secretPin) {
      Navigator.pushReplacementNamed(context, '/hidden_menu');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect PIN')),
      );
      setState(() {
        _enteredPin = "";
      });
    }
  }

  Widget _buildPinButton(String text) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: MaterialButton(
          height: 70.0,
          color: Theme.of(context).buttonTheme.colorScheme?.primary ?? Colors.blueGrey[700],
          textColor: Theme.of(context).buttonTheme.colorScheme?.onPrimary ?? Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          onPressed: () => _onPinDigitPressed(text),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 28.0,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, VoidCallback onPressed) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: MaterialButton(
          height: 70.0,
          color: Theme.of(context).buttonTheme.colorScheme?.primary ?? Colors.blueGrey[700],
          textColor: Theme.of(context).buttonTheme.colorScheme?.onPrimary ?? Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          onPressed: onPressed,
          child: Icon(
            icon,
            size: 28.0,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enter PIN'),
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Text(
                    'Enter your secret PIN',
                    style: TextStyle(fontSize: 22.0, color: Colors.blueGrey),
                  ),
                  const SizedBox(height: 30.0),
                  Text(
                    '*' * _enteredPin.length,
                    style: const TextStyle(
                      fontSize: 48.0,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 10.0,
                      color: Colors.blueGrey,
                    ),
                  ),
                  const SizedBox(height: 50.0),
                ],
              ),
            ),
          ),
          Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  _buildPinButton('1'),
                  _buildPinButton('2'),
                  _buildPinButton('3'),
                ],
              ),
              Row(
                children: <Widget>[
                  _buildPinButton('4'),
                  _buildPinButton('5'),
                  _buildPinButton('6'),
                ],
              ),
              Row(
                children: <Widget>[
                  _buildPinButton('7'),
                  _buildPinButton('8'),
                  _buildPinButton('9'),
                ],
              ),
              Row(
                children: <Widget>[
                  _buildActionButton(Icons.backspace, _onBackspacePressed),
                  _buildPinButton('0'),
                  _buildActionButton(Icons.check, _onConfirmPressed),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: MaterialButton(
                    padding: const EdgeInsets.all(20.0),
                    color: Colors.redAccent,
                    textColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    onPressed: _onClearPressed,
                    child: const Text(
                      'CLEAR',
                      style: TextStyle(
                        fontSize: 24.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}
