// lib/features/bestiary/data/repositories/creature_repository_impl.dart
//
// Implementação com Cloud Firestore.
//  • Seeding automático via FirestoreService.seedIfEmpty() (popula as 14 criaturas).
//  • searchByName filtra client-side (Firestore não tem LIKE).
//  • toggleFavorite usa o Document ID (String) do Firestore.

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/creature.dart';
import '../../domain/repositories/creature_repository.dart';
import '../../../../core/services/firestore_service.dart';

class CreatureRepositoryImpl implements CreatureRepository {
  final FirestoreService _service;

  CreatureRepositoryImpl({FirestoreService? service})
      : _service = service ?? FirestoreService.instance;

  CollectionReference<Map<String, dynamic>> get _col => _service.creaturesRef;

  Future<void> _ensureSeeded() => _service.seedIfEmpty();

  // ── Leitura ───────────────────────────────────────────────────────────────

  @override
  Future<List<Creature>> getAllCreatures() async {
    await _ensureSeeded();
    final snap = await _col.orderBy('name').get();
    return snap.docs.map(Creature.fromFirestore).toList();
  }

  @override
  Future<List<Creature>> searchByName(String query) async {
    if (query.trim().isEmpty) return getAllCreatures();
    final all = await getAllCreatures();
    final q = query.toLowerCase();
    return all.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  @override
  Future<List<Creature>> filterByCategory(String category) async {
    await _ensureSeeded();
    final snap =
        await _col.where('category', isEqualTo: category).orderBy('name').get();
    return snap.docs.map(Creature.fromFirestore).toList();
  }

  @override
  Future<List<Creature>> getFavorites() async {
    await _ensureSeeded();
    final snap =
        await _col.where('is_favorite', isEqualTo: true).orderBy('name').get();
    return snap.docs.map(Creature.fromFirestore).toList();
  }

  @override
  Future<List<String>> getCategories() async {
    await _ensureSeeded();
    final snap = await _col.get();
    final categories = snap.docs
        .map((d) => (d.data()['category'] as String?) ?? '—')
        .toSet()
        .toList()
      ..sort();
    return categories;
  }

  // ── Escrita ───────────────────────────────────────────────────────────────

  @override
  Future<Creature> toggleFavorite(String id) async {
    final docRef = _col.doc(id);
    final snap = await docRef.get();

    if (!snap.exists) {
      throw StateError('Criatura com id=$id não encontrada no Firestore.');
    }

    final current = Creature.fromFirestore(snap);
    final newFavorite = !current.isFavorite;

    await docRef.update({'is_favorite': newFavorite});
    return current.copyWith(isFavorite: newFavorite);
  }
}
