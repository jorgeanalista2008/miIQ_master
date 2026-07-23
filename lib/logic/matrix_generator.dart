import 'dart:math';

enum ShapeType { square, circle, triangle, diamond, cross, star }

class MatrixCellShape {
  final ShapeType shape;
  final double rotation; // In degrees
  final int count; // 1, 2, 3 inner elements or dots
  final bool isFilled;
  final double scale;

  const MatrixCellShape({
    required this.shape,
    required this.rotation,
    required this.count,
    required this.isFilled,
    this.scale = 1.0,
  });
}

class MatrixQuestion {
  final int id;
  final String title;
  final String category; // 'ROTATION', 'PROGRESSION', 'ANALOGY', 'TOPOLOGY'
  final List<MatrixCellShape?> grid; // 9 elements (index 8 is null = missing)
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
  /// Generates a suite of 20 standardized Raven/WAIS style matrix questions.
  /// If [dynamicSeed] is provided, shapes and correct positions vary to prevent learning effects.
  static List<MatrixQuestion> generateQuestions({int? dynamicSeed}) {
    final random = Random(dynamicSeed ?? 42);
    List<MatrixQuestion> questions = [];

    // Question 1: Simple Shape Progression (Square -> Circle -> Triangle)
    questions.add(_buildRowProgressionQuestion(1, random));

    // Question 2: Rotation Sequence (0 -> 45 -> 90)
    questions.add(_buildRotationQuestion(2, random));

    // Question 3: Element Count Addition (1 -> 2 -> 3)
    questions.add(_buildCountQuestion(3, random));

    // Question 4: Fill Inversion (Filled -> Outline -> Filled)
    questions.add(_buildFillQuestion(4, random));

    // Question 5: Combined Rotation & Count
    questions.add(_buildCombinedRotationCountQuestion(5, random));

    // Question 6: Diamond Matrix Scale
    questions.add(_buildScaleMatrixQuestion(6, random));

    // Question 7: Cross Symmetry
    questions.add(_buildCrossSymmetryQuestion(7, random));

    // Question 8: Star Rotation & Fill
    questions.add(_buildStarMatrixQuestion(8, random));

    // Question 9: Topological Overlap
    questions.add(_buildTopologicalQuestion(9, random));

    // Question 10: Mixed Shape Analogy
    questions.add(_buildShapeAnalogyQuestion(10, random));

    // Questions 11-20: Advanced procedural variants
    for (int i = 11; i <= 20; i++) {
      questions.add(_buildProceduralQuestion(i, random));
    }

    return questions;
  }

  static MatrixQuestion _buildRowProgressionQuestion(int id, Random rng) {
    const shapes = [ShapeType.square, ShapeType.circle, ShapeType.triangle];
    List<MatrixCellShape?> grid = [];

    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null); // missing cell
        } else {
          int shapeIdx = (r + c) % 3;
          grid.add(MatrixCellShape(
            shape: shapes[shapeIdx],
            rotation: 0,
            count: c + 1,
            isFilled: r % 2 == 1,
          ));
        }
      }
    }

    MatrixCellShape correct = MatrixCellShape(
      shape: shapes[(2 + 2) % 3], // triangle
      rotation: 0,
      count: 3,
      isFilled: 2 % 2 == 1, // false
    );

    List<MatrixCellShape> options = _generateDistractors(correct, rng);
    int correctIdx = rng.nextInt(8);
    options[correctIdx] = correct;

    return MatrixQuestion(
      id: id,
      title: 'Progresión Geométrica y Conteo',
      category: 'PROGRESSION',
      grid: grid,
      options: options,
      correctOptionIndex: correctIdx,
    );
  }

  static MatrixQuestion _buildRotationQuestion(int id, Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          double angle = ((r * 3 + c) * 45.0) % 360;
          grid.add(MatrixCellShape(
            shape: ShapeType.diamond,
            rotation: angle,
            count: 1,
            isFilled: true,
          ));
        }
      }
    }

    MatrixCellShape correct = const MatrixCellShape(
      shape: ShapeType.diamond,
      rotation: 0.0, // 8 * 45 = 360 = 0
      count: 1,
      isFilled: true,
    );

    List<MatrixCellShape> options = _generateDistractors(correct, rng);
    int correctIdx = rng.nextInt(8);
    options[correctIdx] = correct;

    return MatrixQuestion(
      id: id,
      title: 'Rotación Angular Sistemática',
      category: 'ROTATION',
      grid: grid,
      options: options,
      correctOptionIndex: correctIdx,
    );
  }

  static MatrixQuestion _buildCountQuestion(int id, Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.circle,
            rotation: 0,
            count: ((r + 1) * (c + 1)) % 4 + 1,
            isFilled: false,
          ));
        }
      }
    }

    MatrixCellShape correct = const MatrixCellShape(
      shape: ShapeType.circle,
      rotation: 0,
      count: 2, // ((2+1)*(2+1)) % 4 + 1 = 9%4 + 1 = 2
      isFilled: false,
    );

    List<MatrixCellShape> options = _generateDistractors(correct, rng);
    int correctIdx = rng.nextInt(8);
    options[correctIdx] = correct;

    return MatrixQuestion(
      id: id,
      title: 'Matriz de Conteo Multiplicativo',
      category: 'PROGRESSION',
      grid: grid,
      options: options,
      correctOptionIndex: correctIdx,
    );
  }

  static MatrixQuestion _buildFillQuestion(int id, Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.triangle,
            rotation: (c * 90).toDouble(),
            count: r + 1,
            isFilled: (r + c) % 2 == 0,
          ));
        }
      }
    }

    MatrixCellShape correct = const MatrixCellShape(
      shape: ShapeType.triangle,
      rotation: 180.0,
      count: 3,
      isFilled: true,
    );

    List<MatrixCellShape> options = _generateDistractors(correct, rng);
    int correctIdx = rng.nextInt(8);
    options[correctIdx] = correct;

    return MatrixQuestion(
      id: id,
      title: 'Inversión de Relleno y Simetría',
      category: 'ANALOGY',
      grid: grid,
      options: options,
      correctOptionIndex: correctIdx,
    );
  }

  static MatrixQuestion _buildCombinedRotationCountQuestion(int id, Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.square,
            rotation: (r * 45.0),
            count: c + 1,
            isFilled: r == c,
          ));
        }
      }
    }

    MatrixCellShape correct = const MatrixCellShape(
      shape: ShapeType.square,
      rotation: 90.0,
      count: 3,
      isFilled: true,
    );

    List<MatrixCellShape> options = _generateDistractors(correct, rng);
    int correctIdx = rng.nextInt(8);
    options[correctIdx] = correct;

    return MatrixQuestion(
      id: id,
      title: 'Matriz Compuesta de Ángulo y Cantidad',
      category: 'ROTATION',
      grid: grid,
      options: options,
      correctOptionIndex: correctIdx,
    );
  }

  static MatrixQuestion _buildScaleMatrixQuestion(int id, Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.diamond,
            rotation: 0,
            count: 1,
            isFilled: c % 2 == 0,
            scale: 0.5 + (r * 0.25),
          ));
        }
      }
    }

    MatrixCellShape correct = const MatrixCellShape(
      shape: ShapeType.diamond,
      rotation: 0,
      count: 1,
      isFilled: true,
      scale: 1.0,
    );

    List<MatrixCellShape> options = _generateDistractors(correct, rng);
    int correctIdx = rng.nextInt(8);
    options[correctIdx] = correct;

    return MatrixQuestion(
      id: id,
      title: 'Escala Proporcional de Rombo',
      category: 'TOPOLOGY',
      grid: grid,
      options: options,
      correctOptionIndex: correctIdx,
    );
  }

  static MatrixQuestion _buildCrossSymmetryQuestion(int id, Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.cross,
            rotation: ((r + c) * 45.0),
            count: (r == 1) ? 2 : 1,
            isFilled: true,
          ));
        }
      }
    }

    MatrixCellShape correct = const MatrixCellShape(
      shape: ShapeType.cross,
      rotation: 180.0,
      count: 1,
      isFilled: true,
    );

    List<MatrixCellShape> options = _generateDistractors(correct, rng);
    int correctIdx = rng.nextInt(8);
    options[correctIdx] = correct;

    return MatrixQuestion(
      id: id,
      title: 'Simetría Cruzada',
      category: 'ROTATION',
      grid: grid,
      options: options,
      correctOptionIndex: correctIdx,
    );
  }

  static MatrixQuestion _buildStarMatrixQuestion(int id, Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.star,
            rotation: (c * 30.0),
            count: r + 1,
            isFilled: r % 2 == 0,
          ));
        }
      }
    }

    MatrixCellShape correct = const MatrixCellShape(
      shape: ShapeType.star,
      rotation: 60.0,
      count: 3,
      isFilled:5 > 0,
    );

    List<MatrixCellShape> options = _generateDistractors(correct, rng);
    int correctIdx = rng.nextInt(8);
    options[correctIdx] = correct;

    return MatrixQuestion(
      id: id,
      title: 'Matriz Estelar Dinámica',
      category: 'PROGRESSION',
      grid: grid,
      options: options,
      correctOptionIndex: correctIdx,
    );
  }

  static MatrixQuestion _buildTopologicalQuestion(int id, Random rng) {
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: ShapeType.circle,
            rotation: 0,
            count: 3 - c,
            isFilled: r == 2,
            scale: 0.6 + (c * 0.2),
          ));
        }
      }
    }

    MatrixCellShape correct = const MatrixCellShape(
      shape: ShapeType.circle,
      rotation: 0,
      count: 1,
      isFilled: true,
      scale: 1.0,
    );

    List<MatrixCellShape> options = _generateDistractors(correct, rng);
    int correctIdx = rng.nextInt(8);
    options[correctIdx] = correct;

    return MatrixQuestion(
      id: id,
      title: 'Solapamiento Topológico',
      category: 'TOPOLOGY',
      grid: grid,
      options: options,
      correctOptionIndex: correctIdx,
    );
  }

  static MatrixQuestion _buildShapeAnalogyQuestion(int id, Random rng) {
    const shapes = [ShapeType.square, ShapeType.triangle, ShapeType.diamond];
    List<MatrixCellShape?> grid = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: shapes[c],
            rotation: (r * 90.0),
            count: r + 1,
            isFilled: c == 1,
          ));
        }
      }
    }

    MatrixCellShape correct = const MatrixCellShape(
      shape: ShapeType.diamond,
      rotation: 180.0,
      count: 3,
      isFilled: false,
    );

    List<MatrixCellShape> options = _generateDistractors(correct, rng);
    int correctIdx = rng.nextInt(8);
    options[correctIdx] = correct;

    return MatrixQuestion(
      id: id,
      title: 'Analogía de Formas Vectoriales',
      category: 'ANALOGY',
      grid: grid,
      options: options,
      correctOptionIndex: correctIdx,
    );
  }

  static MatrixQuestion _buildProceduralQuestion(int id, Random rng) {
    ShapeType targetShape = ShapeType.values[id % ShapeType.values.length];
    List<MatrixCellShape?> grid = [];

    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (r == 2 && c == 2) {
          grid.add(null);
        } else {
          grid.add(MatrixCellShape(
            shape: targetShape,
            rotation: ((r + c * 2) * 45.0) % 360,
            count: ((r * 2 + c) % 3) + 1,
            isFilled: (r + c) % 2 == 0,
            scale: 0.7 + ((r + c) * 0.1),
          ));
        }
      }
    }

    MatrixCellShape correct = MatrixCellShape(
      shape: targetShape,
      rotation: ((2 + 2 * 2) * 45.0) % 360,
      count: ((2 * 2 + 2) % 3) + 1,
      isFilled: (2 + 2) % 2 == 0,
      scale: 0.7 + (4 * 0.1),
    );

    List<MatrixCellShape> options = _generateDistractors(correct, rng);
    int correctIdx = rng.nextInt(8);
    options[correctIdx] = correct;

    return MatrixQuestion(
      id: id,
      title: 'Patrón Avanzado Nivel ${id - 10}',
      category: 'ADVANCED',
      grid: grid,
      options: options,
      correctOptionIndex: correctIdx,
    );
  }

  static List<MatrixCellShape> _generateDistractors(
      MatrixCellShape correct, Random rng) {
    List<MatrixCellShape> list = [];
    for (int i = 0; i < 8; i++) {
      ShapeType s = (i % 2 == 0)
          ? correct.shape
          : ShapeType.values[rng.nextInt(ShapeType.values.length)];
      double rot = (correct.rotation + (i + 1) * 45) % 360;
      int cnt = (correct.count + i) % 3 + 1;
      bool fill = i % 3 != 0 ? !correct.isFilled : correct.isFilled;
      double sc = (correct.scale + (i * 0.1)) % 0.6 + 0.6;

      list.add(MatrixCellShape(
        shape: s,
        rotation: rot,
        count: cnt,
        isFilled: fill,
        scale: sc,
      ));
    }
    return list;
  }
}
