<!--
This README describes the package. If you publish this package to pub.dev,
this README's contents appear on the landing page for your package.

For information about how to write a good package README, see the guide for
[writing package pages](https://dart.dev/tools/pub/writing-package-pages).

For general information about developing packages, see the Dart guide for
[creating packages](https://dart.dev/tools/pub/create-packages)
and the Flutter guide for
[developing packages and plugins](https://flutter.dev/to/develop-packages).
-->

A Dart package for interpreting student data from Home.InfoPoint.

## Features

- Interpret the page with configurable, nested CSS-selector rules.

## Getting started

The interpreter accepts the HTML page and a JSON configuration. The default
configuration is in `lib/assets/hip_config_default.json`.

## Usage

```dart
final interpreter = HipInterpreter.fromJson(configJson);
final Map<String, dynamic> data =
    interpreter.interpret(html) as Map<String, dynamic>;

final subjects = data['subjects'] as List<dynamic>;
final homework = data['homework'] as List<dynamic>;
```

Each configuration has a `root` rule. Rules can select elements with
`selectors.css`, add named child rules under `rules`, and declare the returned
shape with `returnStruct.type` (`String`, `int`, `double`, `bool`, `Object`, or
`List`). Rules use descendant selection by default; `"scope": "nextSibling"`
selects relative to the matched element's next element sibling. An optional
`textContains` filters the selected elements by their text content. Object
results are maps keyed by child rule names, and list results preserve document
order.

Returned values preserve displayed values as strings unless a rule explicitly
requests a numeric or boolean type.
