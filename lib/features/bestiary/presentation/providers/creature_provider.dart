
import 'package:flutter/foundation.dart';
import '../../domain/entities/creature.dart';
import '../../domain/repositories/creature_repository.dart';

enum CreatureLoadState { idle, loading, loaded, error }

class CreatureProvider extends ChangeNotifier {
  final CreatureRepository _repository;

  CreatureProvider(this._repository);

  // ─── Estado ───────────────────────────────────────────────────────
  CreatureLoadState _loadState = CreatureLoadState.idle;
  List<Creature> _allCreatures = [];
  List<Creature> _filteredCreatures = [];
  List<String> _categories = [];
  String _searchQuery = '';
  String? _selectedCategory;
  String? _errorMessage;

  // ─── Getters ──────────────────────────────────────────────────────
  CreatureLoadState get loadState => _loadState;
  List<Creature> get creatures => _filteredCreatures;
  List<Creature> get allCreatures => _allCreatures;
  List<String> get categories => _categories;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _loadState == CreatureLoadState.loading;

  List<Creature> get favorites =>
      _allCreatures.where((c) => c.isFavorite).toList();

  // ─── Carregamento inicial ─────────────────────────────────────────

  Future<void> loadCreatures() async {
    _setLoading();
    try {
      _allCreatures = await _repository.getAllCreatures();
      _categories = await _repository.getCategories();
      _applyFilters();
      _loadState = CreatureLoadState.loaded;
    } catch (e, st) {
      _errorMessage = e.toString();
      _loadState = CreatureLoadState.error;
      debugPrint('CreatureProvider.loadCreatures error: $e\n$st');
    }
    notifyListeners();
  }

  // ─── Busca em tempo real ──────────────────────────────────────────

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    _applyFilters();
    notifyListeners();
  }

  // ─── Filtro por categoria ─────────────────────────────────────────

  void selectCategory(String? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void clearCategoryFilter() => selectCategory(null);

  // ─── Favoritar ────────────────────────────────────────────────────

  Future<void> toggleFavorite(String creatureId) async {
    // FIX: era int — agora é String para compatibilidade com Firestore
    try {
      final updated = await _repository.toggleFavorite(creatureId);

      _allCreatures = _allCreatures.map((c) {
        return c.id == creatureId ? updated : c;
      }).toList();

      _applyFilters();
      notifyListeners();
    } catch (e) {
      debugPrint('CreatureProvider.toggleFavorite error: $e');
    }
  }

  // ─── Helpers internos ─────────────────────────────────────────────

  void _setLoading() {
    _loadState = CreatureLoadState.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _applyFilters() {
    var list = _allCreatures;

    if (_selectedCategory != null && _selectedCategory!.isNotEmpty) {
      list = list.where((c) => c.category == _selectedCategory).toList();
    }

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((c) => c.name.toLowerCase().contains(q)).toList();
    }

    _filteredCreatures = list;
  }

  Creature? creatureAtIndex(int index) {
    if (index < 0 || index >= _filteredCreatures.length) return null;
    return _filteredCreatures[index];
  }
}
