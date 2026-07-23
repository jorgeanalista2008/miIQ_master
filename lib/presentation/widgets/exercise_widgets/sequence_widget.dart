import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics_helper.dart';
import '../../../logic/app_provider.dart';

class SequenceWidget extends StatefulWidget {
  const SequenceWidget({super.key});

  @override
  State<SequenceWidget> createState() => _SequenceWidgetState();
}

class _SequenceWidgetState extends State<SequenceWidget> {
  bool isRunning = false;
  int score = 0;
  int round = 0;
  final int maxRounds = 10;

  List<int> sequenceNumbers = [];
  int correctAnswer = 0;
  List<int> options = [];

  void startSession() {
    setState(() {
      isRunning = true;
      score = 0;
      round = 0;
    });

    nextRound();
  }

  void nextRound() {
    if (round >= maxRounds) {
      endSession();
      return;
    }

    final rng = Random();
    int type = rng.nextInt(3);
    int start = rng.nextInt(10) + 1;
    int step = rng.nextInt(5) + 2;

    List<int> seq = [];
    int target = 0;

    if (type == 0) {
      // Arithmetic (+ step)
      for (int i = 0; i < 4; i++) {
        seq.add(start + i * step);
      }
      target = start + 4 * step;
    } else if (type == 1) {
      // Geometric (* 2 or * 3)
      int mult = rng.nextBool() ? 2 : 3;
      int cur = start;
      for (int i = 0; i < 4; i++) {
        seq.add(cur);
        cur *= mult;
      }
      target = cur;
    } else {
      // Fibonacci style (+ prev)
      int a = start;
      int b = start + step;
      seq.add(a);
      seq.add(b);
      for (int i = 0; i < 2; i++) {
        int nextVal = a + b;
        seq.add(nextVal);
        a = b;
        b = nextVal;
      }
      target = a + b;
    }

    List<int> opts = [target];
    while (opts.length < 4) {
      int distractor = target + (rng.nextInt(11) - 5) * (step > 0 ? step : 1);
      if (distractor > 0 && !opts.contains(distractor)) {
        opts.add(distractor);
      }
    }
    opts.shuffle(rng);

    setState(() {
      round++;
      sequenceNumbers = seq;
      correctAnswer = target;
      options = opts;
    });
  }

  void answer(int val) {
    if (val == correctAnswer) {
      HapticsHelper.lightImpact();
      score += 100;
    } else {
      HapticsHelper.heavyImpact();
    }
    nextRound();
  }

  void endSession() {
    setState(() => isRunning = false);

    final provider = Provider.of<AppProvider>(context, listen: false);
    provider.logActivity(
      type: 'MENTAL',
      name: 'Secuencias Lógicas & Patrones',
      durationMinutes: 4,
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('¡Sesión de Secuencias Completada!',
            style: TextStyle(color: AppTheme.primaryCyan)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Velocidad de Procesamiento: $score Pts',
                style: const TextStyle(color: AppTheme.accentGreen, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Registrado exitosamente en SQLite.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Continuar', style: TextStyle(color: AppTheme.primaryCyan)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.flash_on, color: AppTheme.accentOrange),
                    SizedBox(width: 8),
                    Text(
                      'Secuencias Lógicas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                if (isRunning)
                  Text('Ronda $round / $maxRounds',
                      style: const TextStyle(color: AppTheme.textSecondary)),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Encuentra el número faltante que completa el patrón numérico lógico.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            if (!isRunning)
              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentOrange,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: startSession,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Iniciar Secuencias', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              )
            else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ...sequenceNumbers.map((num) => Text(
                          '$num',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        )),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryCyan.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.primaryCyan),
                      ),
                      child: const Text(
                        '?',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryCyan,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 2.5,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: options.map((opt) {
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.surfaceLight,
                      side: const BorderSide(color: AppTheme.primaryCyan),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => answer(opt),
                    child: Text(
                      '$opt',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryCyan,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
