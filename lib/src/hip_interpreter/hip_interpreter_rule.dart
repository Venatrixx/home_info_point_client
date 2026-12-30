part of 'hip_interpreter.dart';

final class HipInterpreterRule {
  final String name;
  final String? selector;
  final String scope;
  final String? textContains;
  final String? returnType;
  final List<HipInterpreterRule> rules;

  HipInterpreterRule.fromJson(Map<String, dynamic> json)
    : name = _requiredString(json, 'name'),
      selector = _optionalSelector(json),
      scope = _readScope(json),
      textContains = _readTextFilter(json),
      returnType = _readReturnType(json),
      rules = _readRules(json);

  dynamic interpret(Element context) {
    final elements = _select(context);

    if (returnType == 'List') {
      return elements.map(_interpretElement).toList();
    }

    if (returnType == 'String') {
      return elements.isEmpty ? null : elements.first.text.trim();
    }

    if (returnType == 'int' || returnType == 'double' || returnType == 'bool') {
      if (elements.isEmpty) return null;
      return _convertText(elements.first.text.trim(), returnType!);
    }

    if (returnType == 'Object') {
      return elements.isEmpty ? null : _interpretElement(elements.first);
    }

    if (elements.length == 1) return _interpretElement(elements.single);
    return elements.map(_interpretElement).toList();
  }

  List<Element> _select(Element context) {
    final Element? base;
    if (scope == 'nextSibling') {
      base = context.nextElementSibling;
      if (base == null) return [];
    } else {
      base = context;
    }

    final selected = selector == null
        ? [base]
        : base.querySelectorAll(selector!).toList();

    if (textContains == null) return selected;
    return selected
        .where((element) => element.text.contains(textContains!))
        .toList();
  }

  dynamic _interpretElement(Element element) {
    if (rules.isEmpty) return element.text.trim();
    return <String, dynamic>{
      for (final rule in rules) rule.name: rule.interpret(element),
    };
  }

  static dynamic _convertText(String value, String type) {
    switch (type) {
      case 'int':
        return int.parse(value);
      case 'double':
        return double.parse(value);
      case 'bool':
        if (value == 'true') return true;
        if (value == 'false') return false;
        throw FormatException('Cannot parse "$value" as bool.');
      default:
        throw FormatException('Unsupported return type "$type".');
    }
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Rule "$key" must be a non-empty string.');
    }
    return value;
  }

  static String? _optionalSelector(Map<String, dynamic> json) {
    final selectors = json['selectors'];
    if (selectors == null) return null;
    if (selectors is! Map<String, dynamic>) {
      throw const FormatException('"selectors" must be an object.');
    }
    final css = selectors['css'];
    if (css is! String || css.isEmpty) {
      throw const FormatException(
        '"selectors.css" must be a non-empty string.',
      );
    }
    return css;
  }

  static String _readScope(Map<String, dynamic> json) {
    final scope = json['scope'] ?? 'descendant';
    if (scope != 'descendant' && scope != 'nextSibling') {
      throw FormatException('Unsupported rule scope "$scope".');
    }
    return scope as String;
  }

  static String? _readTextFilter(Map<String, dynamic> json) {
    final textContains = json['textContains'];
    if (textContains != null && textContains is! String) {
      throw const FormatException('"textContains" must be a string.');
    }
    return textContains as String?;
  }

  static String? _readReturnType(Map<String, dynamic> json) {
    final returnStruct = json['returnStruct'];
    if (returnStruct == null) return null;
    if (returnStruct is! Map<String, dynamic>) {
      throw const FormatException('"returnStruct" must be an object.');
    }
    final type = returnStruct['type'];
    const supportedTypes = {
      'String',
      'int',
      'double',
      'bool',
      'Object',
      'List',
    };
    if (type is! String || !supportedTypes.contains(type)) {
      throw FormatException('Unsupported return type "$type".');
    }
    return type;
  }

  static List<HipInterpreterRule> _readRules(Map<String, dynamic> json) {
    final childRules = json['rules'] ?? const <dynamic>[];
    if (childRules is! List) {
      throw const FormatException('"rules" must be a list.');
    }
    return childRules.map((rule) {
      if (rule is! Map<String, dynamic>) {
        throw const FormatException('Each rule must be an object.');
      }
      return HipInterpreterRule.fromJson(rule);
    }).toList();
  }
}
