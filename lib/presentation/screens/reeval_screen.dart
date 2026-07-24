import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../logic/app_provider.dart';
import 'iq_test_screen.dart';

class ReevalScreen extends StatelessWidget {
  const ReevalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final secondaryAccent = isDark ? AppTheme.darkSecondaryPurple : AppTheme.lightSecondaryPurple;
    final textPrimaryColor = theme.textTheme.bodyLarge?.color ?? (isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary);
    final textSecondaryColor = theme.textTheme.bodyMedium?.color ?? (isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary);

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
                      color: theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: secondaryAccent.withValues(alpha: 0.5)),
                      boxShadow: [
                        if (!isDark)
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.autorenew, size: 48, color: secondaryAccent),
                        const SizedBox(height: 12),
                        Text(
                          'Test Posterior Anti-Aprendizaje',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: textPrimaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Generación estocástica de matrices visuales para prevenir la memorización y medir la ganancia real de plasticidad cerebral.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: textSecondaryColor, fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: secondaryAccent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            daysSinceLast >= 7
                                ? 'Período óptimo recomendado (7+ días cumplidos)'
                                : 'Días desde la última evaluación: $daysSinceLast día(s)',
                            style: TextStyle(
                              color: isDark ? AppTheme.accentGreen : AppTheme.accentGreenLight,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: secondaryAccent,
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
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  if (history.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text('No hay evaluaciones registradas.', style: TextStyle(color: textSecondaryColor)),
                      ),
                    )
                  else
                    ...history.reversed.map((res) {
                      bool isBase = baseline?.id == res.id;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isBase ? theme.colorScheme.primary : secondaryAccent,
                            child: Text(
                              isBase ? 'BASE' : 'POST',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          title: Text(
                            'IQ: ${res.iqScore} Pts',
                            style: TextStyle(fontWeight: FontWeight.bold, color: textPrimaryColor),
                          ),
                          subtitle: Text(
                            'Aciertos: ${res.scoreRaw} | Tiempo: ${res.timeTakenSeconds ~/ 60}m ${res.timeTakenSeconds % 60}s\n'
                            'Fecha: ${res.testedAt.day}/${res.testedAt.month}/${res.testedAt.year} ${res.testedAt.hour}:${res.testedAt.minute.toString().padLeft(2, '0')}',
                            style: TextStyle(color: textSecondaryColor, fontSize: 12),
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
