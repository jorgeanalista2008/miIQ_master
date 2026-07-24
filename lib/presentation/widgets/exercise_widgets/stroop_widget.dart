import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics_helper.dart';
import '../../../logic/app_provider.dart';

class StroopWidget extends StatefulWidget {
  const StroopWidget({super.key});

  @override
  State<StroopWidget> createState() => _StroopWidgetState();
}

class _StroopWidgetState extends State<StroopWidget> {
  bool isRunning = false;
  int score = 0;
  int timeLeft = 30;
  Timer? timer;

  final List<Map<String, dynamic>> colorItems = [
    {'name': 'ROJO', 'color': AppTheme.accentRed},
    {'name': 'AZUL', 'color': AppTheme.primaryCyan},
    {'name': 'VERDE', 'color': AppTheme.accentGreen},
    {'name': 'NARANJA', 'color': AppTheme.accentOrange},
    {'name': 'MORADO', 'color': AppTheme.secondaryPurple},
  ];

  String displayedWord = '';
  Color displayedColor = Colors.white;
  Color correctColorTarget = Colors.white;

  void startGame() {
    setState(() {
      isRunning = true;
      score = 0;
      timeLeft = 30;
    });

    nextChallenge();

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (timeLeft > 1) {
        setState(() => timeLeft--);
      } else {
        endGame();
      }
    });
  }

  void nextChallenge() {
    final rng = Random();
    final wordItem = colorItems[rng.nextInt(colorItems.length)];
    final fontColorItem = colorItems[rng.nextInt(colorItems.length)];

    setState(() {
      displayedWord = wordItem['name'] as String;
      displayedColor = fontColorItem['color'] as Color;
      correctColorTarget = fontColorItem['color'] as Color;
    });
  }

  void selectColor(Color chosenColor) {
    if (!isRunning) return;

    if (chosenColor == correctColorTarget) {
      HapticsHelper.lightImpact();
      setState(() => score += 50);
    } else {
      HapticsHelper.heavyImpact();
      setState(() => score = max(0, score - 20));
    }

    nextChallenge();
  }

  void endGame() {
    timer?.cancel();
    setState(() => isRunning = false);

    final provider = Provider.of<AppProvider>(context, listen: false);
    provider.logActivity(
      type: 'MENTAL',
      name: 'Stroop Mental Flexibility',
      durationMinutes: 3,
    );

    final theme = Theme.of(context);
    final primaryAccent = theme.colorScheme.primary;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardTheme.color,
        title: const Text('¡Test de Stroop Finalizado!',
            style: TextStyle(color: AppTheme.accentGreen, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Puntaje Obtenido: $score Pts',
                style: TextStyle(color: theme.textTheme.bodyLarge?.color, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Flexibilidad e inhibición de respuesta registradas.',
                style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 13)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Aceptar', style: TextStyle(color: primaryAccent, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final secondaryAccent = theme.colorScheme.secondary;
    final textPrimaryColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    final textSecondaryColor = theme.textTheme.bodyMedium?.color ?? Colors.grey;

    final wordContainerBg = isDark ? AppTheme.darkSurfaceLight : const Color(0xFFE2E8F0);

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
                    Icon(Icons.style, color: secondaryAccent),
                    const SizedBox(width: 8),
                    Text(
                      'Flexibilidad Mental (Stroop)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textPrimaryColor,
                      ),
                    ),
                  ],
                ),
                if (isRunning)
                  Text(
                    '${timeLeft}s',
                    style: const TextStyle(
                      color: AppTheme.accentOrange,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Selecciona el COLOR DE LA TINTA en la que está escrita la palabra (ignora el texto).',
              style: TextStyle(color: textSecondaryColor, fontSize: 13),
            ),
            const SizedBox(height: 20),
            if (!isRunning)
              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: secondaryAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: startGame,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Iniciar Prueba Stroop', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              )
            else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32),
                decoration: BoxDecoration(
                  color: wordContainerBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    displayedWord,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: displayedColor,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: colorItems.map((item) {
                  final Color c = item['color'] as Color;
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c,
                      minimumSize: const Size(90, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => selectColor(c),
                    child: Text(
                      item['name'] as String,
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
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
