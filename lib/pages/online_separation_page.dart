import 'package:accrue/mic_permission.dart';
import 'package:accrue/pages/io_selection.dart';
import 'package:accrue/pages/mic_permission_mixin.dart';
import 'package:accrue/services/convtasnet_online_service.dart';
import 'package:accrue/services/example_service.dart';
import 'package:accrue/widgets/button.dart';
import 'package:accrue/widgets/toggle_button_group.dart';
import 'package:material_ui/material_ui.dart';

class OnlineSeparationPage extends StatefulWidget {
  const OnlineSeparationPage({super.key, required this.settings});

  @override
  State<OnlineSeparationPage> createState() => _OnlineSeparationPageState();

  final AudioSettings settings;
}

class _OnlineSeparationPageState extends State<OnlineSeparationPage> with MicPermissionMixin {
  final AloneService _alone = AloneService('libalone_service.so');
  ConvtasnetOnline? _convtasnet;
  String? _error;

  @override
  void initState() {
    super.initState();
    _alone.hello();
  }

  @override
  void onMicGranted() => _startServices();

  @override
  void onMicRevoked() => _stopServices();

  void _startServices() {
    if (_convtasnet != null) return; // already running
    try {
      final svc = ConvtasnetOnline('libconvtasnet_online_service.so');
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
    _convtasnet?.stop_streams();
    _convtasnet?.dispose();
    _alone.dispose();
    _convtasnet = null;
  }

  @override
  void dispose() {
    _stopServices();
    super.dispose();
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
    final svc = _convtasnet;
    if (svc == null) return const CircularProgressIndicator();
    return _controls(svc);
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
