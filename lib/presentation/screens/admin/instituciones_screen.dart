import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/instituciones_provider.dart';
import '../../providers/tramites_provider.dart'; // For firestoreServiceProvider
import '../../../domain/models/institucion_model.dart';
import '../../../core/theme/app_theme.dart';

class InstitucionesScreen extends ConsumerWidget {
  const InstitucionesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final institucionesAsync = ref.watch(institucionesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestionar Instituciones'),
      ),
      body: institucionesAsync.when(
        data: (instituciones) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: instituciones.length,
          itemBuilder: (context, index) {
            final institucion = instituciones[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.surfaceLightGrey,
                  child: Text(institucion.nombre.substring(0, 1).toUpperCase()),
                ),
                title: Text(institucion.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(institucion.descripcion),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showInstitucionDialog(context, ref, institucion),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(context, ref, institucion.id),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showInstitucionDialog(context, ref, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showInstitucionDialog(BuildContext context, WidgetRef ref, Institucion? institucion) {
    final nameController = TextEditingController(text: institucion?.nombre ?? '');
    final descController = TextEditingController(text: institucion?.descripcion ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(institucion == null ? 'Nueva Institución' : 'Editar Institución'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nombre (ej: SRI)'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Descripción'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nombre = nameController.text.trim();
              final descripcion = descController.text.trim();

              if (nombre.isEmpty) return;

              final firestoreService = ref.read(firestoreServiceProvider);

              if (institucion == null) {
                // Create
                final newInst = Institucion(id: '', nombre: nombre, descripcion: descripcion);
                await firestoreService.addInstitucion(newInst);
              } else {
                // Update
                final updatedInst = Institucion(id: institucion.id, nombre: nombre, descripcion: descripcion);
                await firestoreService.updateInstitucion(updatedInst);
              }

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar esta institución?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(firestoreServiceProvider).deleteInstitucion(id);
              if (context.mounted) Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
