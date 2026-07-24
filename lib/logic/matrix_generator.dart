import 'dart:math';

enum ShapeType {
  square,
  circle,
  triangle,
  diamond,
  cross,
  star,
  pentagon,
  arrow,
  dotGrid,
  concentricCircles
}

class MatrixCellShape {
  final ShapeType shape;
  final double rotation; // In degrees
  final int count; // 1, 2, 3 inner elements or dots
  final bool isFilled;
  final double scale;
  final int quadrant; // 0: none, 1..4: shaded quadrant

  const MatrixCellShape({
    required this.shape,
    required this.rotation,
    required this.count,
    required this.isFilled,
    this.scale = 1.0,
    this.quadrant = 0,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatrixCellShape &&
          runtimeType == other.runtimeType &&
          shape == other.shape &&
          rotation == other.rotation &&
          count == other.count &&
          isFilled == other.isFilled &&
          scale == other.scale &&
          quadrant == other.quadrant;

  @override
  int get hashCode =>
      shape.hashCode ^
      rotation.hashCode ^
      count.hashCode ^
      isFilled.hashCode ^
      scale.hashCode ^
      quadrant.hashCode;
}

class MatrixQuestion {
  final int id;
  final String title;
  final String category;
  final List<MatrixCellShape?> grid; // 9 elements (index 8 is null)
  final List<MatrixCellShape> options; // 8 options
  final int correctOptionIndex;

  const MatrixQuestion({
    required this.id,
    required this.title,
    required this.category,
    required this.grid,
    required this.options,
    required this.correctOptionIndex,
  });
}

class MatrixGenerator {
  /// Generates 20 standardized Raven/WAIS style matrix questions with exact solutions and plausible distractors.
  static List<MatrixQuestion> generateQuestions({int? dynamicSeed}) {
    final random = Random(dynamicSeed ?? 42);
    List<MatrixQuestion> questions = [];

    questions.add(_buildQ1(random));
    questions.add(_buildQ2(random));
    questions.add(_buildQ3(random));
    questions.add(_buildQ4(random));
    questions.add(_buildQ5(random));
    questions.add(_buildQ6(random));
    questions.add(_buildQ7(random));
    questions.add(_buildQ8(random));
    questions.add(_buildQ9(random));
    questions.add(_buildQ10(random));
    questions.add(_buildQ11(random));
    questions.add(_buildQ12(random));
    questions.add(_buildQ13(random));
    questions.add(_buildQ14(random));
    questions.add(_buildQ15(random));
    questions.add(_buildQ16(random));
    questions.add(_buildQ17(random));
    questions.add(_buildQ18(random));
    questions.add(_buildQ19(random));
    questions.add(_buildQ20(random));

    return questions;
  }

  // Q1: Permutación de Formas y Conteo (Square, Circle, Triangle)
  static MatrixQuestion _buildQ1(Random rng) {
    const shapes = [ShapeType.square, ShapeType.circle, ShapeType.triangle];
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: shapes[(r + c) % 3],
            rotation: 0,
            count: c + 1,
            isFilled: r == 1, // Row 0: outline, Row 1: filled, Row 2: outline
          ));
        }
      }
    }
    // r=2, c=2 -> (2+2)%3 = 1 -> Circle, count=3, isFilled=false
    const correct = MatrixCellShape(
      shape: ShapeType.circle,
      rotation: 0,
      count: 3,
      isFilled: false,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 2, isFilled: false),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 1, isFilled: false),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 0, count: 2, isFilled: false),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0, count: 2, isFilled: true),
    ];

    return _assemblePlausibleQuestion(1, 'Permutación de Formas y Puntos', 'PROGRESSION', grid, correct, distractors, rng);
  }

  // Q2: Rotación Angular Sistemática de 45°
  static MatrixQuestion _buildQ2(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.diamond,
            rotation: ((r * 3 + c) * 45.0) % 360,
            count: 1,
            isFilled: true,
          ));
        }
      }
    }
    // r=2, c=2 -> (2*3+2)*45 = 8*45 = 360 = 0°
    const correct = MatrixCellShape(
      shape: ShapeType.diamond,
      rotation: 0.0,
      count: 1,
      isFilled: true,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 45.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 90.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 135.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 0.0, count: 1, isFilled: false),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 45.0, count: 2, isFilled: true),
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 180.0, count: 1, isFilled: true),
    ];

    return _assemblePlausibleQuestion(2, 'Rotación Angular Sistemática (45°)', 'ROTATION', grid, correct, distractors, rng);
  }

  // Q3: Multiplicación de Conteo (1 -> 2 -> 3)
  static MatrixQuestion _buildQ3(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.circle,
            rotation: 0,
            count: c + 1,
            isFilled: r % 2 == 1,
          ));
        }
      }
    }
    // r=2, c=2 -> Circle, count=3, isFilled=false
    const correct = MatrixCellShape(
      shape: ShapeType.circle,
      rotation: 0,
      count: 3,
      isFilled: false,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 2, isFilled: false),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 1, isFilled: false),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 2, isFilled: true),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0, count: 2, isFilled: false),
    ];

    return _assemblePlausibleQuestion(3, 'Matriz de Incremento de Conteo', 'PROGRESSION', grid, correct, distractors, rng);
  }

  // Q4: Inversión de Relleno y Rotación de Triángulo
  static MatrixQuestion _buildQ4(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.triangle,
            rotation: (c * 90.0),
            count: r + 1,
            isFilled: (r + c) % 2 == 0,
          ));
        }
      }
    }
    // r=2, c=2 -> Triangle, rotation=180, count=3, isFilled=true ((2+2)%2==0)
    const correct = MatrixCellShape(
      shape: ShapeType.triangle,
      rotation: 180.0,
      count: 3,
      isFilled: true,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 180.0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 90.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 0.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 180.0, count: 2, isFilled: true),
      const MatrixCellShape(shape: ShapeType.square, rotation: 180.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 270.0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 180.0, count: 3, isFilled: true),
    ];

    return _assemblePlausibleQuestion(4, 'Inversión de Relleno y Giro', 'ANALOGY', grid, correct, distractors, rng);
  }

  // Q5: Escala Proporcional Concéntrica
  static MatrixQuestion _buildQ5(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.square,
            rotation: 0,
            count: 1,
            isFilled: c % 2 == 0,
            scale: 1.0 - (r * 0.25) - (c * 0.1),
          ));
        }
      }
    }
    // r=2, c=2 -> Square, scale=0.3, isFilled=true (2%2==0)
    const correct = MatrixCellShape(
      shape: ShapeType.square,
      rotation: 0,
      count: 1,
      isFilled: true,
      scale: 0.3,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.square, rotation: 0, count: 1, isFilled: false, scale: 0.3),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0, count: 1, isFilled: true, scale: 0.6),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0, count: 1, isFilled: true, scale: 1.0),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 1, isFilled: true, scale: 0.3),
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 0, count: 1, isFilled: true, scale: 0.3),
      const MatrixCellShape(shape: ShapeType.square, rotation: 45.0, count: 1, isFilled: true, scale: 0.3),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0, count: 2, isFilled: true, scale: 0.3),
    ];

    return _assemblePlausibleQuestion(5, 'Escala Proporcional de Tamaño', 'TOPOLOGY', grid, correct, distractors, rng);
  }

  // Q6: Simetría Espejo Horizontal de Cruz
  static MatrixQuestion _buildQ6(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.cross,
            rotation: c == 1 ? 45.0 : 0.0,
            count: r + 1,
            isFilled: true,
          ));
        }
      }
    }
    const correct = MatrixCellShape(
      shape: ShapeType.cross,
      rotation: 0.0,
      count: 3,
      isFilled: true,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.cross, rotation: 45.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.cross, rotation: 0.0, count: 2, isFilled: true),
      const MatrixCellShape(shape: ShapeType.cross, rotation: 0.0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.star, rotation: 0.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.cross, rotation: 45.0, count: 2, isFilled: true),
      const MatrixCellShape(shape: ShapeType.cross, rotation: 90.0, count: 3, isFilled: true),
    ];

    return _assemblePlausibleQuestion(6, 'Simetría Espejo Horizontal', 'ANALOGY', grid, correct, distractors, rng);
  }

  // Q7: Permutación Topológica de Figuras (Cruz, Estrella, Círculo)
  static MatrixQuestion _buildQ7(Random rng) {
    const shapes = [ShapeType.cross, ShapeType.star, ShapeType.circle];
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: shapes[(r + c) % 3],
            rotation: (c * 45.0),
            count: c + 1,
            isFilled: r == c,
          ));
        }
      }
    }
    // r=2, c=2 -> (2+2)%3 = 1 -> Star, rotation=90, count=3, isFilled=true
    const correct = MatrixCellShape(
      shape: ShapeType.star,
      rotation: 90.0,
      count: 3,
      isFilled: true,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.star, rotation: 90.0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.star, rotation: 45.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 90.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.cross, rotation: 90.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.star, rotation: 90.0, count: 2, isFilled: true),
      const MatrixCellShape(shape: ShapeType.star, rotation: 0.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 45.0, count: 3, isFilled: false),
    ];

    return _assemblePlausibleQuestion(7, 'Superposición Topológica', 'TOPOLOGY', grid, correct, distractors, rng);
  }

  // Q8: Rotación Antihoraria Estelar
  static MatrixQuestion _buildQ8(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.star,
            rotation: (-(r * 3 + c) * 30.0) % 360,
            count: 1,
            isFilled: r % 2 == 0,
          ));
        }
      }
    }
    // r=2, c=2 -> (-8*30)%360 = -240%360 = 120°
    const correct = MatrixCellShape(
      shape: ShapeType.star,
      rotation: 120.0,
      count: 1,
      isFilled: true,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.star, rotation: 120.0, count: 1, isFilled: false),
      const MatrixCellShape(shape: ShapeType.star, rotation: 90.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.star, rotation: 150.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.star, rotation: 60.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.cross, rotation: 120.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.star, rotation: 180.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.pentagon, rotation: 120.0, count: 1, isFilled: true),
    ];

    return _assemblePlausibleQuestion(8, 'Rotación Antihoraria Estelar', 'ROTATION', grid, correct, distractors, rng);
  }

  // Q9: Flechas Cardinales (Rotación 90° e Incremento de Flechas)
  static MatrixQuestion _buildQ9(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.arrow,
            rotation: ((r * 90.0) + (c * 90.0)) % 360,
            count: r + 1,
            isFilled: true,
          ));
        }
      }
    }
    // r=2, c=2 -> (180+180)%360 = 0°, count=3
    const correct = MatrixCellShape(
      shape: ShapeType.arrow,
      rotation: 0.0,
      count: 3,
      isFilled: true,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.arrow, rotation: 90.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.arrow, rotation: 180.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.arrow, rotation: 270.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.arrow, rotation: 0.0, count: 2, isFilled: true),
      const MatrixCellShape(shape: ShapeType.arrow, rotation: 0.0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.arrow, rotation: 90.0, count: 2, isFilled: true),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 0.0, count: 3, isFilled: true),
    ];

    return _assemblePlausibleQuestion(9, 'Flechas Cardinales Orientadas', 'ANALOGY', grid, correct, distractors, rng);
  }

  // Q10: Polígonos de N-Lados (Triangle, Square, Pentagon)
  static MatrixQuestion _buildQ10(Random rng) {
    const polys = [ShapeType.triangle, ShapeType.square, ShapeType.pentagon];
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: polys[c],
            rotation: (r * 30.0),
            count: r + 1,
            isFilled: false,
          ));
        }
      }
    }
    // r=2, c=2 -> Pentagon, rotation=60, count=3, isFilled=false
    const correct = MatrixCellShape(
      shape: ShapeType.pentagon,
      rotation: 60.0,
      count: 3,
      isFilled: false,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.pentagon, rotation: 60.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.pentagon, rotation: 30.0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.square, rotation: 60.0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 60.0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.pentagon, rotation: 60.0, count: 2, isFilled: false),
      const MatrixCellShape(shape: ShapeType.pentagon, rotation: 0.0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.square, rotation: 30.0, count: 3, isFilled: true),
    ];

    return _assemblePlausibleQuestion(10, 'Progresión de Lados Poligonales', 'PROGRESSION', grid, correct, distractors, rng);
  }

  // Q11: Morfología y Giro Intercalado
  static MatrixQuestion _buildQ11(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.diamond,
            rotation: (r == c ? 45.0 : 0.0),
            count: c + 1,
            isFilled: r == 1,
          ));
        }
      }
    }
    // r=2, c=2 -> Diamond, rotation=45, count=3, isFilled=false
    const correct = MatrixCellShape(
      shape: ShapeType.diamond,
      rotation: 45.0,
      count: 3,
      isFilled: false,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 0.0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 45.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 45.0, count: 2, isFilled: false),
      const MatrixCellShape(shape: ShapeType.square, rotation: 45.0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 90.0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0.0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 0.0, count: 2, isFilled: true),
    ];

    return _assemblePlausibleQuestion(11, 'Morfología y Giro Intercalado', 'ROTATION', grid, correct, distractors, rng);
  }

  // Q12: Cuadrantes Sombreados Orientados (1, 2, 3, 4)
  static MatrixQuestion _buildQ12(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.circle,
            rotation: 0,
            count: 1,
            isFilled: false,
            quadrant: ((r * 3 + c) % 4) + 1,
          ));
        }
      }
    }
    // r=2, c=2 -> (8 % 4) + 1 = 1 (Top-Right)
    const correct = MatrixCellShape(
      shape: ShapeType.circle,
      rotation: 0,
      count: 1,
      isFilled: false,
      quadrant: 1,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 1, isFilled: false, quadrant: 2),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 1, isFilled: false, quadrant: 3),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 1, isFilled: false, quadrant: 4),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 1, isFilled: true, quadrant: 1),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0, count: 1, isFilled: false, quadrant: 1),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 2, isFilled: false, quadrant: 1),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 45.0, count: 1, isFilled: false, quadrant: 2),
    ];

    return _assemblePlausibleQuestion(12, 'Cuadrantes Sombreados Orientados', 'TOPOLOGY', grid, correct, distractors, rng);
  }

  // Q13: Conteo Decreciente (3 -> 2 -> 1)
  static MatrixQuestion _buildQ13(Random rng) {
    const shapes = [ShapeType.star, ShapeType.diamond, ShapeType.triangle];
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: shapes[r],
            rotation: 0,
            count: 3 - c,
            isFilled: c % 2 == 0,
          ));
        }
      }
    }
    // r=2, c=2 -> Triangle, count=1, isFilled=true (2%2==0)
    const correct = MatrixCellShape(
      shape: ShapeType.triangle,
      rotation: 0,
      count: 1,
      isFilled: true,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 0, count: 1, isFilled: false),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 0, count: 2, isFilled: true),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.star, rotation: 0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 180.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0, count: 1, isFilled: true),
    ];

    return _assemblePlausibleQuestion(13, 'Conteo Decreciente y Morfología', 'PROGRESSION', grid, correct, distractors, rng);
  }

  // Q14: Anillos Concéntricos y Densidad (Concentric Circles 1..5)
  static MatrixQuestion _buildQ14(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.concentricCircles,
            rotation: 0,
            count: r + c + 1,
            isFilled: false,
          ));
        }
      }
    }
    // r=2, c=2 -> concentricCircles, count=5
    const correct = MatrixCellShape(
      shape: ShapeType.concentricCircles,
      rotation: 0,
      count: 5,
      isFilled: false,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.concentricCircles, rotation: 0, count: 4, isFilled: false),
      const MatrixCellShape(shape: ShapeType.concentricCircles, rotation: 0, count: 3, isFilled: false),
      const MatrixCellShape(shape: ShapeType.concentricCircles, rotation: 0, count: 6, isFilled: false),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 5, isFilled: false),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0, count: 5, isFilled: false),
      const MatrixCellShape(shape: ShapeType.concentricCircles, rotation: 0, count: 2, isFilled: false),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 3, isFilled: false),
    ];

    return _assemblePlausibleQuestion(14, 'Anillos Concéntricos y Densidad', 'TOPOLOGY', grid, correct, distractors, rng);
  }

  // Q15: Lógica XOR de Cancelación (Square vs Cross)
  static MatrixQuestion _buildQ15(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: (r + c) % 2 == 0 ? ShapeType.square : ShapeType.cross,
            rotation: (r * 45.0),
            count: 1,
            isFilled: r + c >= 2,
          ));
        }
      }
    }
    // r=2, c=2 -> (2+2)%2==0 -> Square, rotation=90, count=1, isFilled=true (4>=2)
    const correct = MatrixCellShape(
      shape: ShapeType.square,
      rotation: 90.0,
      count: 1,
      isFilled: true,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.cross, rotation: 90.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.square, rotation: 90.0, count: 1, isFilled: false),
      const MatrixCellShape(shape: ShapeType.square, rotation: 45.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.cross, rotation: 45.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.diamond, rotation: 90.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.square, rotation: 90.0, count: 2, isFilled: true),
    ];

    return _assemblePlausibleQuestion(15, 'Lógica XOR de Cancelación', 'XOR_LOGIC', grid, correct, distractors, rng);
  }

  // Q16: Malla de Puntos Orientada (Dot Grid Orbit)
  static MatrixQuestion _buildQ16(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.dotGrid,
            rotation: (c * 90.0),
            count: r + 1,
            isFilled: true,
          ));
        }
      }
    }
    // r=2, c=2 -> dotGrid, rotation=180, count=3, isFilled=true
    const correct = MatrixCellShape(
      shape: ShapeType.dotGrid,
      rotation: 180.0,
      count: 3,
      isFilled: true,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.dotGrid, rotation: 90.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.dotGrid, rotation: 270.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.dotGrid, rotation: 180.0, count: 2, isFilled: true),
      const MatrixCellShape(shape: ShapeType.dotGrid, rotation: 0.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.square, rotation: 180.0, count: 3, isFilled: true),
      const MatrixCellShape(shape: ShapeType.dotGrid, rotation: 180.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.cross, rotation: 180.0, count: 3, isFilled: true),
    ];

    return _assemblePlausibleQuestion(16, 'Malla de Puntos Orientada', 'ANALOGY', grid, correct, distractors, rng);
  }

  // Q17: Giro Inverso Intercalado (Pentagon)
  static MatrixQuestion _buildQ17(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          double rot = r % 2 == 0 ? (c * 60.0) : (-c * 60.0);
          grid.add(MatrixCellShape(
            shape: ShapeType.pentagon,
            rotation: rot,
            count: 1,
            isFilled: r % 2 == 1,
          ));
        }
      }
    }
    // r=2 (even) -> rot = 2*60 = 120°, isFilled=false
    const correct = MatrixCellShape(
      shape: ShapeType.pentagon,
      rotation: 120.0,
      count: 1,
      isFilled: false,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.pentagon, rotation: 120.0, count: 1, isFilled: true),
      const MatrixCellShape(shape: ShapeType.pentagon, rotation: 60.0, count: 1, isFilled: false),
      const MatrixCellShape(shape: ShapeType.pentagon, rotation: 180.0, count: 1, isFilled: false),
      const MatrixCellShape(shape: ShapeType.pentagon, rotation: -120.0, count: 1, isFilled: false),
      const MatrixCellShape(shape: ShapeType.star, rotation: 120.0, count: 1, isFilled: false),
      const MatrixCellShape(shape: ShapeType.pentagon, rotation: 0.0, count: 1, isFilled: false),
      const MatrixCellShape(shape: ShapeType.square, rotation: 120.0, count: 1, isFilled: false),
    ];

    return _assemblePlausibleQuestion(17, 'Giro Inverso Intercalado', 'ROTATION', grid, correct, distractors, rng);
  }

  // Q18: Escala y Matiz Combinado (Triangle)
  static MatrixQuestion _buildQ18(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.triangle,
            rotation: 0,
            count: 1,
            isFilled: r == c,
            scale: 0.5 + (r * 0.2) + (c * 0.1),
          ));
        }
      }
    }
    // r=2, c=2 -> Triangle, scale=1.1, isFilled=true (2==2)
    const correct = MatrixCellShape(
      shape: ShapeType.triangle,
      rotation: 0,
      count: 1,
      isFilled: true,
      scale: 1.1,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 0, count: 1, isFilled: false, scale: 1.1),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 0, count: 1, isFilled: true, scale: 0.7),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 0, count: 1, isFilled: true, scale: 0.5),
      const MatrixCellShape(shape: ShapeType.square, rotation: 0, count: 1, isFilled: true, scale: 1.1),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 180.0, count: 1, isFilled: true, scale: 1.1),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 0, count: 1, isFilled: true, scale: 1.1),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 0, count: 2, isFilled: true, scale: 1.1),
    ];

    return _assemblePlausibleQuestion(18, 'Escala y Matiz Combinado', 'TOPOLOGY', grid, correct, distractors, rng);
  }

  // Q19: Simetría Diagonal Matricial (Star vs Circle)
  static MatrixQuestion _buildQ19(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: r == c ? ShapeType.star : ShapeType.circle,
            rotation: (r + c) * 30.0,
            count: (r == c ? 2 : 1),
            isFilled: r + c == 2,
          ));
        }
      }
    }
    // r=2, c=2 -> Star, rotation=120, count=2, isFilled=false (2+2!=2)
    const correct = MatrixCellShape(
      shape: ShapeType.star,
      rotation: 120.0,
      count: 2,
      isFilled: false,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.star, rotation: 120.0, count: 2, isFilled: true),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 120.0, count: 2, isFilled: false),
      const MatrixCellShape(shape: ShapeType.star, rotation: 90.0, count: 2, isFilled: false),
      const MatrixCellShape(shape: ShapeType.star, rotation: 120.0, count: 1, isFilled: false),
      const MatrixCellShape(shape: ShapeType.cross, rotation: 120.0, count: 2, isFilled: false),
      const MatrixCellShape(shape: ShapeType.star, rotation: 150.0, count: 2, isFilled: false),
      const MatrixCellShape(shape: ShapeType.circle, rotation: 90.0, count: 1, isFilled: true),
    ];

    return _assemblePlausibleQuestion(19, 'Simetría Diagonal Matricial', 'ANALOGY', grid, correct, distractors, rng);
  }

  // Q20: Matriz Integrada de Alta Dificultad (Tri-factor: Arrow)
  static MatrixQuestion _buildQ20(Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.arrow,
            rotation: ((r * 45.0) + (c * 45.0)),
            count: c + 1,
            isFilled: r % 2 == 0,
            scale: 0.7 + (r * 0.15),
          ));
        }
      }
    }
    // r=2, c=2 -> Arrow, rotation=(90+90)=180, count=3, isFilled=true (2%2==0), scale=1.0
    const correct = MatrixCellShape(
      shape: ShapeType.arrow,
      rotation: 180.0,
      count: 3,
      isFilled: true,
      scale: 1.0,
    );

    List<MatrixCellShape> distractors = [
      const MatrixCellShape(shape: ShapeType.arrow, rotation: 180.0, count: 3, isFilled: false, scale: 1.0),
      const MatrixCellShape(shape: ShapeType.arrow, rotation: 135.0, count: 3, isFilled: true, scale: 1.0),
      const MatrixCellShape(shape: ShapeType.arrow, rotation: 225.0, count: 3, isFilled: true, scale: 1.0),
      const MatrixCellShape(shape: ShapeType.arrow, rotation: 180.0, count: 2, isFilled: true, scale: 1.0),
      const MatrixCellShape(shape: ShapeType.arrow, rotation: 180.0, count: 3, isFilled: true, scale: 0.7),
      const MatrixCellShape(shape: ShapeType.triangle, rotation: 180.0, count: 3, isFilled: true, scale: 1.0),
      const MatrixCellShape(shape: ShapeType.arrow, rotation: 90.0, count: 3, isFilled: true, scale: 1.0),
    ];

    return _assemblePlausibleQuestion(20, 'Matriz Integrada de Alta Dificultad', 'ADVANCED', grid, correct, distractors, rng);
  }

  // Ensamblador que ubica la solución correcta y mezcla las 7 opciones con una semilla stochastica limpia
  static MatrixQuestion _assemblePlausibleQuestion(
    int id,
    String title,
    String category,
    List<MatrixCellShape?> grid,
    MatrixCellShape correct,
    List<MatrixCellShape> distractors,
    Random rng,
  ) {
    List<MatrixCellShape> options = List.from(distractors.take(7));

    // Si por casualidad alguna distractora es identica a correct, modificarla
    for (int i = 0; i < options.length; i++) {
      if (options[i] == correct) {
        options[i] = MatrixCellShape(
          shape: correct.shape,
          rotation: (correct.rotation + 45) % 360,
          count: (correct.count % 3) + 1,
          isFilled: !correct.isFilled,
          scale: correct.scale,
          quadrant: correct.quadrant,
        );
      }
    }

    int correctIdx = rng.nextInt(8);
    options.insert(correctIdx, correct);

    return MatrixQuestion(
      id: id,
      title: title,
      category: category,
      grid: grid,
      options: options,
      correctOptionIndex: correctIdx,
    );
  }
}
