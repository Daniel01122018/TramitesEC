import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/tramites_provider.dart';
import '../../domain/models/tramite_model.dart';
import '../../core/theme/app_theme.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _searchQuery = "";
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final tramitesAsync = ref.watch(tramitesProvider);
    
    // Trigger data seeding on first build
    ref.watch(seedDataProvider);
    
    return tramitesAsync.when(
      data: (allTramites) {
        // Filter logic
        final filteredTramites = allTramites.where((t) {
          final matchesSearch = t.titulo.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              t.institucion.toLowerCase().contains(_searchQuery.toLowerCase());
          final matchesCategory = _selectedCategory == null || t.categoria == _selectedCategory;
          return matchesSearch && matchesCategory;
        }).toList();

        final trendingTramites = allTramites.where((t) => t.esTendencia).toList();

        return Scaffold(
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                // Header & Search
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    color: AppTheme.primaryBlue,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Hola,",
                          style: TextStyle(color: Colors.white70, fontSize: 18),
                        ),
                        const Text(
                          "¿Qué trámite buscas?",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Hero(
                          tag: 'searchBar',
                          child: Material(
                            color: Colors.transparent,
                            child: TextField(
                              onChanged: (value) {
                                setState(() {
                                  _searchQuery = value;
                                });
                              },
                              decoration: InputDecoration(
                                hintText: "Licencia, Cédula, RUC...",
                                prefixIcon: const Icon(Icons.search, color: AppTheme.primaryBlue),
                                fillColor: Colors.white,
                                filled: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Categories
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        children: [
                          _CategoryChip(
                            label: "Todos",
                            isSelected: _selectedCategory == null,
                            onTap: () => setState(() => _selectedCategory = null),
                          ),
                          ...["Vehículos", "Identidad", "Vivienda", "Legal", "Salud"].map(
                            (category) => _CategoryChip(
                              label: category,
                              isSelected: _selectedCategory == category,
                              onTap: () => setState(() => _selectedCategory = category),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Trends Section (Only show if no search/filter active)
                if (_searchQuery.isEmpty && _selectedCategory == null) ...[
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      child: Text(
                        "Trámites más buscados",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 180,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        itemCount: trendingTramites.length,
                        itemBuilder: (context, index) {
                          final tramite = trendingTramites[index];
                          return _TrendCard(tramite: tramite);
                        },
                      ),
                    ),
                  ),
                ],

                // Results List
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Text(
                      "Resultados",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final tramite = filteredTramites[index];
                      return _TramiteListTile(tramite: tramite);
                    },
                    childCount: filteredTramites.length,
                  ),
                ),
                
                const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(tramitesProvider),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ActionChip(
        label: Text(label),
        backgroundColor: isSelected ? AppTheme.secondaryYellow : Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? AppTheme.primaryBlue : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        onPressed: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? Colors.transparent : Colors.grey.shade300,
          ),
        ),
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  final Tramite tramite;

  const _TrendCard({required this.tramite});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/tramite/${tramite.id}', extra: tramite),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 60,
                width: double.infinity,
                color: AppTheme.surfaceLightGrey,
                child: Center(
                  child: Icon(Icons.description, size: 30, color: AppTheme.primaryBlue),
                  // In a real app, use Image.network(tramite.institucionLogoUrl)
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tramite.institucion,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tramite.titulo,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TramiteListTile extends StatelessWidget {
  final Tramite tramite;

  const _TramiteListTile({required this.tramite});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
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
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/tramite/${tramite.id}', extra: tramite),
      ),
    );
  }
}
