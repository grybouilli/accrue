import 'package:accrue/mic_permission.dart';
import 'package:accrue/pages/mic_permission_mixin.dart';
import 'package:accrue/services/example_service.dart';
import 'package:accrue/widgets/button.dart';
import 'package:accrue/widgets/toggle_button_group.dart';
import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

class OfflineSeparationPage extends StatefulWidget {
  @Preview(name: 'Offline Separation Page')
  const OfflineSeparationPage({super.key});

  @override
  State<OfflineSeparationPage> createState() => _OfflineSeparationPageState();
}

class _OfflineSeparationPageState extends State<OfflineSeparationPage> with MicPermissionMixin {
  bool _loading = true;
  String? _error;

  bool _recording1 = false;
  bool _recording2 = false;
  bool _playing1 = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void onMicGranted() => _startServices();

  @override
  void onMicRevoked() => _stopServices();

  void _startServices() {
    // if (_convtasnet != null) return; // already running
    try {
      // final svc = ConvtasnetOnline('libconvtasnet_online_service.so');
      setState(() {
        // _convtasnet = svc;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = 'Failed to start audio service: $e');
    }
  }

  void _stopServices() {
    // _convtasnet?.stop_streams();
    // _convtasnet?.dispose();
    // _convtasnet = null;
  }

  @override
  Widget buildGranted(BuildContext context) {
    if (_error != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(_error!, textAlign: TextAlign.center),
          ElevatedButton(onPressed: _startServices, child: const Text('Retry')),
        ],
      );
    }
    // final svc = _convtasnet;
    // if (svc == null) return const CircularProgressIndicator();
    return _controls(/*svc*/);
  }

  Widget _controls(/*ConvtasnetOffline svc*/) {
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
              color: const Color.fromARGB(255, 255, 108, 108),
              width: 125,
              height: 50,
              onChanged: (on) => {
                setState(() => _recording1 = !on),
              }, // on ? svc.stop_streams() : svc.start_streams(),
              toggledChild: const Text('Recording\nvoice 1...◼️'),
              blockToggle: _recording2,
              child: const Text('Record voice 1 🔴'),
            ),
            ToggleButton(
              color: const Color.fromARGB(255, 92, 255, 119),
              width: 75,
              height: 50,
              // onChanged: (on) => on ? svc.stop_streams() : svc.start_streams(),
              toggledChild: const Text('Playing\nVoice 1...⏸️'),
              child: const Text('Play\nVoice 1 ▶️'),
            ),
          ],
        ),
        Flex(
          direction: Axis.horizontal,
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            ToggleButton(
              color: const Color.fromARGB(255, 255, 108, 108),
              width: 125,
              height: 50,
              onChanged: (on) => setState(
                () => _recording2 = !on,
              ), //on ? svc.stop_streams() : svc.start_streams(),
              toggledChild: const Text('Recording\nvoice 2...◼️'),
              blockToggle: _recording1,
              child: const Text('Record voice 2 🔴'),
            ),
            ToggleButton(
              color: const Color.fromARGB(255, 92, 255, 119),
              width: 75,
              height: 50,
              // onChanged: (on) => on ? svc.stop_streams() : svc.start_streams(),
              toggledChild: const Text('Playing\nVoice 2...⏸️'),
              child: const Text('Play\nVoice 2 ▶️'),
            ),
          ],
        ),
        ToggleButton(
          width: 200,
          height: 50,
          // onChanged: (on) => on ? svc.stop_streams() : svc.start_streams(),
          toggledChild: const Text('Playing mix...⏸️'),
          child: const Text('Play mix ▶️'),
        ),
        ToggleButton(
          width: 200,
          height: 50,
          // onChanged: (on) => on ? svc.stop_streams() : svc.start_streams(),
          toggledChild: const Text('... snip snip ...'),
          child: const Text('Separate ✂️'),
        ),
        ToggleButtonGroup(
          children: const [Text('Voice 1'), Text('Voice 2')],
          // onChanged: (idx) => svc.select_voice(idx),
        ),
      ],
    );
  }
}
