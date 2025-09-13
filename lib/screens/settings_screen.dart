import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef ThemeChangedCallback = void Function(ThemeMode themeMode);

class SettingsScreen extends StatefulWidget {
  static const routeName = '/settings';

  final ThemeChangedCallback? onThemeChanged;

  const SettingsScreen({super.key, this.onThemeChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _currentPinController = TextEditingController();
  final TextEditingController _newPinController = TextEditingController();
  final TextEditingController _confirmNewPinController = TextEditingController();

  String _secretPin = "1234";
  bool _isDarkMode = false; // Add this line

  @override
  void initState() {
    super.initState();
    _loadPin();
    _loadThemeMode(); // Add this line
  }

  @override
  void dispose() {
    _currentPinController.dispose();
    _newPinController.dispose();
    _confirmNewPinController.dispose();
    super.dispose();
  }

  Future<void> _loadPin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _secretPin = prefs.getString('secretPin') ?? "1234"; // Default PIN
    });
  }

  Future<void> _changePin() async {
    if (_currentPinController.text != _secretPin) {
      _showSnackBar('Current PIN is incorrect.');
      return;
    }

    if (_newPinController.text.isEmpty || _confirmNewPinController.text.isEmpty) {
      _showSnackBar('New PIN and confirmation cannot be empty.');
      return;
    }

    if (_newPinController.text != _confirmNewPinController.text) {
      _showSnackBar('New PIN and confirmation do not match.');
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('secretPin', _newPinController.text);
    setState(() {
      _secretPin = _newPinController.text;
    });
    _showSnackBar('PIN changed successfully!');
    _currentPinController.clear();
    _newPinController.clear();
    _confirmNewPinController.clear();
  }

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    });
  }

  Future<void> _saveThemeMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
    setState(() {
      _isDarkMode = value;
    });
    widget.onThemeChanged?.call(value ? ThemeMode.dark : ThemeMode.light);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: <Widget>[
            Card(
              elevation: 4.0,
              margin: const EdgeInsets.only(bottom: 20.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Change PIN',
                      style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20.0),
                    TextField(
                      controller: _currentPinController,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Current PIN',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10.0),
                    TextField(
                      controller: _newPinController,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'New PIN',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10.0),
                    TextField(
                      controller: _confirmNewPinController,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Confirm New PIN',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _changePin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey,
                          padding: const EdgeInsets.symmetric(vertical: 15.0),
                        ),
                        child: const Text('Change PIN', style: TextStyle(fontSize: 18.0, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Card(
              elevation: 4.0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'App Preferences',
                      style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10.0),
                    ListTile(
                      title: const Text('Dark Mode'),
                      trailing: Switch(
                        value: _isDarkMode,
                        onChanged: (value) {
                          _saveThemeMode(value);
                        },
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
