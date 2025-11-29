import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/favorites_provider.dart';
import '../providers/tramites_provider.dart';

class SavedTramitesScreen extends ConsumerWidget {
  const SavedTramitesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedIds = ref.watch(favoritesProvider);
    final tramitesAsync = ref.watch(tramitesProvider);
    
    return tramitesAsync.when(
      data: (allTramites) {
        final savedTramites = allTramites.where((t) => savedIds.contains(t.id)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis Trámites Guardados"),
      ),
      body: savedTramites.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bookmark_border, size: 80, color: Colors.grey),
                  const SizedBox(height: 20),
                  const Text(
                    "Aún no tienes trámites guardados.",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      context.go('/');
                    },
                    child: const Text("Explorar Trámites"),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: savedTramites.length,
              itemBuilder: (context, index) {
                final tramite = savedTramites[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.surfaceLightGrey,
                      child: const Icon(Icons.business, color: AppTheme.primaryBlue),
                    ),
                    title: Text(
                      tramite.titulo,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(tramite.institucion),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () {
                        ref.read(favoritesProvider.notifier).toggleFavorite(tramite.id);
                      },
                    ),
                    onTap: () => context.push('/tramite/${tramite.id}', extra: tramite),
                  ),
                );
              },
            ),
    );
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text("Mis Trámites Guardados")),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(title: const Text("Mis Trámites Guardados")),
        body: Center(child: Text('Error: $error')),
      ),
    );
  }
}
