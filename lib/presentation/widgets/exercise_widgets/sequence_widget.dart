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
      for (int i = 0; i < 4; i++) {
        seq.add(start + i * step);
      }
      target = start + 4 * step;
    } else if (type == 1) {
      int mult = rng.nextBool() ? 2 : 3;
      int cur = start;
      for (int i = 0; i < 4; i++) {
        seq.add(cur);
        cur *= mult;
      }
      target = cur;
    } else {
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

    final theme = Theme.of(context);
    final primaryAccent = theme.colorScheme.primary;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardTheme.color,
        title: Text('¡Sesión de Secuencias Completada!',
            style: TextStyle(color: primaryAccent, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Velocidad de Procesamiento: $score Pts',
                style: const TextStyle(color: AppTheme.accentGreen, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Registrado exitosamente en SQLite.',
                style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Continuar', style: TextStyle(color: primaryAccent, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryAccent = theme.colorScheme.primary;
    final textPrimaryColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    final textSecondaryColor = theme.textTheme.bodyMedium?.color ?? Colors.grey;

    final seqBg = isDark ? AppTheme.darkSurfaceLight : const Color(0xFFE2E8F0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.flash_on, color: AppTheme.accentOrange),
                    const SizedBox(width: 8),
                    Text(
                      'Secuencias Lógicas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textPrimaryColor,
                      ),
                    ),
                  ],
                ),
                if (isRunning)
                  Text('Ronda $round / $maxRounds',
                      style: TextStyle(color: textSecondaryColor, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Encuentra el número faltante que completa el patrón numérico lógico.',
              style: TextStyle(color: textSecondaryColor, fontSize: 13),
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
                  color: seqBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ...sequenceNumbers.map((numberItem) => Text(
                          '$numberItem',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: textPrimaryColor,
                          ),
                        )),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: primaryAccent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: primaryAccent),
                      ),
                      child: Text(
                        '?',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: primaryAccent,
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
                      backgroundColor: seqBg,
                      side: BorderSide(color: primaryAccent, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => answer(opt),
                    child: Text(
                      '$opt',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primaryAccent,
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
