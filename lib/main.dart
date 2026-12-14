import 'package:accrue/pages/io_selection.dart';
import 'package:accrue/pages/offline_separation_page.dart';
import 'package:accrue/pages/online_separation_page.dart';
import 'package:accrue/services/example_service.dart';
import 'package:material_ui/material_ui.dart';

// plus your own imports for AloneService, ConvtasnetOnline, ToggleButton, ToggleButtonGroup
import 'package:flutter/foundation.dart';

void main() => runApp(MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: MenuPage());
  }
}

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final _settings = AudioSettings();

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            const Text('ACCRUE!'),
            const Text('Android aCCeleRated soUrce sEparator'),
            ElevatedButton(
              onPressed: () =>
                  _open(context, OnlineSeparationPage(settings: _settings)),
              child: const Text('Open Online Separator'),
            ),
            ElevatedButton(
              onPressed: () =>
                  _open(context, OfflineSeparationPage(settings: _settings)),
              child: const Text('Open Offline Separator'),
            ),
            ElevatedButton(
              onPressed: () =>
                  _open(context, IOSelectionPage(settings: _settings)),
              child: const Text('Select IO'),
            ),
          ],
        ),
      ),
    );
  }
}
