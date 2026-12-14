import 'dart:isolate';

import 'package:accrue/pages/io_selection.dart';
import 'package:accrue/pages/mic_permission_mixin.dart';
import 'package:accrue/services/convtasnet_offline_service.dart';
import 'package:accrue/services/example_service.dart';
import 'package:accrue/widgets/button.dart';
import 'package:accrue/widgets/press_button.dart';
import 'package:accrue/widgets/toggle_button_group.dart';
import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

class OfflineSeparationPage extends StatefulWidget {
  @Preview(name: 'Offline Separation Page')
  const OfflineSeparationPage({super.key, required this.settings});

  @override
  State<OfflineSeparationPage> createState() => _OfflineSeparationPageState();

    final AudioSettings settings;
}

class _OfflineSeparationPageState extends State<OfflineSeparationPage>
    with MicPermissionMixin {
  bool _loading = true;
  String? _error;

  bool _recording1 = false;
  bool _recording2 = false;
  bool _voice1Playing = false;
  bool _voice2Playing = false;
  bool _playing1 = false;
  bool _separating = false;

  ConvtasnetOffline? _convtasnet;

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
    if (_convtasnet != null) return; // already running
    try {
      final svc = ConvtasnetOffline('libconvtasnet_offline_service.so');
      svc.set_io_devices(widget.settings.inId, widget.settings.outId);
      setState(() {
        _convtasnet = svc;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = 'Failed to start audio service: $e');
    }
  }

  void _stopServices() {
    // _convtasnet?.stop_streams();
    _convtasnet?.dispose();
    _convtasnet = null;
  }

  Future<void> _separateAudios() async {
    setState(() => _separating = true);

    // The FFI call happens on a background isolate
    _convtasnet?.separate();

    setState(() {
      _separating = false;
    });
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
                on
                    ? _convtasnet?.stop_source_recording(1)
                    : _convtasnet?.start_record_source(1),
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
              onChanged: (on) => {
                on
                    ? _convtasnet?.stop_source_playback(1)
                    : _convtasnet?.start_source_playback(1),
              },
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
              onChanged: (on) => {
                on
                    ? _convtasnet?.stop_source_recording(2)
                    : _convtasnet?.start_record_source(2),
                setState(() => _recording2 = !on),
              }, //on ? svc.stop_streams() : svc.start_streams(),
              toggledChild: const Text('Recording\nvoice 2...◼️'),
              blockToggle: _recording1,
              child: const Text('Record voice 2 🔴'),
            ),
            ToggleButton(
              color: const Color.fromARGB(255, 92, 255, 119),
              width: 75,
              height: 50,
              onChanged: (on) => {
                on
                    ? _convtasnet?.stop_source_playback(2)
                    : _convtasnet?.start_source_playback(2),
              },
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
          onChanged: (on) => {
            on
                ? _convtasnet?.stop_source_playback(3)
                : _convtasnet?.start_source_playback(3),
          },
        ),
        ToggleButton(
          width: 200,
          height: 50,
          onChanged: (off) => off ? {} : _separateAudios(),
          toggledChild: const Text('... snip snip ...'),
          toggled: !_separating,
          child: const Text('Separate ✂️'),
        ),
        Flex(
          direction: Axis.horizontal,
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            ToggleButton(
              width: 100,
              height: 50,
              child: Text('Voice 1'),
              onChanged: (on) => {
                on
                    ? _convtasnet?.stop_voice_playback(0)
                    : _convtasnet?.start_voice_playback(0),
                    setState(() => _voice1Playing = !on)
              },
              blockToggle: _voice2Playing,
            ),
            ToggleButton(
              width: 100,
              height: 50,
              child: Text('Voice 2'),
              onChanged: (on) => {
                on
                    ? _convtasnet?.stop_voice_playback(1)
                    : _convtasnet?.start_voice_playback(1),
                    setState(() => _voice2Playing = !on),
              },
              blockToggle: _voice1Playing,
            ),
          ],
        ),
      ],
    );
  }
}
