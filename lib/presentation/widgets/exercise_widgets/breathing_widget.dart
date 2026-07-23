import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics_helper.dart';
import '../../../logic/app_provider.dart';

class BreathingWidget extends StatefulWidget {
  const BreathingWidget({super.key});

  @override
  State<BreathingWidget> createState() => _BreathingWidgetState();
}

class _BreathingWidgetState extends State<BreathingWidget>
    with SingleTickerProviderStateMixin {
  bool isActive = false;
  int cyclesCompleted = 0;
  final int totalCycles = 4;
  String phaseText = 'Inhala (4s)';
  int phaseSeconds = 4;

  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  Timer? phaseTimer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  void startBreathing() {
    setState(() {
      isActive = true;
      cyclesCompleted = 0;
    });

    runPhase(0);
  }

  void runPhase(int phaseIndex) {
    // 0: Inhale (4s), 1: Hold (4s), 2: Exhale (4s), 3: Hold (4s)
    if (!mounted) return;

    HapticsHelper.lightImpact();

    switch (phaseIndex % 4) {
      case 0:
        setState(() {
          phaseText = 'INHALA (4s)';
          phaseSeconds = 4;
        });
        _animController.forward(from: 0.0);
        break;
      case 1:
        setState(() {
          phaseText = 'MANTÉN (4s)';
          phaseSeconds = 4;
        });
        break;
      case 2:
        setState(() {
          phaseText = 'EXHALA (4s)';
          phaseSeconds = 4;
        });
        _animController.reverse(from: 1.0);
        break;
      case 3:
        setState(() {
          phaseText = 'MANTÉN (4s)';
          phaseSeconds = 4;
        });
        break;
    }

    phaseTimer?.cancel();
    phaseTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      int nextPhase = phaseIndex + 1;
      if (nextPhase % 4 == 0) {
        setState(() => cyclesCompleted++);
      }

      if (cyclesCompleted >= totalCycles) {
        finishSession();
      } else {
        runPhase(nextPhase);
      }
    });
  }

  void finishSession() {
    phaseTimer?.cancel();
    _animController.stop();
    setState(() => isActive = false);

    final provider = Provider.of<AppProvider>(context, listen: false);
    provider.logActivity(
      type: 'PHYSICAL',
      name: 'Respiración Box Deep Work',
      durationMinutes: 5,
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('¡Enfoque Profundo Logrado!',
            style: TextStyle(color: AppTheme.primaryCyan)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Frecuencia cardíaca regulada y corteza prefrontal en calma para máximo enfoque.',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
            SizedBox(height: 8),
            Text('Registro de hábito en SQLite exitoso.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Aceptar', style: TextStyle(color: AppTheme.primaryCyan)),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    phaseTimer?.cancel();
    _animController.dispose();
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
            const Row(
              children: [
                Icon(Icons.air, color: AppTheme.primaryCyan),
                SizedBox(width: 8),
                Text(
                  'Respiración Box 4-4-4-4',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Técnica de la Fuerza Naval (Navy SEALs) para reducir cortisol y entrar en estado de flujo Deep Work.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            if (!isActive)
              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryCyan,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: startBreathing,
                  icon: const Icon(Icons.self_improvement),
                  label: const Text('Iniciar Respiración', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              )
            else ...[
              Center(
                child: Column(
                  children: [
                    Text(
                      phaseText,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryCyan,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    AnimatedBuilder(
                      animation: _scaleAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  AppTheme.primaryCyan.withOpacity(0.8),
                                  AppTheme.secondaryPurple.withOpacity(0.3),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryCyan.withOpacity(0.5),
                                  blurRadius: 20 * _scaleAnimation.value,
                                  spreadRadius: 5,
                                )
                              ],
                            ),
                            child: const Center(
                              child: Icon(Icons.air, size: 48, color: Colors.white),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Ciclo ${cyclesCompleted + 1} de $totalCycles',
                      style: const TextStyle(color: AppTheme.textSecondary),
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
