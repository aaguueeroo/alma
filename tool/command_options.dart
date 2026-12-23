import 'dart:io';

/// The `--name value` options of a command. Stops it when one is not [known].
class CommandOptions {
  CommandOptions(List<String> arguments, Set<String> known) {
    for (int i = 0; i < arguments.length; i += 2) {
      final String name = arguments[i].replaceFirst('--', '');
      if (!known.contains(name) || i + 1 == arguments.length) {
        stderr.writeln(
          'Options: ${known.map((k) => '--$k <value>').join(' ')}',
        );
        exit(64);
      }
      _values[name] = arguments[i + 1];
    }
  }

  final Map<String, String> _values = {};

  String? operator [](String name) => _values[name];
}
