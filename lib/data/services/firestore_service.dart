import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/tramite_model.dart';
import '../../domain/models/institucion_model.dart';
import '../repositories/mock_repository.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'tramites';

  /// Get all trámites as a stream (real-time updates)
  Stream<List<Tramite>> getTramitesStream() {
    return _firestore
        .collection(_collection)
        .orderBy('titulo')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Tramite.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    });
  }

  /// Get a single trámite by ID
  Future<Tramite?> getTramiteById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (doc.exists) {
        return Tramite.fromJson({...doc.data()!, 'id': doc.id});
      }
      return null;
    } catch (e) {
      print('Error getting trámite: $e');
      return null;
    }
  }

  /// Add a new trámite (alias for createTramite to match interface if needed)
  Future<void> addTramite(Tramite tramite) async {
    await createTramite(tramite);
  }

  /// Create a new trámite
  Future<void> createTramite(Tramite tramite) async {
    try {
      // If ID is empty, let Firestore generate one
      final docRef = tramite.id.isEmpty 
          ? _firestore.collection(_collection).doc() 
          : _firestore.collection(_collection).doc(tramite.id);
      
      final tramiteData = tramite.toJson();
      // Ensure we don't save empty ID if we want Firestore to generate it, 
      // but here we are setting it on the docRef.
      
      await docRef.set(tramiteData);
    } catch (e) {
      print('Error creating trámite: $e');
      rethrow;
    }
  }

  /// Update an existing trámite
  Future<void> updateTramite(Tramite tramite) async {
    try {
      await _firestore.collection(_collection).doc(tramite.id).update(tramite.toJson());
    } catch (e) {
      print('Error updating trámite: $e');
      rethrow;
    }
  }

  /// Delete a trámite
  Future<void> deleteTramite(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
    } catch (e) {
      print('Error deleting trámite: $e');
      rethrow;
    }
  }

  // --- Instituciones CRUD ---

  /// Get stream of all instituciones
  Stream<List<Institucion>> getInstituciones() {
    return _firestore.collection('instituciones').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Institucion.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Add a new institucion
  Future<void> addInstitucion(Institucion institucion) async {
    await _firestore.collection('instituciones').add(institucion.toMap());
  }

  /// Update an existing institucion
  Future<void> updateInstitucion(Institucion institucion) async {
    await _firestore
        .collection('instituciones')
        .doc(institucion.id)
        .update(institucion.toMap());
  }

  /// Delete an institucion
  Future<void> deleteInstitucion(String id) async {
    await _firestore.collection('instituciones').doc(id).delete();
  }

  // --- Seeding ---

  /// Seed initial data if collection is empty
  Future<void> seedInitialData() async {
    final collection = _firestore.collection('tramites');
    final snapshot = await collection.get();

    if (snapshot.docs.isEmpty) {
      // Seed Instituciones
      final institucionesRef = _firestore.collection('instituciones');
      final instSnapshot = await institucionesRef.get();
      
      if (instSnapshot.docs.isEmpty) {
        final defaultInsts = [
          {'nombre': 'Registro Civil', 'descripcion': 'Identificación y registro de ciudadanos'},
          {'nombre': 'SRI', 'descripcion': 'Servicio de Rentas Internas'},
          {'nombre': 'ANT', 'descripcion': 'Agencia Nacional de Tránsito'},
          {'nombre': 'IESS', 'descripcion': 'Instituto Ecuatoriano de Seguridad Social'},
        ];
        
        for (var inst in defaultInsts) {
          await institucionesRef.add(inst);
        }
      }

      // Seed Tramites
      final mockTramites = MockRepository().getTramites();
      for (var tramite in mockTramites) {
        // Ensure ID is not part of the data if we want auto-id, or keep it if we want fixed ids
        await collection.add(tramite.toJson());
      }
    }
  }
}
