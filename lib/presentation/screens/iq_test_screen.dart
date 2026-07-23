import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptics_helper.dart';
import '../../logic/app_provider.dart';
import '../../logic/iq_engine.dart';
import '../../logic/matrix_generator.dart';
import '../widgets/matrix_canvas.dart';
import 'main_navigation.dart';

class IQTestScreen extends StatefulWidget {
  final bool isBaseline;
  final int? dynamicSeed;

  const IQTestScreen({
    super.key,
    required this.isBaseline,
    this.dynamicSeed,
  });

  @override
  State<IQTestScreen> createState() => _IQTestScreenState();
}

class _IQTestScreenState extends State<IQTestScreen> {
  late List<MatrixQuestion> questions;
  int currentIdx = 0;
  Map<int, int> selectedAnswers = {}; // questionId -> chosenOptionIdx

  int secondsElapsed = 0;
  Timer? testTimer;
  bool isFinished = false;

  @override
  void initState() {
    super.initState();
    questions = MatrixGenerator.generateQuestions(dynamicSeed: widget.dynamicSeed);
    startTimer();
  }

  void startTimer() {
    testTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (mounted) {
        setState(() => secondsElapsed++);
      }
    });
  }

  void selectOption(int optionIdx) {
    HapticsHelper.selectionClick();
    setState(() {
      selectedAnswers[questions[currentIdx].id] = optionIdx;
    });
  }

  void finishTest() async {
    testTimer?.cancel();
    HapticsHelper.heavyImpact();

    int rawScore = 0;
    for (var q in questions) {
      if (selectedAnswers[q.id] == q.correctOptionIndex) {
        rawScore++;
      }
    }

    final provider = Provider.of<AppProvider>(context, listen: false);
    final result = await provider.saveIQTestResult(
      scoreRaw: rawScore,
      totalQuestions: questions.length,
      timeTakenSeconds: secondsElapsed,
    );

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppTheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Center(
            child: Column(
              children: [
                const Icon(Icons.workspace_premium, size: 56, color: AppTheme.primaryCyan),
                const SizedBox(height: 8),
                Text(
                  widget.isBaseline ? '¡Test Base Completado!' : '¡Re-evaluación Completada!',
                  style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryCyan.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryCyan),
                ),
                child: Column(
                  children: [
                    const Text('PUNTAJE IQ ESTIMADO',
                        style: TextStyle(color: AppTheme.primaryCyan, fontSize: 12, letterSpacing: 1.2)),
                    const SizedBox(height: 4),
                    Text(
                      '${result.iqScore}',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      IQEngine.getIQCategory(result.iqScore),
                      style: const TextStyle(color: AppTheme.accentGreen, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statItem('Aciertos', '$rawScore / ${questions.length}'),
                  _statItem('Tiempo', '${secondsElapsed ~/ 60}m ${secondsElapsed % 60}s'),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Tus datos y puntajes han sido persistidos de forma segura en SQLite.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryCyan,
                foregroundColor: AppTheme.background,
                minimumSize: const Size(double.infinity, 44),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const MainNavigation()),
                );
              },
              child: const Text('Acceder al Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          ],
        ),
      );
    }
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  @override
  void dispose() {
    testTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentQ = questions[currentIdx];
    final selectedOpt = selectedAnswers[currentQ.id];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isBaseline ? 'Test Base de IQ (WAIS/Raven)' : 'Re-evaluación de IQ'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Row(
                children: [
                  const Icon(Icons.timer, size: 18, color: AppTheme.accentOrange),
                  const SizedBox(width: 4),
                  Text(
                    '${secondsElapsed ~/ 60}:${(secondsElapsed % 60).toString().padLeft(2, '0')}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentOrange),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            children: [
              LinearProgressIndicator(
                value: (currentIdx + 1) / questions.length,
                backgroundColor: AppTheme.surfaceLight,
                valueColor: const AlwaysStoppedAnimation(AppTheme.primaryCyan),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pregunta ${currentIdx + 1} de ${questions.length}',
                    style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      currentQ.category,
                      style: const TextStyle(color: AppTheme.primaryCyan, fontSize: 11),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Matrix Grid 3x3 Display
              AspectRatio(
                aspectRatio: 1.1,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: 9,
                      itemBuilder: (context, index) {
                        return MatrixCellWidget(
                          cellShape: currentQ.grid[index],
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Selecciona la figura que completa la matriz:',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 8),
              // Options 8 Choice Grid
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: currentQ.options.length,
                  itemBuilder: (context, index) {
                    final opt = currentQ.options[index];
                    final isSel = selectedOpt == index;
                    return MatrixCellWidget(
                      cellShape: opt,
                      isSelected: isSel,
                      onTap: () => selectOption(index),
                    );
                  },
                ),
              ),
              // Bottom Navigation bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed: currentIdx > 0
                        ? () => setState(() => currentIdx--)
                        : null,
                    child: const Text('Anterior'),
                  ),
                  if (currentIdx < questions.length - 1)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryCyan,
                        foregroundColor: AppTheme.background,
                      ),
                      onPressed: () => setState(() => currentIdx++),
                      child: const Text('Siguiente'),
                    )
                  else
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentGreen,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: selectedAnswers.length == questions.length
                          ? finishTest
                          : () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Por favor responde todas las preguntas'),
                                ),
                              );
                              finishTest();
                            },
                      child: const Text('Finalizar Test', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
