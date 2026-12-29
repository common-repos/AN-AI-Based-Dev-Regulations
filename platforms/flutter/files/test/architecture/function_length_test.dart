import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

// Enforces the limit on lines per function, with no exceptions. The limit and the
// folders live in `.ai/constraints.yaml` (`rules.max_function_lines` and
// `function_length.paths`); this file holds only the logic.

const _constraintsPath = '.ai/constraints.yaml';

/// Collects every function whose body, braces included, is over [max] lines.
class _LongFunctions extends RecursiveAstVisitor<void> {
  _LongFunctions({required this.path, required this.lines, required this.max});

  final String path;
  final LineInfo lines;
  final int max;

  /// `'<path> <Type>.<name>'` to the number of lines.
  final Map<String, int> found = {};

  void _check(AstNode node, String name, FunctionBody body) {
    final first = lines.getLocation(body.offset).lineNumber;
    final last = lines.getLocation(body.end).lineNumber;
    final length = last - first + 1;
    if (length <= max) return;
    final owner = node.parent?.thisOrAncestorOfType<CompilationUnitMember>();
    final prefix = owner == null ? '' : '${_nameOf(owner)}.';
    // Two functions can share a key (a getter and its setter): keep the longer.
    final key = '$path $prefix$name';
    if (length > (found[key] ?? 0)) found[key] = length;
  }

  String _nameOf(CompilationUnitMember owner) {
    if (owner is FunctionDeclaration) return owner.name.lexeme;
    const keywords = {'class', 'mixin', 'enum', 'extension', 'type'};
    var token = owner.firstTokenAfterCommentAndMetadata;
    while (!keywords.contains(token.lexeme)) {
      token = token.next!;
    }
    while (keywords.contains(token.lexeme)) {
      token = token.next!;
    }
    return token.lexeme;
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    _check(node, node.name.lexeme, node.body);
    super.visitMethodDeclaration(node);
  }

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    _check(node, node.name?.lexeme ?? 'new', node.body);
    super.visitConstructorDeclaration(node);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    _check(node, node.name.lexeme, node.functionExpression.body);
    super.visitFunctionDeclaration(node);
  }
}

Map<String, int> _longFunctionsIn(
  String source, {
  required String path,
  required int max,
}) {
  final parsed = parseString(content: source, path: path);
  final visitor = _LongFunctions(path: path, lines: parsed.lineInfo, max: max);
  parsed.unit.accept(visitor);
  return visitor.found;
}

Map<String, int> _longFunctionsInProject(List<String> roots, int max) {
  final generated = RegExp(
    r'\.(g|freezed|gen|config|drift)\.dart$|/localization/l10n/',
  );
  final files = [
    for (final root in roots)
      ...Directory(root)
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => !generated.hasMatch(file.path)),
  ];
  return {
    for (final file in files)
      ..._longFunctionsIn(file.readAsStringSync(), path: file.path, max: max),
  };
}

void main() {
  final root = loadYaml(File(_constraintsPath).readAsStringSync()) as YamlMap;
  final max = (root['rules'] as YamlMap)['max_function_lines'] as int;
  final config = root['function_length'] as YamlMap;

  test('the project has no function over the limit', () {
    final found = _longFunctionsInProject(
      (config['paths'] as YamlList).cast<String>(),
      max,
    );
    final tooLong = [
      for (final MapEntry(key: name, value: length) in found.entries)
        '$name: $length lines, at most $max',
    ];
    expect(tooLong, isEmpty, reason: 'Split it');
  });

  group('the check itself', () {
    Map<String, int> check(String source) =>
        _longFunctionsIn(source, path: 'x.dart', max: 3);

    test('counts the body, braces included, of every kind of function', () {
      const body = '{\n  1;\n  2;\n}';
      expect(check('void top() $body'), {'x.dart top': 4});
      expect(check('class A { void m() $body }'), {'x.dart A.m': 4});
      expect(check('class A { A() $body }'), {'x.dart A.new': 4});
      expect(check('mixin M { int get g $body }'), {'x.dart M.g': 4});
      expect(check('extension E on int { void m() $body }'), {'x.dart E.m': 4});
      expect(check('int f() =>\n  1 +\n  2 +\n  3;'), {'x.dart f': 4});
    });

    test('reports the longer of a getter and its setter', () {
      const get = 'int get v {\n  1;\n  2;\n  return 3;\n}';
      const set = 'set v(int x) {\n  1;\n  2;\n}';
      expect(check('class A { $get $set }'), {'x.dart A.v': 5});
    });

    test('accepts a body of exactly the limit and a long signature', () {
      expect(
        check('void f(\n  int a,\n  int b,\n  int c,\n) {\n  1;\n}'),
        isEmpty,
      );
    });
  });
}
