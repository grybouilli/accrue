import 'package:material_ui/material_ui.dart';

class ToggleButton extends StatefulWidget {
  const ToggleButton({
    super.key,
    this.color = const Color(0xFFFFE306),
    this.width = 100,
    this.height = 100,
    this.toggled,
    this.initiallyToggled = true,
    this.child,
    this.onChanged,
    this.toggledChild, // new
    this.blockToggle = false,
  });

  final Color color;
  final double width;
  final double height;

  /// If non-null, the parent controls the state and `initiallyToggled` is ignored.
  final bool? toggled;
  final bool blockToggle;
  final bool initiallyToggled;
  final Widget? child;
  final Widget? toggledChild;
  /// Called with the value the button *wants* to become.
  final ValueChanged<bool>? onChanged;

  @override
  State<ToggleButton> createState() => _ToggleButtonState();
}

class _ToggleButtonState extends State<ToggleButton> {
  late bool _internalToggled;

  @override
  void initState() {
    super.initState();
    _internalToggled = widget.initiallyToggled;
  }

  bool get _isOn => widget.toggled ?? _internalToggled;
  Color get _offColor => Color.lerp(widget.color, Colors.black, 0.3)!;

  void _handleTap() {
    if(!widget.blockToggle){
      final next = !_isOn;
      if (widget.toggled == null) {
        setState(() => _internalToggled = next);
      }
      widget.onChanged?.call(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _isOn ? widget.color : _offColor,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _handleTap,
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: Center(
            child: !_isOn ? (widget.toggledChild ?? widget.child) : widget.child,
          ),
        ),
      ),
    );
  }
}
