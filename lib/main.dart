import 'package:accrue/services/convtasnet_online_service.dart';
import 'package:accrue/services/example_service.dart';
import 'package:accrue/widgets/button.dart';
import 'package:accrue/widgets/toggle_button_group.dart';
import 'package:material_ui/material_ui.dart';

import 'mic_permission.dart';

// plus your own imports for AloneService, ConvtasnetOnline, ToggleButton, ToggleButtonGroup

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: HomePage());
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AloneService _alone = AloneService('libalone_service.so');
  ConvtasnetOnline? _convtasnet;
  bool _loading = true;
  MicStatus? _micStatus;
  String? _error;

  @override
  void initState() {
    super.initState();
    _alone.hello();
    _init();
  }

  Future<void> _init() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      var status = await MicPermission.status();
      if (status != MicStatus.granted) status = await MicPermission.request();
      _micStatus = status;

      if (status == MicStatus.granted && _convtasnet == null) {
        // Native code is only loaded once permission is granted
        final svc = ConvtasnetOnline('libconvtasnet_online_service.so');
        _convtasnet = svc;
      }
    } catch (e) {
      _error = 'Failed to start audio service: $e';
    }

    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _convtasnet?.stop_streams();
    _convtasnet?.dispose();
    _alone?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _loading
            ? const CircularProgressIndicator()
            : _error != null
            ? _message(_error!, 'Retry', _init)
            : _micStatus != MicStatus.granted
            ? _permissionPrompt()
            : _controls(_convtasnet!),
      ),
    );
  }

  Widget _permissionPrompt() {
    final permanent = _micStatus == MicStatus.permanentlyDenied;
    return _message(
      'Microphone access is required.',
      permanent ? 'Open settings' : 'Grant permission',
      permanent ? MicPermission.openSettings : _init,
    );
  }

  Widget _message(String text, String action, VoidCallback onPressed) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Text(text, textAlign: TextAlign.center),
        ElevatedButton(onPressed: onPressed, child: Text(action)),
      ],
    );
  }

  Widget _controls(ConvtasnetOnline svc) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 16,
      children: [
        const Text('ACCRUE!'),
        const Text('Android aCCeleRated soUrce sEparator'),
        Flex(
          direction: Axis.horizontal,
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            ToggleButton(
              color: const Color.fromARGB(255, 255, 92, 92),
              width: 200,
              onChanged: (on) => on ? svc.stop_streams() : svc.start_streams(),
              toggledChild: const Text('Recording 🔴'),
              child: const Text('Record 🔴'),
            ),
          ],
        ),
        ToggleButtonGroup(
          children: const [Text('Voice 1'), Text('Voice 2')],
          onChanged: (idx) => svc.select_voice(idx),
          ),
      ],
    );
  }
}
