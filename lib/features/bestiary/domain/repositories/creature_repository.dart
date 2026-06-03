// lib/features/bestiary/domain/repositories/creature_repository.dart
//
// CORREÇÃO:
//  ✔ `toggleFavorite(int id)` → `toggleFavorite(String id)` para alinhar
//    com o tipo do id do Firestore.

import '../entities/creature.dart';

/// Contrato abstrato que define as operações disponíveis sobre criaturas.
abstract class CreatureRepository {
  Future<List<Creature>> getAllCreatures();
  Future<List<Creature>> searchByName(String query);
  Future<List<Creature>> filterByCategory(String category);
  Future<Creature> toggleFavorite(String id); // FIX: era int
  Future<List<Creature>> getFavorites();
  Future<List<String>> getCategories();
}
