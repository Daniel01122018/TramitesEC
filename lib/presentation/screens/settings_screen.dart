import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        title: const Text('Ajustes'),
      ),
      body: ListView(
        children: [
          // Header Card
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(
                    Icons.description,
                    size: 60,
                    color: AppTheme.primaryBlue,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'EcuTrámites',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Versión 1.0.0',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Options
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'General',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.info_outline, color: AppTheme.primaryBlue),
            title: const Text('Acerca de'),
            subtitle: const Text('Información de la aplicación'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showAboutDialog(context);
            },
          ),

          ListTile(
            leading: const Icon(Icons.help_outline, color: AppTheme.primaryBlue),
            title: const Text('Ayuda'),
            subtitle: const Text('Centro de ayuda y soporte'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Ayuda - Próximamente')),
              );
            },
          ),

          const Divider(height: 32),

          // Admin Section
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Administración',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.admin_panel_settings, color: Colors.grey),
            title: const Text(
              'Panel de Administrador',
              style: TextStyle(color: Colors.grey),
            ),
            subtitle: const Text(
              'Acceso para gestionar contenido',
              style: TextStyle(fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              context.push('/admin/login');
            },
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'EcuTrámites',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.description,
        size: 48,
        color: AppTheme.primaryBlue,
      ),
      children: [
        const Text(
          'Guía completa de trámites gubernamentales en Ecuador.',
        ),
        const SizedBox(height: 16),
        const Text(
          'Información actualizada sobre licencias, cédulas, RUC y más.',
        ),
      ],
    );
  }
}
