import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/instituciones_provider.dart';
import '../../providers/tramites_provider.dart';
import '../../../domain/models/tramite_model.dart';
import '../../../domain/models/institucion_model.dart';

class TramiteFormScreen extends ConsumerStatefulWidget {
  final Tramite? tramite;

  const TramiteFormScreen({super.key, this.tramite});

  @override
  ConsumerState<TramiteFormScreen> createState() => _TramiteFormScreenState();
}

class _TramiteFormScreenState extends ConsumerState<TramiteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _tituloController;
  late TextEditingController _pasosController; // Using markdown directly for now
  late TextEditingController _enlaceController; // Mapping to descargasYRecursos or similar? Or just ignoring if not in model?
  // Model doesn't have 'enlaceLinea' directly, it has 'descargasYRecursos'. 
  // We'll assume the user wants to add a generic link resource.

  String? _selectedInstitucion;
  List<String> _requisitos = []; // We'll convert to List<Requisito>

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController(text: widget.tramite?.titulo ?? '');
    _pasosController = TextEditingController(text: widget.tramite?.pasosMarkdown ?? '');
    
    // Extract first link if available
    final firstLink = widget.tramite?.descargasYRecursos.firstOrNull?.url ?? '';
    _enlaceController = TextEditingController(text: firstLink);
    
    _selectedInstitucion = widget.tramite?.institucion;
    
    // Map existing Requisitos to Strings for simple editing
    _requisitos = widget.tramite?.requisitos.map((r) => r.item).toList() ?? [];
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _pasosController.dispose();
    _enlaceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final institucionesAsync = ref.watch(institucionesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tramite == null ? 'Nuevo Trámite' : 'Editar Trámite'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveTramite,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Título
            TextFormField(
              controller: _tituloController,
              decoration: const InputDecoration(
                labelText: 'Título del Trámite',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
            ),
            const SizedBox(height: 16),

            // Institución (Dropdown)
            institucionesAsync.when(
              data: (instituciones) => DropdownButtonFormField<String>(
                value: _selectedInstitucion,
                decoration: const InputDecoration(
                  labelText: 'Institución',
                  border: OutlineInputBorder(),
                ),
                items: instituciones.map((inst) {
                  return DropdownMenuItem(
                    value: inst.nombre,
                    child: Text(inst.nombre),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedInstitucion = value),
                validator: (value) => value == null ? 'Seleccione una institución' : null,
              ),
              loading: () => const LinearProgressIndicator(),
              error: (err, stack) => Text('Error cargando instituciones: $err'),
            ),
            const SizedBox(height: 16),

            // Pasos (Markdown)
            TextFormField(
              controller: _pasosController,
              decoration: const InputDecoration(
                labelText: 'Pasos / Descripción (Markdown)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
                hintText: 'Describe los pasos aquí...',
              ),
              maxLines: 10,
              validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
            ),
            const SizedBox(height: 16),

            // Enlace Web (Adding as a resource)
            TextFormField(
              controller: _enlaceController,
              decoration: const InputDecoration(
                labelText: 'Enlace Oficial (URL)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.link),
              ),
            ),
            const SizedBox(height: 24),

            // Requisitos
            _buildDynamicList(
              title: 'Requisitos',
              items: _requisitos,
              onAdd: () => setState(() => _requisitos.add('')),
              onRemove: (index) => setState(() => _requisitos.removeAt(index)),
              onChanged: (index, val) => _requisitos[index] = val,
            ),
            
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _saveTramite,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('GUARDAR TRÁMITE'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicList({
    required String title,
    required List<String> items,
    required VoidCallback onAdd,
    required Function(int) onRemove,
    required Function(int, String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            IconButton(onPressed: onAdd, icon: const Icon(Icons.add_circle, color: Colors.blue)),
          ],
        ),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('No hay elementos agregados', style: TextStyle(color: Colors.grey)),
          ),
        ...items.asMap().entries.map((entry) {
          final index = entry.key;
          final controller = TextEditingController(text: entry.value);
          controller.addListener(() {
            onChanged(index, controller.text);
          });
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: '$title ${index + 1}',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => onRemove(index),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Future<void> _saveTramite() async {
    if (!_formKey.currentState!.validate()) return;

    final cleanRequisitos = _requisitos
        .where((s) => s.trim().isNotEmpty)
        .map((s) => Requisito(item: s, esObligatorio: true))
        .toList();

    final recursos = <Recurso>[];
    if (_enlaceController.text.isNotEmpty) {
      recursos.add(Recurso(
        titulo: 'Enlace Oficial',
        tipo: 'web',
        url: _enlaceController.text.trim(),
      ));
    }

    // Construct Tramite object with defaults for missing fields
    final tramite = Tramite(
      id: widget.tramite?.id ?? '',
      titulo: _tituloController.text.trim(),
      institucion: _selectedInstitucion!,
      institucionLogoUrl: widget.tramite?.institucionLogoUrl ?? 'https://via.placeholder.com/150', // Default placeholder
      categoria: widget.tramite?.categoria ?? 'General',
      esTendencia: widget.tramite?.esTendencia ?? false,
      ultimaActualizacion: DateTime.now().toIso8601String(),
      publicoObjetivo: widget.tramite?.publicoObjetivo ?? ['Ciudadanía en general'],
      costos: widget.tramite?.costos ?? [],
      descargasYRecursos: recursos,
      agenciasHabilitadas: widget.tramite?.agenciasHabilitadas ?? [],
      requisitos: cleanRequisitos,
      pasosMarkdown: _pasosController.text,
      adsConfig: widget.tramite?.adsConfig ?? AdsConfig(mostrarBannerNativo: false, textoAd: ''),
    );

    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      
      if (widget.tramite == null) {
        await firestoreService.addTramite(tramite);
      } else {
        await firestoreService.updateTramite(tramite);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trámite guardado correctamente')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    }
  }
}
