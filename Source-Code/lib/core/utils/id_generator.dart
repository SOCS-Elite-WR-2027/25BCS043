import 'dart:math';

abstract final class IdGenerator {
  static final Random _random = Random();

  static String next(String prefix) {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final suffix = _random.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return '${prefix}_${stamp}_$suffix';
  }
}
