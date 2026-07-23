import '../data/models/iq_result_model.dart';
import '../data/models/activity_model.dart';

class RecommendationCardItem {
  final String title;
  final String description;
  final String category; // 'MENTAL' | 'PHYSICAL'
  final String routeKey; // Key for navigation
  final String badgeText;
  final String iconName;

  const RecommendationCardItem({
    required this.title,
    required this.description,
    required this.category,
    required this.routeKey,
    required this.badgeText,
    required this.iconName,
  });
}

class RecommendationEngine {
  static List<RecommendationCardItem> generateRecommendations({
    required IQResultModel? latestIQ,
    required List<ActivityModel> activities,
  }) {
    List<RecommendationCardItem> cards = [];

    int mentalCount = activities.where((a) => a.activityType == 'MENTAL').length;
    int physicalCount = activities.where((a) => a.activityType == 'PHYSICAL').length;

    // 1. Working memory recommendation if IQ < 115 or mentalCount < 3
    if (latestIQ == null || latestIQ.iqScore < 115 || mentalCount < 3) {
      cards.add(const RecommendationCardItem(
        title: 'Memoria de Trabajo: Dual N-Back',
        description: 'Entrena la corteza prefrontal dorsolateral para expandir tu capacidad de almacenamiento activo.',
        category: 'MENTAL',
        routeKey: 'dual_nback',
        badgeText: 'Prioridad Alta',
        iconName: 'brain',
      ));
    }

    // 2. Physical BDNF cardio recommendation if physicalCount < 2
    if (physicalCount < 2) {
      cards.add(const RecommendationCardItem(
        title: 'Cardio Aeróbico BDNF (HIIT)',
        description: 'Estimula la neurogénesis en el hipocampo y aumenta el flujo sanguíneo cerebral mediante intervalos.',
        category: 'PHYSICAL',
        routeKey: 'bdnf_cardio',
        badgeText: 'Salud Neuronal',
        iconName: 'heart_pulse',
      ));
    }

    // 3. Processing Speed & Logic Sequences
    cards.add(const RecommendationCardItem(
      title: 'Razonamiento Lógico & Patrones',
      description: 'Optimiza la velocidad de procesamiento de señales visuales y resolución de matrices.',
      category: 'MENTAL',
      routeKey: 'sequences',
      badgeText: 'Velocidad IQ',
      iconName: 'zap',
    ));

    // 4. Mental Flexibility & Response Inhibition (Stroop)
    cards.add(const RecommendationCardItem(
      title: 'Inhibición & Flexibilidad Mental',
      description: 'Fortalece el control ejecutivo suprimiendo respuestas automáticas (Efecto Stroop).',
      category: 'MENTAL',
      routeKey: 'stroop',
      badgeText: 'Control Ejecutivo',
      iconName: 'shield',
    ));

    // 5. Deep Work Box Breathing
    cards.add(const RecommendationCardItem(
      title: 'Enfoque Profundo & Respiración Box',
      description: 'Regula el sistema nervioso autónomo (4-4-4-4) para reducir la fatiga cognitiva antes de test.',
      category: 'PHYSICAL',
      routeKey: 'breathing',
      badgeText: 'Enfoque & Calma',
      iconName: 'wind',
    ));

    return cards;
  }
}
