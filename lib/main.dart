import 'package:accrue/pages/offline_separation_page.dart';
import 'package:accrue/pages/online_separation_page.dart';
import 'package:accrue/services/example_service.dart';
import 'package:material_ui/material_ui.dart';


// plus your own imports for AloneService, ConvtasnetOnline, ToggleButton, ToggleButtonGroup

void main() => runApp(MainApp());

// class MainApp extends StatelessWidget {
//   AloneService ? _alone;
//   MainApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     _alone = AloneService('libalone_service.so');
//     _alone?.hello();
//     return const MaterialApp(home: OnlineSeparationPage());
//   }
// }


class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: MenuPage());
  }
}

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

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
              onPressed: () => _open(context, const OnlineSeparationPage()),
              child: const Text('Open Online Separator'),
            ),
            ElevatedButton(
              onPressed: () => _open(context, const OfflineSeparationPage()),
              child: const Text('Open Offline Separator'),
            ),
          ],
        ),
      ),
    );
  }
}
