import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

/// Selectable, readable AI output on both compact and wide screens.
class AIResponse extends StatelessWidget {
  const AIResponse({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(
      fontSize: 16,
      height: 1.65,
      color: Color(0xFF24352B),
      fontFamily: 'sans-serif',
    );
    return MarkdownBody(
      data: text,
      selectable: true,
      styleSheet: MarkdownStyleSheet(
        p: body,
        h1: body.copyWith(fontSize: 21, fontWeight: FontWeight.w700),
        h2: body.copyWith(fontSize: 19, fontWeight: FontWeight.w700),
        h3: body.copyWith(fontSize: 17, fontWeight: FontWeight.w700),
        strong: body.copyWith(fontWeight: FontWeight.w700),
        listBullet: body,
        blockSpacing: 14,
        listIndent: 22,
      ),
    );
  }
}
