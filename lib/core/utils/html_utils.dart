import 'package:html/parser.dart' show parse;
import 'package:html/dom.dart' as dom;

class HtmlUtils {
  static bool isHtmlString(String value) {
    RegExp exp = RegExp(r'<[^>]*>', multiLine: true);
    return value.contains(exp);
  }

  static String parseString(String html) {
    final doc = parse(html);
    if (doc.nodes.isNotEmpty) {
      String str = '';
      for (var node in doc.nodes) {
        if (node.nodeType == dom.Node.ELEMENT_NODE) str += node.text ?? '';
      }
      return str;
    }
    return html;
  }
}
