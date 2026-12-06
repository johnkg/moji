import 'package:flutter/material.dart';

/// Colours for the streak flame and the freeze snowflake. Both clear 3:1 on the light and dark surfaces.
Color streakColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? Colors.deepOrange.shade300 : Colors.deepOrange.shade700;
Color freezeColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? Colors.lightBlue.shade200 : Colors.lightBlue.shade800;

/// A small vector icon followed by text, sharing one baseline. Used instead of emoji, which depend on
/// an installed font and cannot follow the theme. The icon is decoration; the text carries the meaning.
class IconLabel extends StatelessWidget {
  const IconLabel({super.key, required this.icon, required this.color, required this.text, this.style});

  /// The flame for a streak.
  IconLabel.streak(BuildContext context, String text, {Key? key, TextStyle? style})
      : this(key: key, icon: Icons.local_fire_department, color: streakColor(context), text: text, style: style);

  /// The snowflake for a streak freeze.
  IconLabel.freeze(BuildContext context, String text, {Key? key, TextStyle? style})
      : this(key: key, icon: Icons.ac_unit, color: freezeColor(context), text: text, style: style);

  final IconData icon;
  final Color color;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    final size = (base.fontSize ?? 14) * 1.25;
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ExcludeSemantics(child: Icon(icon, size: size, color: color)),
            ),
          ),
          TextSpan(text: text),
        ],
      ),
      style: style,
    );
  }
}
