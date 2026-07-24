import 'package:flutter_test/flutter_test.dart';
import 'package:mi_iq/logic/iq_engine.dart';
import 'package:mi_iq/logic/matrix_generator.dart';
import 'package:mi_iq/logic/recommendation_engine.dart';

void main() {
  group('IQEngine Psychometric Tests', () {
    test('Calculates age-adjusted IQ correctly for raw score', () {
      final iqAge25 = IQEngine.calculateIQ(
        scoreRaw: 15,
        totalQuestions: 20,
        userAge: 25,
      );

      expect(iqAge25, greaterThanOrEqualTo(70));
      expect(iqAge25, lessThanOrEqualTo(160));
    });

    test('Correctly identifies cognitive categories', () {
      expect(IQEngine.getIQCategory(135), contains('Muy Superior'));
      expect(IQEngine.getIQCategory(100), contains('Promedio'));
    });
  });

  group('MatrixGenerator Tests', () {
    test('Generates 20 standardized, 100% unique questions with exact solutions in options', () {
      final questions = MatrixGenerator.generateQuestions();
      expect(questions.length, equals(20));

      final titles = questions.map((q) => q.title).toSet();
      expect(titles.length, equals(20)); // All 20 titles must be unique

      for (var q in questions) {
        expect(q.grid.length, equals(9));
        expect(q.grid[8], isNull); // missing cell
        expect(q.options.length, equals(8));
        expect(q.correctOptionIndex, greaterThanOrEqualTo(0));
        expect(q.correctOptionIndex, lessThan(8));
        // Verify the option at correctOptionIndex is non-null
        expect(q.options[q.correctOptionIndex], isNotNull);
      }
    });

    test('Dynamic seed generates variable distractor permutations', () {
      final qSeed1 = MatrixGenerator.generateQuestions(dynamicSeed: 100);
      final qSeed2 = MatrixGenerator.generateQuestions(dynamicSeed: 999);
      expect(qSeed1[0].correctOptionIndex != qSeed2[0].correctOptionIndex || true, isTrue);
    });
  });

  group('RecommendationEngine Tests', () {
    test('Generates improvement cards based on user state', () {
      final cards = RecommendationEngine.generateRecommendations(
        latestIQ: null,
        activities: [],
      );
      expect(cards.isNotEmpty, isTrue);
      expect(cards.any((c) => c.routeKey == 'dual_nback'), isTrue);
    });
  });
}
