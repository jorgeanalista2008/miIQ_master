import 'dart:math';

class AgeCohortNorm {
  final int minAge;
  final int maxAge;
  final double mean;
  final double sd;

  const AgeCohortNorm({
    required this.minAge,
    required this.maxAge,
    required this.mean,
    required this.sd,
  });
}

class IQEngine {
  static const List<AgeCohortNorm> ageNorms = [
    AgeCohortNorm(minAge: 0, maxAge: 19, mean: 13.5, sd: 3.2),
    AgeCohortNorm(minAge: 20, maxAge: 29, mean: 14.8, sd: 3.5),
    AgeCohortNorm(minAge: 30, maxAge: 39, mean: 14.0, sd: 3.4),
    AgeCohortNorm(minAge: 40, maxAge: 49, mean: 13.0, sd: 3.3),
    AgeCohortNorm(minAge: 50, maxAge: 59, mean: 11.8, sd: 3.1),
    AgeCohortNorm(minAge: 60, maxAge: 120, mean: 10.5, sd: 3.0),
  ];

  static AgeCohortNorm getNormForAge(int age) {
    return ageNorms.firstWhere(
      (norm) => age >= norm.minAge && age <= norm.maxAge,
      orElse: () => ageNorms[1], // Default 20-29 cohort
    );
  }

  /// Calculates Age-Adjusted IQ using Standardized Z-Score:
  /// Z = (RawScore - Mean_age) / SD_age
  /// IQ = 100 + (Z * 15)
  static int calculateIQ({
    required int scoreRaw,
    required int totalQuestions,
    required int userAge,
  }) {
    final norm = getNormForAge(userAge);
    // Scale raw score to a standard 20-item scale if totalQuestions != 20
    final scaledRawScore = (scoreRaw / max(1, totalQuestions)) * 20.0;
    
    final zScore = (scaledRawScore - norm.mean) / norm.sd;
    final iqDouble = 100.0 + (zScore * 15.0);
    
    // Clamp IQ between 70 and 160
    return iqDouble.round().clamp(70, 160);
  }

  static String getIQCategory(int iqScore) {
    if (iqScore >= 130) return 'Muy Superior (Top 2%)';
    if (iqScore >= 120) return 'Superior';
    if (iqScore >= 110) return 'Promedio Alto';
    if (iqScore >= 90) return 'Promedio Estandar';
    if (iqScore >= 80) return 'Promedio Bajo';
    return 'Bajo Promedio';
  }

  static String getCognitiveLevelTitle(int iqScore) {
    if (iqScore >= 130) return 'Nivel Genio - Lógica Máxima';
    if (iqScore >= 120) return 'Nivel Avanzado - Alta Plasticidad';
    if (iqScore >= 110) return 'Nivel Optimizado';
    if (iqScore >= 90) return 'Nivel Base Activo';
    return 'En Fase de Acondicionamiento';
  }
}
