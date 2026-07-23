import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/exercise_widgets/dual_nback_widget.dart';
import '../widgets/exercise_widgets/sequence_widget.dart';
import '../widgets/exercise_widgets/stroop_widget.dart';
import '../widgets/exercise_widgets/bdnf_cardio_widget.dart';
import '../widgets/exercise_widgets/breathing_widget.dart';

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entrenamiento Cognitivo & Físico'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryCyan,
          labelColor: AppTheme.primaryCyan,
          unselectedLabelColor: AppTheme.textMuted,
          tabs: const [
            Tab(icon: Icon(Icons.psychology), text: 'Entrenamiento Mental'),
            Tab(icon: Icon(Icons.fitness_center), text: 'Físico & BDNF'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Mental Exercises List
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: const [
                DualNBackWidget(),
                SizedBox(height: 16),
                StroopWidget(),
                SizedBox(height: 16),
                SequenceWidget(),
              ],
            ),
          ),

          // Physical & Habits List
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: const [
                BDNFCardioWidget(),
                SizedBox(height: 16),
                BreathingWidget(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
