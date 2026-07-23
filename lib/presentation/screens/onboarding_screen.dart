import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptics_helper.dart';
import '../../logic/app_provider.dart';
import 'iq_test_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  String _selectedGender = 'M';

  bool _isSubmitting = false;

  void _submitOnboarding() async {
    if (!_formKey.currentState!.validate()) return;

    HapticsHelper.mediumImpact();
    setState(() => _isSubmitting = true);

    final name = _nameController.text.trim();
    final age = int.parse(_ageController.text.trim());

    final provider = Provider.of<AppProvider>(context, listen: false);
    await provider.registerUser(name: name, age: age, gender: _selectedGender);

    if (mounted) {
      // Launch mandatory Baseline IQ test
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const IQTestScreen(isBaseline: true),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.psychology,
                      size: 72,
                      color: AppTheme.primaryCyan,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'NeuraPeak - Rendimiento Cognitivo',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Medición y Optimización Neuropsicológica Offline (SQLite Local)',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 36),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Perfil del Usuario',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryCyan,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _nameController,
                              style: const TextStyle(color: AppTheme.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'Nombre o Alias',
                                prefixIcon: Icon(Icons.person, color: AppTheme.primaryCyan),
                                border: OutlineInputBorder(),
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Por favor ingresa tu nombre';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(color: AppTheme.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'Edad (Para ajuste de Puntaje Z)',
                                prefixIcon: Icon(Icons.cake, color: AppTheme.primaryCyan),
                                border: OutlineInputBorder(),
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Ingresa tu edad';
                                }
                                final age = int.tryParse(val);
                                if (age == null || age < 10 || age > 100) {
                                  return 'Ingresa una edad válida (10 - 100)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              value: _selectedGender,
                              dropdownColor: AppTheme.surfaceLight,
                              style: const TextStyle(color: AppTheme.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'Sexo (Biológico para normas)',
                                prefixIcon: Icon(Icons.people, color: AppTheme.primaryCyan),
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(value: 'M', child: Text('Masculino')),
                                DropdownMenuItem(value: 'F', child: Text('Femenino')),
                                DropdownMenuItem(value: 'OTHER', child: Text('Otro')),
                              ],
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedGender = val);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryCyan,
                        foregroundColor: AppTheme.background,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _isSubmitting ? null : _submitOnboarding,
                      child: _isSubmitting
                          ? const CircularProgressIndicator()
                          : const Text(
                              'Comenzar Test Base de IQ Obligatorio',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
