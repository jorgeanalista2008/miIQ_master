import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/database/db_helper.dart';
import '../../logic/app_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> migrations = [];

  @override
  void initState() {
    super.initState();
    _loadMigrations();
  }

  Future<void> _loadMigrations() async {
    final db = await DBHelper.instance.database;
    final res = await db.query('schema_migrations');
    setState(() => migrations = res);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final user = provider.currentUser;
        final activities = provider.activities;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Inspector SQLite Local'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    color: AppTheme.surfaceLight,
                    child: const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Icon(Icons.storage, color: AppTheme.accentGreen, size: 32),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Base de Datos SQLite: neurapeak.db',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                                Text('100% Offline | Encriptación y Persistencia Local Estricta',
                                    style: TextStyle(color: AppTheme.accentGreen, fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Text('Tabla [users]', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  if (user != null)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.person_pin, color: AppTheme.primaryCyan),
                        title: Text('ID: ${user.id} | ${user.name}'),
                        subtitle: Text('Edad: ${user.age} años | Sexo: ${user.gender} | Creado: ${user.createdAt.toIso8601String()}'),
                      ),
                    ),

                  const SizedBox(height: 20),
                  Text('Tabla [activity_logs]', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  if (activities.isEmpty)
                    const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Sin logs de actividad')))
                  else
                    ...activities.take(10).map((act) => Card(
                          child: ListTile(
                            leading: Icon(
                              act.activityType == 'MENTAL' ? Icons.psychology : Icons.directions_run,
                              color: act.activityType == 'MENTAL' ? AppTheme.primaryCyan : AppTheme.accentRed,
                            ),
                            title: Text(act.activityName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Tipo: ${act.activityType} | Duración: ${act.durationMinutes}m | ${act.completedAt.toIso8601String()}'),
                          ),
                        )),

                  const SizedBox(height: 20),
                  Text('Tabla [schema_migrations]', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  ...migrations.map((m) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.security_update, color: AppTheme.accentOrange),
                          title: Text('Versión de Esquema: v${m['version']}'),
                          subtitle: Text('Aplicado en: ${m['applied_at']}'),
                        ),
                      )),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
