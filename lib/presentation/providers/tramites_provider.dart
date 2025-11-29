import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/firestore_service.dart';
import '../../data/repositories/mock_repository.dart';
import '../../domain/models/tramite_model.dart';

// Firestore service provider
final firestoreServiceProvider = Provider<FirestoreService>((ref) => FirestoreService());

// Trámites stream provider (real-time from Firestore)
final tramitesProvider = StreamProvider<List<Tramite>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getTramitesStream();
});

// Seed initial data provider (call once on first run)
final seedDataProvider = FutureProvider<void>((ref) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  await firestoreService.seedInitialData();
});
