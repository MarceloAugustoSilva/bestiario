// lib/features/bestiary/domain/entities/creature.dart
//
// Entidade de domínio + (de)serialização para o Cloud Firestore.
//  • fromFirestore  → lê um documento do Firestore e cria uma Creature.
//  • toMap          → converte para Map (usado no seed/escrita).

import 'package:cloud_firestore/cloud_firestore.dart';

class Creature {
  final String id;
  final String name;
  final String category;
  final String description;
  final String rarity;
  final String imagePath;
  final bool isFavorite;
  final List<String> weaknesses;
  final String habitat;

  const Creature({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.rarity,
    required this.imagePath,
    this.isFavorite = false,
    this.weaknesses = const [],
    this.habitat = '—',
  });

  Creature copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    String? rarity,
    String? imagePath,
    bool? isFavorite,
    List<String>? weaknesses,
    String? habitat,
  }) {
    return Creature(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      rarity: rarity ?? this.rarity,
      imagePath: imagePath ?? this.imagePath,
      isFavorite: isFavorite ?? this.isFavorite,
      weaknesses: weaknesses ?? this.weaknesses,
      habitat: habitat ?? this.habitat,
    );
  }

  /// Converte para Map para salvar no Firestore.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'description': description,
      'rarity': rarity,
      'image_path': imagePath,
      'is_favorite': isFavorite,
      'weaknesses': weaknesses,
      'habitat': habitat,
    };
  }

  /// Lê um documento do Firestore e cria uma Creature.
  factory Creature.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};

    final rawWeak = data['weaknesses'];
    final List<String> parsedWeaknesses =
        rawWeak is List ? rawWeak.map((e) => e.toString()).toList() : <String>[];

    return Creature(
      id: doc.id,
      name: (data['name'] as String?) ?? 'Desconhecido',
      category: (data['category'] as String?) ?? '—',
      description: (data['description'] as String?) ?? '',
      rarity: (data['rarity'] as String?) ?? 'Comum',
      imagePath: (data['image_path'] as String?) ?? '',
      isFavorite: (data['is_favorite'] as bool?) ?? false,
      weaknesses: parsedWeaknesses,
      habitat: (data['habitat'] as String?) ?? '—',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Creature && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Creature(id: $id, name: $name, rarity: $rarity)';
}
