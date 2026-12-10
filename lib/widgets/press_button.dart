import 'package:material_ui/material_ui.dart';

class PressButton extends StatefulWidget {
  const PressButton({
    super.key,
    this.color = const Color(0xFFFFE306),
    this.width = 100,
    this.height = 100,
    this.enabled = true,
    this.onPressed,
    this.child,
  });

  final Color color;
  final double width;
  final double height;

  /// When false (or when `onPressed` is null), taps are ignored.
  final bool enabled;
  final VoidCallback? onPressed;
  final Widget? child;

  @override
  State<PressButton> createState() => _PressButtonState();
}

class _PressButtonState extends State<PressButton> {
  bool _pressed = false;

  bool get _active => widget.enabled && widget.onPressed != null;
  Color get _offColor => Color.lerp(widget.color, Colors.black, 0.3)!;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _pressed ? widget.color : _offColor,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _active ? widget.onPressed : null,
        onTapDown: _active ? (_) => _setPressed(true) : null,
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: Center(child: widget.child),
        ),
      ),
    );
  }
}