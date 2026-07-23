import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics_helper.dart';
import '../../../logic/app_provider.dart';

class BDNFCardioWidget extends StatefulWidget {
  const BDNFCardioWidget({super.key});

  @override
  State<BDNFCardioWidget> createState() => _BDNFCardioWidgetState();
}

class _BDNFCardioWidgetState extends State<BDNFCardioWidget> {
  bool isActive = false;
  int currentInterval = 0;
  final int totalIntervals = 6;
  int secondsRemaining = 30;
  bool isHighIntensity = true;
  Timer? timer;

  void startWorkout() {
    setState(() {
      isActive = true;
      currentInterval = 1;
      secondsRemaining = 30; // 30s High Intensity
      isHighIntensity = true;
    });

    HapticsHelper.mediumImpact();
    runTimer();
  }

  void runTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (secondsRemaining > 1) {
        setState(() => secondsRemaining--);
      } else {
        HapticsHelper.heavyImpact();
        if (isHighIntensity) {
          // Switch to low intensity recovery (15s)
          setState(() {
            isHighIntensity = false;
            secondsRemaining = 15;
          });
        } else {
          // Next interval
          if (currentInterval < totalIntervals) {
            setState(() {
              currentInterval++;
              isHighIntensity = true;
              secondsRemaining = 30;
            });
          } else {
            completeWorkout();
          }
        }
      }
    });
  }

  void completeWorkout() {
    timer?.cancel();
    setState(() => isActive = false);

    final provider = Provider.of<AppProvider>(context, listen: false);
    provider.logActivity(
      type: 'PHYSICAL',
      name: 'Cardio Aeróbico BDNF HIIT',
      durationMinutes: 10,
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('¡Estimulación BDNF Completada!',
            style: TextStyle(color: AppTheme.accentGreen)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¡El aumento de flujo sanguíneo ha liberado Factor Neurotrófico Derivado del Cerebro (BDNF)!',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
            SizedBox(height: 8),
            Text('10 minutos de entrenamiento físico registrados en SQLite.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Excelente', style: TextStyle(color: AppTheme.primaryCyan)),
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
                    Icon(Icons.directions_run, color: AppTheme.accentRed),
                    SizedBox(width: 8),
                    Text(
                      'Cardio Aeróbico BDNF (HIIT)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                if (isActive)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isHighIntensity ? AppTheme.accentRed : AppTheme.accentGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isHighIntensity ? 'MÁXIMO ESFUERZO' : 'RECUPERACIÓN',
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Intervalos HIIT de 30s esfuerzo / 15s descanso para maximizar la síntesis de BDNF y la neurogénesis.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            if (!isActive)
              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: startWorkout,
                  icon: const Icon(Icons.fitness_center),
                  label: const Text('Iniciar Rutina BDNF', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              )
            else ...[
              Center(
                child: Column(
                  children: [
                    Text(
                      'Intervalo $currentInterval de $totalIntervals',
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 140,
                          height: 140,
                          child: CircularProgressIndicator(
                            value: secondsRemaining / (isHighIntensity ? 30 : 15),
                            strokeWidth: 10,
                            backgroundColor: AppTheme.surfaceLight,
                            valueColor: AlwaysStoppedAnimation(
                              isHighIntensity ? AppTheme.accentRed : AppTheme.accentGreen,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${secondsRemaining}s',
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            Text(
                              isHighIntensity ? '¡Sprint!' : 'Descansa',
                              style: TextStyle(
                                color: isHighIntensity ? AppTheme.accentRed : AppTheme.accentGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
