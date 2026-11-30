import 'package:accrue/mic_permission.dart';
import 'package:material_ui/material_ui.dart';

class _ResumeObserver extends WidgetsBindingObserver {
  _ResumeObserver(this.onResume);
  final VoidCallback onResume;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) onResume();
  }
}

/// Add to any State that needs microphone access:
///   class _MyState extends State<My> with MicPermissionMixin<My> { ... }
///
/// Override [onMicGranted] to start whatever needs the mic and
/// [onMicRevoked] to stop it. Use [micStatus] / [micGranted] in build().
mixin MicPermissionMixin<T extends StatefulWidget> on State<T> {
  MicStatus? _micStatus;
  bool _grantedNotified = false;
  late final _ResumeObserver _observer = _ResumeObserver(_refreshMicStatus);

  /// null while the first check is still running.
  MicStatus? get micStatus => _micStatus;
  bool get micGranted => _micStatus == MicStatus.granted;

  /// Required: what to show once the mic is granted.
  Widget buildGranted(BuildContext context);

  /// Optional: shown while the first permission check runs.
  Widget buildChecking(BuildContext context) =>
      const CircularProgressIndicator();

  /// Optional: shown when permission is denied / permanently denied.
  Widget buildDenied(BuildContext context, MicStatus status) =>
      MicPermissionPrompt(status: status, onRequest: requestMic);

  /// Called once each time permission becomes granted.
  void onMicGranted() {}

  /// Called if permission was granted and is later revoked.
  void onMicRevoked() {}

  @override
  Widget build(BuildContext context) {
    final status = _micStatus;
    return Scaffold(
      body: Center(
        child: switch (status) {
          null => buildChecking(context),
          MicStatus.granted => buildGranted(context),
          _ => buildDenied(context, status),
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(_observer);
    _checkAndRequest();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_observer);
    super.dispose();
  }

  /// Asks the user (if needed). Safe to call again, e.g. from a button.
  Future<void> requestMic() async {
    var status = await MicPermission.status();
    if (status != MicStatus.granted) status = await MicPermission.request();
    _apply(status);
  }

  Future<void> _checkAndRequest() => requestMic();

  /// Re-reads the status without showing a dialog (used on app resume).
  Future<void> _refreshMicStatus() async {
    _apply(await MicPermission.status());
  }

  void _apply(MicStatus status) {
    if (!mounted) return;
    setState(() => _micStatus = status);

    if (status == MicStatus.granted && !_grantedNotified) {
      _grantedNotified = true;
      onMicGranted();
    } else if (status != MicStatus.granted && _grantedNotified) {
      _grantedNotified = false;
      onMicRevoked();
    }
  }
}

/// Ready-made prompt for the denied / permanently denied states.
class MicPermissionPrompt extends StatelessWidget {
  const MicPermissionPrompt({
    super.key,
    required this.status,
    required this.onRequest,
  });

  final MicStatus status;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final permanent = status == MicStatus.permanentlyDenied;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        const Text(
          'Microphone access is required.',
          textAlign: TextAlign.center,
        ),
        ElevatedButton(
          onPressed: permanent ? MicPermission.openSettings : onRequest,
          child: Text(permanent ? 'Open settings' : 'Grant permission'),
        ),
      ],
    );
  }
}
