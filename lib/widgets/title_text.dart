import 'package:flutter/material.dart';

/// An app bar title that wraps onto a second line instead of cutting off long names.
class TitleText extends StatelessWidget {
  const TitleText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: text,
      child: Text(text, maxLines: 2, softWrap: true, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18)),
    );
  }
}
