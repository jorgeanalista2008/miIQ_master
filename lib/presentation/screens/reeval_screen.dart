import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../logic/app_provider.dart';
import 'iq_test_screen.dart';

class ReevalScreen extends StatelessWidget {
  const ReevalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final history = provider.iqHistory;
        final latest = provider.latestIQ;
        final baseline = provider.baselineIQ;

        int daysSinceLast = 0;
        if (latest != null) {
          daysSinceLast = DateTime.now().difference(latest.testedAt).inDays;
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Re-evaluación Cognitiva'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.secondaryPurple.withOpacity(0.5)),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.autorenew, size: 48, color: AppTheme.secondaryPurple),
                        const SizedBox(height: 12),
                        const Text(
                          'Test Posterior Anti-Aprendizaje',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Generación estocástica de matrices visuales para prevenir la memorización y medir la ganancia real de plasticidad cerebral.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            daysSinceLast >= 7
                                ? 'Período óptimo recomendado (7+ días cumplidos)'
                                : 'Días desde la última evaluación: $daysSinceLast día(s)',
                            style: const TextStyle(color: AppTheme.accentGreen, fontSize: 12),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.secondaryPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () {
                            final seed = DateTime.now().millisecondsSinceEpoch;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => IQTestScreen(
                                  isBaseline: false,
                                  dynamicSeed: seed,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.play_arrow),
                          label: const Text(
                            'Iniciar Re-evaluación Dinámica',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  Text(
                    'Histórico de Evaluaciones',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  if (history.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('No hay evaluaciones registradas.', style: TextStyle(color: AppTheme.textMuted)),
                      ),
                    )
                  else
                    ...history.reversed.map((res) {
                      bool isBase = baseline?.id == res.id;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isBase ? AppTheme.primaryCyan : AppTheme.secondaryPurple,
                            child: Text(
                              isBase ? 'BASE' : 'POST',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          title: Text(
                            'IQ: ${res.iqScore} Pts',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                          ),
                          subtitle: Text(
                            'Aciertos: ${res.scoreRaw} | Tiempo: ${res.timeTakenSeconds ~/ 60}m ${res.timeTakenSeconds % 60}s\n'
                            'Fecha: ${res.testedAt.day}/${res.testedAt.month}/${res.testedAt.year} ${res.testedAt.hour}:${res.testedAt.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
