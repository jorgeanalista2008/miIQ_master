import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../logic/app_provider.dart';
import '../../logic/iq_engine.dart';
import '../../logic/recommendation_engine.dart';

class DashboardScreen extends StatelessWidget {
  final Function(int) onNavigateToTab;

  const DashboardScreen({
    super.key,
    required this.onNavigateToTab,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final user = provider.currentUser;
        final latestIQ = provider.latestIQ;
        final diff = provider.iqDifference;
        final streak = provider.streakDays;
        final history = provider.iqHistory;
        final recommendations = provider.recommendations;

        if (user == null || latestIQ == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Profile Greeting
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hola, ${user.name}',
                            style: Theme.of(context).textTheme.displayMedium,
                          ),
                          Text(
                            IQEngine.getCognitiveLevelTitle(latestIQ.iqScore),
                            style: const TextStyle(
                              color: AppTheme.primaryCyan,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      // Streak Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.accentOrange.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.accentOrange.withOpacity(0.5)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.local_fire_department, color: AppTheme.accentOrange, size: 22),
                            const SizedBox(width: 4),
                            Text(
                              '$streak Días',
                              style: const TextStyle(
                                color: AppTheme.accentOrange,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Hero IQ Score Display Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF1A233A),
                          Color(0xFF0F172A),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.primaryCyan.withOpacity(0.4), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryCyan.withOpacity(0.15),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'COEFICIENTE INTELECTUAL (IQ)',
                          style: TextStyle(
                            color: AppTheme.primaryCyan,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${latestIQ.iqScore}',
                              style: const TextStyle(
                                fontSize: 64,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: diff >= 0
                                    ? AppTheme.accentGreen.withOpacity(0.2)
                                    : AppTheme.accentRed.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: diff >= 0 ? AppTheme.accentGreen : AppTheme.accentRed,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    diff >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                                    size: 14,
                                    color: diff >= 0 ? AppTheme.accentGreen : AppTheme.accentRed,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${diff >= 0 ? '+' : ''}$diff Base',
                                    style: TextStyle(
                                      color: diff >= 0 ? AppTheme.accentGreen : AppTheme.accentRed,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Text(
                          IQEngine.getIQCategory(latestIQ.iqScore),
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  // Timeline IQ Evolution Chart
                  Text(
                    'Evolución Temporal del IQ',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: SizedBox(
                        height: 180,
                        child: history.length < 2
                            ? const Center(
                                child: Text(
                                  'Realiza re-evaluaciones para generar el gráfico de evolución.',
                                  style: TextStyle(color: AppTheme.textMuted),
                                ),
                              )
                            : LineChart(
                                LineChartData(
                                  gridData: const FlGridData(show: false),
                                  titlesData: const FlTitlesData(
                                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  ),
                                  borderData: FlBorderData(show: false),
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: history.asMap().entries.map((e) {
                                        return FlSpot(e.key.toDouble(), e.value.iqScore.toDouble());
                                      }).toList(),
                                      isCurved: true,
                                      color: AppTheme.primaryCyan,
                                      barWidth: 3,
                                      isStrokeCapRound: true,
                                      dotData: const FlDotData(show: true),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        color: AppTheme.primaryCyan.withOpacity(0.15),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  // "Ruta de Mejora" Dynamic Recommendations
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ruta de Mejora',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      TextButton(
                        onPressed: () => onNavigateToTab(1), // Go to Exercises tab
                        child: const Text('Ver Todos', style: TextStyle(color: AppTheme.primaryCyan)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...recommendations.map((rec) => _buildRecommendationCard(context, rec)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecommendationCard(BuildContext context, RecommendationCardItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: item.category == 'MENTAL'
                ? AppTheme.primaryCyan.withOpacity(0.15)
                : AppTheme.accentRed.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            item.category == 'MENTAL' ? Icons.psychology : Icons.fitness_center,
            color: item.category == 'MENTAL' ? AppTheme.primaryCyan : AppTheme.accentRed,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                item.title,
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                item.badgeText,
                style: const TextStyle(color: AppTheme.accentGreen, fontSize: 10),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            item.description,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppTheme.textMuted),
        onTap: () => onNavigateToTab(1),
      ),
    );
  }
}
