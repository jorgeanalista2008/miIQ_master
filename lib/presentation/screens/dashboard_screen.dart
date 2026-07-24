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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final primaryAccent = isDark ? AppTheme.darkPrimaryCyan : AppTheme.lightPrimaryBlue;
    final textPrimaryColor = theme.textTheme.bodyLarge?.color ?? (isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary);
    final textSecondaryColor = theme.textTheme.bodyMedium?.color ?? (isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary);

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
                  // Top Profile Greeting (Fixed overflow with Expanded)
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hola, ${user.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.displayMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              IQEngine.getCognitiveLevelTitle(latestIQ.iqScore),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: primaryAccent,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Theme Toggle & Streak Badge Row
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              provider.isDarkMode ? Icons.wb_sunny : Icons.nightlight_round,
                              color: provider.isDarkMode ? AppTheme.accentOrange : AppTheme.lightSecondaryPurple,
                              size: 22,
                            ),
                            onPressed: () => provider.toggleTheme(),
                            tooltip: 'Cambiar Modo Claro/Oscuro',
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppTheme.accentOrange.withValues(alpha: 0.15)
                                  : AppTheme.accentOrangeLight.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDark
                                    ? AppTheme.accentOrange.withValues(alpha: 0.5)
                                    : AppTheme.accentOrangeLight.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.local_fire_department,
                                  color: isDark ? AppTheme.accentOrange : AppTheme.accentOrangeLight,
                                  size: 18,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$streak Días',
                                  style: TextStyle(
                                    color: isDark ? AppTheme.accentOrange : AppTheme.accentOrangeLight,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Hero IQ Score Display Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? const [Color(0xFF1A233A), Color(0xFF0F172A)]
                            : const [Color(0xFF0F172A), Color(0xFF1E293B)], // Dark contrast hero card in both modes for high readability
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: primaryAccent.withValues(alpha: 0.4), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: primaryAccent.withValues(alpha: 0.15),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'COEFICIENTE INTELECTUAL (IQ)',
                          style: TextStyle(
                            color: primaryAccent,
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
                                fontSize: 60,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: diff >= 0
                                    ? AppTheme.accentGreen.withValues(alpha: 0.2)
                                    : AppTheme.accentRed.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: diff >= 0 ? AppTheme.accentGreen : AppTheme.accentRed,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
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
                            color: Color(0xFFCBD5E1),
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
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: SizedBox(
                        height: 180,
                        child: history.length < 2
                            ? Center(
                                child: Text(
                                  'Realiza re-evaluaciones para generar el gráfico de evolución.',
                                  style: TextStyle(color: textSecondaryColor),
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
                                      color: primaryAccent,
                                      barWidth: 3,
                                      isStrokeCapRound: true,
                                      dotData: const FlDotData(show: true),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        color: primaryAccent.withValues(alpha: 0.15),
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
                        style: theme.textTheme.titleLarge,
                      ),
                      TextButton(
                        onPressed: () => onNavigateToTab(1),
                        child: Text('Ver Todos', style: TextStyle(color: primaryAccent, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...recommendations.map((rec) => _buildRecommendationCard(context, rec, isDark, textPrimaryColor, textSecondaryColor, primaryAccent)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecommendationCard(
    BuildContext context,
    RecommendationCardItem item,
    bool isDark,
    Color textPrimaryColor,
    Color textSecondaryColor,
    Color primaryAccent,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: item.category == 'MENTAL'
                ? primaryAccent.withValues(alpha: 0.15)
                : AppTheme.accentRed.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            item.category == 'MENTAL' ? Icons.psychology : Icons.fitness_center,
            color: item.category == 'MENTAL' ? primaryAccent : AppTheme.accentRed,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                item.title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: textPrimaryColor, // High contrast text color dynamically adapting to theme!
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.accentGreen.withValues(alpha: 0.2)
                    : AppTheme.accentGreenLight.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? AppTheme.accentGreen : AppTheme.accentGreenLight,
                ),
              ),
              child: Text(
                item.badgeText,
                style: TextStyle(
                  color: isDark ? AppTheme.accentGreen : AppTheme.accentGreenLight,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6.0),
          child: Text(
            item.description,
            style: TextStyle(
              color: textSecondaryColor, // Clear slate/secondary text color!
              fontSize: 13,
            ),
          ),
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: textSecondaryColor),
        onTap: () => onNavigateToTab(1),
      ),
    );
  }
}
