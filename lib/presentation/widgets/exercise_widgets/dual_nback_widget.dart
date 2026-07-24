import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics_helper.dart';
import '../../../logic/app_provider.dart';

class DualNBackWidget extends StatefulWidget {
  const DualNBackWidget({super.key});

  @override
  State<DualNBackWidget> createState() => _DualNBackWidgetState();
}

class _DualNBackWidgetState extends State<DualNBackWidget> {
  int nLevel = 2;
  int currentTrial = 0;
  final int totalTrials = 15;
  bool isPlaying = false;
  int activeGridPos = -1;
  String currentAudioLetter = '';

  List<int> positionHistory = [];
  List<String> audioHistory = [];

  int matchPositionHits = 0;
  int matchAudioHits = 0;
  int scorePoints = 0;

  Timer? trialTimer;
  final List<String> letters = ['A', 'B', 'C', 'D', 'E'];

  void startSession() {
    setState(() {
      isPlaying = true;
      currentTrial = 0;
      activeGridPos = -1;
      currentAudioLetter = '';
      positionHistory.clear();
      audioHistory.clear();
      matchPositionHits = 0;
      matchAudioHits = 0;
      scorePoints = 0;
    });

    nextTrial();
  }

  void nextTrial() {
    if (currentTrial >= totalTrials) {
      endSession();
      return;
    }

    final rng = Random();
    int newPos = rng.nextInt(9);
    String newLetter = letters[rng.nextInt(letters.length)];

    if (positionHistory.length >= nLevel && rng.nextDouble() < 0.35) {
      newPos = positionHistory[positionHistory.length - nLevel];
    }
    if (audioHistory.length >= nLevel && rng.nextDouble() < 0.35) {
      newLetter = audioHistory[audioHistory.length - nLevel];
    }

    setState(() {
      currentTrial++;
      activeGridPos = newPos;
      currentAudioLetter = newLetter;
      positionHistory.add(newPos);
      audioHistory.add(newLetter);
    });

    HapticsHelper.lightImpact();

    trialTimer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted && isPlaying) {
        nextTrial();
      }
    });
  }

  void checkMatchPosition() {
    HapticsHelper.selectionClick();
    if (positionHistory.length > nLevel) {
      int targetPos = positionHistory[positionHistory.length - 1 - nLevel];
      if (activeGridPos == targetPos) {
        setState(() {
          matchPositionHits++;
          scorePoints += 100;
        });
      }
    }
  }

  void checkMatchAudio() {
    HapticsHelper.selectionClick();
    if (audioHistory.length > nLevel) {
      String targetAudio = audioHistory[audioHistory.length - 1 - nLevel];
      if (currentAudioLetter == targetAudio) {
        setState(() {
          matchAudioHits++;
          scorePoints += 100;
        });
      }
    }
  }

  void endSession() {
    trialTimer?.cancel();
    setState(() {
      isPlaying = false;
      activeGridPos = -1;
    });

    final provider = Provider.of<AppProvider>(context, listen: false);
    provider.logActivity(
      type: 'MENTAL',
      name: 'Dual $nLevel-Back Memory',
      durationMinutes: 5,
    );

    final theme = Theme.of(context);
    final primaryAccent = theme.colorScheme.primary;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardTheme.color,
        title: Text('¡Sesión Dual N-Back Completada!',
            style: TextStyle(color: primaryAccent, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nivel N: $nLevel-Back',
                style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
            const SizedBox(height: 8),
            Text('Puntuación Total: $scorePoints Pts',
                style: const TextStyle(color: AppTheme.accentGreen, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Actividad guardada en SQLite.',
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
  void dispose() {
    trialTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryAccent = theme.colorScheme.primary;
    final secondaryAccent = theme.colorScheme.secondary;
    final textPrimaryColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    final textSecondaryColor = theme.textTheme.bodyMedium?.color ?? Colors.grey;

    final cellBgInactive = isDark ? AppTheme.darkSurfaceLight : const Color(0xFFE2E8F0);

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
                    Icon(Icons.psychology, color: primaryAccent),
                    const SizedBox(width: 8),
                    Text(
                      'Dual N-Back',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textPrimaryColor,
                      ),
                    ),
                  ],
                ),
                DropdownButton<int>(
                  value: nLevel,
                  dropdownColor: theme.cardTheme.color,
                  style: TextStyle(color: primaryAccent, fontWeight: FontWeight.bold),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('N = 1')),
                    DropdownMenuItem(value: 2, child: Text('N = 2')),
                    DropdownMenuItem(value: 3, child: Text('N = 3')),
                  ],
                  onChanged: isPlaying
                      ? null
                      : (val) {
                          if (val != null) setState(() => nLevel = val);
                        },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Identifica si la posición o la letra coincide con la de hace $nLevel pasos.',
              style: TextStyle(color: textSecondaryColor, fontSize: 13),
            ),
            const SizedBox(height: 16),
            if (!isPlaying)
              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: startSession,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Iniciar Entrenamiento', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              )
            else ...[
              LinearProgressIndicator(
                value: currentTrial / totalTrials,
                backgroundColor: cellBgInactive,
                valueColor: AlwaysStoppedAnimation(primaryAccent),
              ),
              const SizedBox(height: 16),
              AspectRatio(
                aspectRatio: 1.2,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: 9,
                  itemBuilder: (context, index) {
                    bool isActive = index == activeGridPos;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: isActive ? primaryAccent : cellBgInactive,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: isActive
                            ? [
                                BoxShadow(
                                  color: primaryAccent.withValues(alpha: 0.6),
                                  blurRadius: 12,
                                )
                              ]
                            : null,
                      ),
                      child: Center(
                        child: isActive
                            ? Text(
                                currentAudioLetter,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: primaryAccent, width: 2),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: checkMatchPosition,
                      child: Text('Coincide Posición', style: TextStyle(color: primaryAccent, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: secondaryAccent, width: 2),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: checkMatchAudio,
                      child: Text('Coincide Letra', style: TextStyle(color: secondaryAccent, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
