import 'package:accrue/widgets/button.dart';
import 'package:material_ui/material_ui.dart';

class ToggleButtonGroup extends StatefulWidget {
  const ToggleButtonGroup({
    super.key,
    required this.children,
    this.initialIndex=0,
    this.allowDeselect = false,
    this.color = const Color(0xFFFFE306),
    this.width = 100,
    this.height = 100,
    this.spacing = 8,
    this.direction = Axis.horizontal,
    this.onChanged,
  });

  /// One button per child, so N = children.length.
  final List<Widget> children;
  final int? initialIndex;

  /// If false (radio behavior), tapping the selected button does nothing.
  final bool allowDeselect;
  final Color color;
  final double width;
  final double height;
  final double spacing;
  final Axis direction;

  /// Called with the selected index, or null if deselected.
  final ValueChanged<int?>? onChanged;

  @override
  State<ToggleButtonGroup> createState() => _ToggleButtonGroupState();
}

class _ToggleButtonGroupState extends State<ToggleButtonGroup> {
  int? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialIndex;
  }

  void _handleChanged(int index, bool wantsOn) {
    if (!wantsOn && !widget.allowDeselect) return;
    final next = wantsOn ? index : null;
    setState(() => _selected = next);
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    return Flex(
      direction: widget.direction,
      mainAxisSize: MainAxisSize.min,
      spacing: widget.spacing,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          ToggleButton(
            color: widget.color,
            width: widget.width,
            height: widget.height,
            toggled: i == _selected,
            onChanged: (on) => _handleChanged(i, on),
            child: widget.children[i],
          ),
      ],
    );
  }
}
