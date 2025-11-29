import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<String>>((ref) {
  return FavoritesNotifier();
});

class FavoritesNotifier extends StateNotifier<List<String>> {
  FavoritesNotifier() : super([]) {
    _loadFavorites();
  }

  final Box _box = Hive.box('favorites');

  void _loadFavorites() {
    final List<dynamic> ids = _box.get('ids', defaultValue: []);
    state = ids.cast<String>().toList();
  }

  void toggleFavorite(String id) {
    if (state.contains(id)) {
      state = state.where((element) => element != id).toList();
    } else {
      state = [...state, id];
    }
    _box.put('ids', state);
  }

  bool isFavorite(String id) {
    return state.contains(id);
  }
}
