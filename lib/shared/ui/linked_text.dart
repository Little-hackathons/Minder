import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Web addresses in plain text: http(s):// links and www. addresses.
final linkPattern = RegExp(
  r'''(?:https?://|www\.)[^\s<>"']+[^\s<>"'.,;:!?)\]]''',
  caseSensitive: false,
);

/// Opens [link] in the browser (www. addresses get https://).
Future<bool> openLink(String link) {
  final url = link.toLowerCase().startsWith('www.') ? 'https://$link' : link;
  final uri = Uri.tryParse(url);
  if (uri == null) return Future.value(false);
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Text whose links are underlined and open in the browser on tap (the card
/// description in Figma 177:329).
class LinkedText extends StatefulWidget {
  const LinkedText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  State<LinkedText> createState() => _LinkedTextState();
}

class _LinkedTextState extends State<LinkedText> {
  final _recognizers = <TapGestureRecognizer>[];

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final text = widget.text;
    final spans = <InlineSpan>[];
    var start = 0;
    for (final match in linkPattern.allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start)));
      }
      final link = match.group(0)!;
      final recognizer = TapGestureRecognizer()..onTap = () => openLink(link);
      _recognizers.add(recognizer);
      spans.add(
        TextSpan(
          text: link,
          recognizer: recognizer,
          style: TextStyle(
            decoration: TextDecoration.underline,
            decorationColor: widget.style.color,
          ),
        ),
      );
      start = match.end;
    }
    if (start < text.length) spans.add(TextSpan(text: text.substring(start)));
    return Text.rich(TextSpan(style: widget.style, children: spans));
  }
}
