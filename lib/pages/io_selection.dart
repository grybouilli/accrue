import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AudioDevice {
  const AudioDevice({
    required this.id,
    required this.name,
    required this.type,
    required this.isInput,
  });

  final int id;
  final String name;
  final String type;
  final bool isInput;

  String get label => '$type: $name';
}

class AudioDevices {
  // reuse the channel from MicPermission
  static const _channel = MethodChannel('accrue/mic_permission');

  static Future<List<AudioDevice>> list({required bool input}) async {
    final raw = await _channel.invokeListMethod<Map>('listDevices') ?? [];
    return raw
        .map(
          (m) => AudioDevice(
            id: m['id'] as int,
            name: m['name'] as String,
            type: m['type'] as String,
            isInput: m['isInput'] as bool,
          ),
        )
        .where((d) => d.isInput == input)
        .toList();
  }

  /// Shows a dialog and returns the chosen device.
  /// Returns null if dismissed; use [useDefault] to tell "system default" apart.
  static Future<({bool useDefault, AudioDevice? device})?> pick(
    BuildContext context, {
    required bool input,
  }) async {
    final devices = await list(input: input);
    if (!context.mounted) return null;

    return showDialog<({bool useDefault, AudioDevice? device})>(
      context: context,
      builder: (_) => SimpleDialog(
        title: Text(input ? 'Select input device' : 'Select output device'),
        children: [
          SimpleDialogOption(
            onPressed: () =>
                Navigator.pop(context, (useDefault: true, device: null)),
            child: const Text('System default'),
          ),
          for (final d in devices)
            SimpleDialogOption(
              onPressed: () =>
                  Navigator.pop(context, (useDefault: false, device: d)),
              child: Text(d.label),
            ),
        ],
      ),
    );
  }
}


class AudioSettings extends ChangeNotifier {
  AudioDevice? _input; // null == system default
  AudioDevice? _output;

  AudioDevice? get input => _input;
  AudioDevice? get output => _output;

  int get inId => _input?.id ?? 0; // 0 == oboe::kUnspecified
  int get outId => _output?.id ?? 0;

  void setInput(AudioDevice? d) {
    _input = d;
    notifyListeners();
  }

  void setOutput(AudioDevice? d) {
    _output = d;
    notifyListeners();
  }
}

class IOSelectionPage extends StatelessWidget {
  const IOSelectionPage({super.key, required this.settings});
  final AudioSettings settings;

  Future<void> _choose(BuildContext context, {required bool input}) async {
    final choice = await AudioDevices.pick(context, input: input);
    if (choice == null) return;
    input
        ? settings.setInput(choice.device)
        : settings.setOutput(choice.device);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Audio devices')),
      body: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.mic),
              title: const Text('Input device'),
              subtitle: Text(settings.input?.label ?? 'System default'),
              onTap: () => _choose(context, input: true),
            ),
            ListTile(
              leading: const Icon(Icons.speaker),
              title: const Text('Output device'),
              subtitle: Text(settings.output?.label ?? 'System default'),
              onTap: () => _choose(context, input: false),
            ),
          ],
        ),
      ),
    );
  }
}
