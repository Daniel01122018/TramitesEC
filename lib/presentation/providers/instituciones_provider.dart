import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/firestore_service.dart';
import '../../domain/models/institucion_model.dart';
import 'tramites_provider.dart'; // To reuse firestoreServiceProvider

final institucionesProvider = StreamProvider<List<Institucion>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getInstituciones();
});
