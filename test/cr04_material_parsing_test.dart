// SIMULATED CR-04: sample test
import 'package:flutter_test/flutter_test.dart';
import '../lib/learning_materials/models.dart';

void main() {
  test('invalid type uses default, valid unchanged', () {
    final bad = LearningMaterial.fromMap({
      'title': 123,
      'chapters': 'five',
    }, 'a');
    final good = LearningMaterial.fromMap({
      'title': 'Notes',
      'chapters': 5,
    }, 'b');

    expect(bad.title, '');
    expect(bad.chapters, 0);
    expect(good.title, 'Notes');
    expect(good.chapters, 5);
  });
}
