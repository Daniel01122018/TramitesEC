import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/tramite_model.dart';
import '../../core/theme/app_theme.dart';
import '../providers/favorites_provider.dart';

class TramiteDetailScreen extends ConsumerWidget {
  final Tramite tramite;

  const TramiteDetailScreen({super.key, required this.tramite});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(favoritesProvider).contains(tramite.id);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tramite.titulo),
          actions: [
            IconButton(
              icon: Icon(
                isFavorite ? Icons.bookmark : Icons.bookmark_border,
                color: isFavorite ? AppTheme.secondaryYellow : Colors.white,
              ),
              onPressed: () {
                ref.read(favoritesProvider.notifier).toggleFavorite(tramite.id);
              },
            ),
          ],
          bottom: const TabBar(
            indicatorColor: AppTheme.secondaryYellow,
            indicatorWeight: 3,
            tabs: [
              Tab(text: "Info & Requisitos"),
              Tab(text: "Pasos"),
              Tab(text: "Dónde ir"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _InfoTab(tramite: tramite, onLaunchUrl: _launchUrl),
            _PasosTab(tramite: tramite),
            _DondeIrTab(tramite: tramite, onLaunchUrl: _launchUrl),
          ],
        ),
      ),
    );
  }
}

class _InfoTab extends StatelessWidget {
  final Tramite tramite;
  final Function(String) onLaunchUrl;

  const _InfoTab({required this.tramite, required this.onLaunchUrl});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.account_balance, size: 30, color: AppTheme.primaryBlue),
              // Image.network(tramite.institucionLogoUrl)
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tramite.institucion,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    "Actualizado: ${tramite.ultimaActualizacion}",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        
        // Cost Card
        Card(
          color: AppTheme.primaryBlue,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: tramite.costos.map((costo) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      costo.descripcion,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    Text(
                      "${costo.moneda} ${costo.valor.toStringAsFixed(2)}",
                      style: const TextStyle(
                        color: AppTheme.secondaryYellow,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 20),

        const Text(
          "Requisitos",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ...tramite.requisitos.map((req) => _RequisitoItem(requisito: req)),

        const SizedBox(height: 20),
        const Text(
          "Descargas y Recursos",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: tramite.descargasYRecursos.map((recurso) {
            return ActionChip(
              avatar: Icon(
                recurso.tipo == 'PDF' ? Icons.picture_as_pdf : Icons.language,
                size: 18,
                color: Colors.white,
              ),
              label: Text(recurso.titulo),
              backgroundColor: AppTheme.primaryBlue,
              labelStyle: const TextStyle(color: Colors.white),
              onPressed: () => onLaunchUrl(recurso.url),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _RequisitoItem extends StatefulWidget {
  final Requisito requisito;

  const _RequisitoItem({required this.requisito});

  @override
  State<_RequisitoItem> createState() => _RequisitoItemState();
}

class _RequisitoItemState extends State<_RequisitoItem> {
  bool _isChecked = false;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: _isChecked,
      onChanged: (val) => setState(() => _isChecked = val!),
      title: Text(widget.requisito.item),
      subtitle: widget.requisito.tip != null ? Text(widget.requisito.tip!) : null,
      secondary: widget.requisito.esObligatorio
          ? const Icon(Icons.error_outline, color: Colors.red)
          : null,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: AppTheme.primaryBlue,
    );
  }
}

class _PasosTab extends StatelessWidget {
  final Tramite tramite;

  const _PasosTab({required this.tramite});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (tramite.adsConfig.mostrarBannerNativo)
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.amber.shade100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber),
            ),
            child: Row(
              children: [
                const Icon(Icons.star, color: Colors.amber),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tramite.adsConfig.textoAd,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        MarkdownBody(
          data: tramite.pasosMarkdown,
          styleSheet: MarkdownStyleSheet(
            h1: const TextStyle(color: AppTheme.primaryBlue, fontSize: 22),
            strong: const TextStyle(color: AppTheme.primaryBlue),
            p: const TextStyle(fontSize: 16, height: 1.5),
          ),
          onTapLink: (text, href, title) async {
             if (href != null) {
               final uri = Uri.parse(href);
               if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
                 // Handle error
               }
             }
          },
        ),
      ],
    );
  }
}

class _DondeIrTab extends StatelessWidget {
  final Tramite tramite;
  final Function(String) onLaunchUrl;

  const _DondeIrTab({required this.tramite, required this.onLaunchUrl});

  @override
  Widget build(BuildContext context) {
    if (tramite.agenciasHabilitadas.isEmpty) {
      return const Center(
        child: Text("Este trámite es 100% en línea."),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: tramite.agenciasHabilitadas.length,
      itemBuilder: (context, index) {
        final agencia = tramite.agenciasHabilitadas[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 15),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  agencia.nombre,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 5),
                    Expanded(child: Text(agencia.direccion)),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Colors.grey),
                    const SizedBox(width: 5),
                    Text(agencia.horario),
                  ],
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => onLaunchUrl(agencia.googleMapsUrl),
                    icon: const Icon(Icons.map),
                    label: const Text("Cómo llegar"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
