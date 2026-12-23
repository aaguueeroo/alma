import 'dart:math';

class SeededRandom {
  SeededRandom(this._seed) : _random = Random(_seed);

  final int _seed;
  Random _random;
  int _callCount = 0;

  int get seed => _seed;
  int get callCount => _callCount;

  double nextDouble() {
    _callCount++;
    return _random.nextDouble();
  }

  int nextInt(int max) {
    _callCount++;
    return _random.nextInt(max);
  }

  bool nextBool() {
    _callCount++;
    return _random.nextBool();
  }

  bool chance(double probability) {
    return nextDouble() < probability;
  }

  T pickRandom<T>(List<T> items) {
    return items[nextInt(items.length)];
  }

  T pickWeighted<T>(Map<T, double> weightedItems) {
    final double totalWeight = weightedItems.values.fold(0.0, (a, b) => a + b);
    double roll = nextDouble() * totalWeight;
    for (final entry in weightedItems.entries) {
      roll -= entry.value;
      if (roll <= 0) {
        return entry.key;
      }
    }
    return weightedItems.keys.last;
  }

  List<T> shuffled<T>(List<T> items) {
    final List<T> result = List<T>.of(items);
    for (int i = result.length - 1; i > 0; i--) {
      final int j = nextInt(i + 1);
      final T temp = result[i];
      result[i] = result[j];
      result[j] = temp;
    }
    return result;
  }

  /// A generator for one moment of the life, independent of how many numbers
  /// this one has given. Same seed and same [salts], same generator.
  SeededRandom derive(List<int> salts) {
    int derived = _seed;
    for (final int salt in salts) {
      derived = (derived * 1000003 + salt) % 0x7fffffff;
    }
    return SeededRandom(derived);
  }

  void reset() {
    _random = Random(_seed);
    _callCount = 0;
  }

  SeededRandom fork() {
    return SeededRandom(_seed + _callCount);
  }
}
