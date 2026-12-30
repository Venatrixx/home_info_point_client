import 'dart:convert';

import 'package:html/dom.dart';
import 'package:html/parser.dart' as parser;

part 'hip_interpreter_rule.dart';

final class HipInterpreter {
  final int version;
  final String domain;
  final HipInterpreterRule rootRule;

  HipInterpreter({
    required this.version,
    required this.domain,
    required this.rootRule,
  });

  factory HipInterpreter.fromJsonString(String jsonConfig) {
    final decoded = jsonDecode(jsonConfig);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Interpreter config must be a JSON object.');
    }
    return HipInterpreter.fromJsonConfig(decoded);
  }

  factory HipInterpreter.fromJsonConfig(Map<String, dynamic> jsonConfig) {
    final version = jsonConfig['version'];
    final domain = jsonConfig['domain'];
    final root = jsonConfig['root'];
    if (version is! int) {
      throw const FormatException('Config "version" must be an integer.');
    }
    if (domain is! String || domain.isEmpty) {
      throw const FormatException(
        'Config "domain" must be a non-empty string.',
      );
    }
    if (root is! Map<String, dynamic>) {
      throw const FormatException('Config "root" must be an object.');
    }

    return HipInterpreter(
      version: version,
      domain: domain,
      rootRule: HipInterpreterRule.fromJson(root),
    );
  }

  dynamic interpret(String html) {
    final document = parser.parse(html);
    final documentElement = document.documentElement;
    if (documentElement == null) {
      throw const FormatException('HTML document has no root element.');
    }
    final result = rootRule.interpret(documentElement);
    if (result == null) {
      throw FormatException(
        'Root rule "${rootRule.name}" did not match the HTML document.',
      );
    }
    return result;
  }
}
