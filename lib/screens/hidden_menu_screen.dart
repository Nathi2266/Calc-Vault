import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:developer';

class HiddenMenuScreen extends StatefulWidget {
  static const routeName = '/hidden-menu';

  const HiddenMenuScreen({super.key});

  @override
  State<HiddenMenuScreen> createState() => _HiddenMenuScreenState();
}

class _HiddenMenuScreenState extends State<HiddenMenuScreen> {
  static const platform = MethodChannel('calcvault/apps');

  List<Map<String, dynamic>> apps = [];

  @override
  void initState() {
    super.initState();
    fetchInstalledApps();
  }

  Future<void> fetchInstalledApps() async {
    try {
      final List<dynamic> result = await platform.invokeMethod('getInstalledApps');
      setState(() {
        apps = result.map((e) => Map<String, dynamic>.from(e)).toList();
      });
    } on PlatformException catch (e) {
      log("Failed to get apps: '${e.message}'.", name: 'HiddenMenuScreen');
    }
  }

  Future<void> toggleAppVisibility(String packageName, bool hide) async {
    try {
      await platform.invokeMethod('toggleApp', {'packageName': packageName, 'hide': hide});
      fetchInstalledApps(); // Refresh the list after toggling
    } on PlatformException catch (e) {
      log("Failed to toggle app: '${e.message}'.", name: 'HiddenMenuScreen');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hidden Menu')),
      body: apps.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: apps.length,
              itemBuilder: (context, index) {
                final app = apps[index];
                return ListTile(
                  title: Text(app['name']),
                  trailing: Switch(
                    value: app['hidden'],
                    onChanged: (value) {
                      toggleAppVisibility(app['package'], value);
                    },
                  ),
                );
              },
            ),
    );
  }
}
