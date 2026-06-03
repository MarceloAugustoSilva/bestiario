// lib/core/services/firestore_service.dart
//
// ATUALIZAÇÕES (v2 — páginas do bestiário):
//  ✔ Catálogo atualizado para as 14 criaturas solicitadas pelo cliente:
//      Dragão, Wyvern, Hydra, Pégaso, Unicórnio, Fada, Gnomo, Elfo,
//      Elfo Sombrio, Grifo, Fênix, Basilisco, Sereia, Lobisomem.
//  ✔ Cada criatura agora possui os campos `weaknesses` e `habitat`.
//  ✔ Sistema de versionamento de seed (`bestiario_meta/seed`) — quando
//    a constante `kSeedVersion` é incrementada, o app limpa a coleção
//    e re-popula automaticamente, eliminando registros legados.

import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  FirestoreService._internal();
  static final FirestoreService instance = FirestoreService._internal();

  static const String collectionCreatures = 'creatures';
  static const String collectionMeta = 'bestiario_meta';
  static const String docSeed = 'seed';

  /// Incrementar este número força um re-seed completo no próximo open.
  /// v2 = bestiário com fraquezas e habitat.
  static const int kSeedVersion = 2;

  FirebaseFirestore get db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get creaturesRef =>
      db.collection(collectionCreatures);

  DocumentReference<Map<String, dynamic>> get _seedMetaRef =>
      db.collection(collectionMeta).doc(docSeed);

  // ─────────────────────────────────────────────────────────────────────────
  // Seeding
  // ─────────────────────────────────────────────────────────────────────────

  /// Verifica se a coleção precisa de seed/re-seed e executa se necessário.
  Future<void> seedIfEmpty() async {
    final metaSnap = await _seedMetaRef.get();
    final currentVersion =
        (metaSnap.data()?['version'] as int?) ?? 0; // 0 = nunca semeado

    final firstDoc = await creaturesRef.limit(1).get();
    final isEmpty = firstDoc.docs.isEmpty;

    // Precisa semear quando: vazio OU versão antiga.
    if (!isEmpty && currentVersion >= kSeedVersion) return;

    // Re-seed: limpa a coleção antes de popular novamente.
    if (!isEmpty) {
      await _wipeCreatures();
    }

    final batch = db.batch();
    for (final data in _seedData()) {
      batch.set(creaturesRef.doc(), data);
    }
    batch.set(_seedMetaRef, {
      'version': kSeedVersion,
      'updated_at': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  /// Apaga todos os documentos da coleção (usado no re-seed).
  Future<void> _wipeCreatures() async {
    final snap = await creaturesRef.get();
    // Firestore limita batches a 500 ops — suficiente para 14 docs.
    final batch = db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Dados das criaturas (v2)
  //
  // Cada entrada é uma página do grimório. Os textos foram redigidos
  // como descrições curtas — um parágrafo conciso suficiente para
  // a página do livro, sem encher de detalhes.
  // ─────────────────────────────────────────────────────────────────────────

  List<Map<String, dynamic>> _seedData() {
    return [
      {
        'name': 'Dragão',
        'category': 'Dragão',
        'description':
            'Senhor dos céus e guardião de tesouros ancestrais. Suas escamas reluzem como brasas vivas e seu rugido faz tremer vales inteiros. Diz-se que cada dragão guarda em sua memória o eco de mil eras.',
        'rarity': 'Lendário',
        'image_path': 'assets/images/creatures/dragao.jpg',
        'is_favorite': false,
        'habitat': 'Picos vulcânicos e cavernas profundas',
        'weaknesses': ['Lança Encantada', 'Gelo', 'Magia Antiga'],
      },
      {
        'name': 'Wyvern',
        'category': 'Dragão',
        'description':
            'Primo menor dos dragões — veloz, impiedoso e território. Possui apenas duas patas e cauda venenosa em forma de lança. Caçadores experientes a temem mais do que qualquer outra fera alada.',
        'rarity': 'Épico',
        'image_path': 'assets/images/creatures/wyvern.jpg',
        'is_favorite': false,
        'habitat': 'Penhascos rochosos e desfiladeiros',
        'weaknesses': ['Flechas', 'Frio', 'Vento'],
      },
      {
        'name': 'Hydra',
        'category': 'Monstro',
        'description':
            'Serpente das águas com múltiplas cabeças que se regeneram ao serem decepadas. Cada nova cabeça nasce mais faminta e raivosa que a anterior. Habita pântanos e lagos profundos.',
        'rarity': 'Épico',
        'image_path': 'assets/images/creatures/hydra.jpg',
        'is_favorite': false,
        'habitat': 'Pântanos sombrios e lagos esquecidos',
        'weaknesses': ['Fogo', 'Lâmina Sagrada'],
      },
      {
        'name': 'Pégaso',
        'category': 'Celestial',
        'description':
            'Cavalo alado nascido do sangue da Medusa. Onde suas patas pousam, brotam nascentes de água cristalina. Voa tão alto que seus cascos raspam as estrelas nas noites frias.',
        'rarity': 'Raro',
        'image_path': 'assets/images/creatures/pegaso.jpg',
        'is_favorite': false,
        'habitat': 'Picos celestes e campos de nuvens',
        'weaknesses': ['Cordas', 'Peso', 'Tempestades'],
      },
      {
        'name': 'Unicórnio',
        'category': 'Celestial',
        'description':
            'Cavalo alvo como a neve da lua, dotado de um chifre espiral que purifica venenos e cura feridas. Aparece apenas para almas de coração puro, em clareiras iluminadas pelo luar.',
        'rarity': 'Lendário',
        'image_path': 'assets/images/creatures/unicornio.jpg',
        'is_favorite': false,
        'habitat': 'Clareiras sagradas iluminadas pelo luar',
        'weaknesses': ['Impureza', 'Magia Negra', 'Mentiras'],
      },
      {
        'name': 'Fada',
        'category': 'Pequeno Povo',
        'description':
            'Ser minúsculo de asas translúcidas que emanam luz de lua. Caprichosa e travessa, pode tanto abençoar uma colheita quanto arruinar um reino com um único pensamento maldoso.',
        'rarity': 'Incomum',
        'image_path': 'assets/images/creatures/fada.jpg',
        'is_favorite': false,
        'habitat': 'Bosques encantados e jardins esquecidos',
        'weaknesses': ['Ferro', 'Sinos', 'Ouro'],
      },
      {
        'name': 'Gnomo',
        'category': 'Pequeno Povo',
        'description':
            'Criaturinha da terra, hábil minerador e alquimista. Conhece cada veia de minério nas entranhas da montanha. Desconfiado de estranhos, mas leal até a morte aos aliados.',
        'rarity': 'Comum',
        'image_path': 'assets/images/creatures/gnomo.jpg',
        'is_favorite': false,
        'habitat': 'Túneis subterrâneos e minas profundas',
        'weaknesses': ['Sol', 'Fumaça'],
      },
      {
        'name': 'Elfo',
        'category': 'Povo Antigo',
        'description':
            'Povo gracioso e longevo dos bosques ancestrais. Mestres do arco e da magia da natureza. Seus olhos guardam o silêncio das eras e suas canções fazem as folhas se moverem sem vento.',
        'rarity': 'Raro',
        'image_path': 'assets/images/creatures/elfo.jpg',
        'is_favorite': false,
        'habitat': 'Florestas antigas e cidades arbóreas',
        'weaknesses': ['Ferro Bruto', 'Caos'],
      },
      {
        'name': 'Elfo Sombrio',
        'category': 'Povo Antigo',
        'description':
            'Ramo decaído dos elfos antigos que renegou a luz do sol e abraçou os caminhos das profundezas. Pele cinzenta como cinzas, cabelos brancos como nevoeiro, traiçoeiros e mortais.',
        'rarity': 'Épico',
        'image_path': 'assets/images/creatures/elfo_sombrio.jpg',
        'is_favorite': false,
        'habitat': 'Cidades subterrâneas em cavernas abissais',
        'weaknesses': ['Luz Solar', 'Prata', 'Dia'],
      },
      {
        'name': 'Grifo',
        'category': 'Besta',
        'description':
            'Metade águia, metade leão — símbolo máximo da nobreza e da coragem. Guarda os picos sagrados e escolhe apenas os mais valorosos para carregá-lo no dorso.',
        'rarity': 'Épico',
        'image_path': 'assets/images/creatures/grifo.jpg',
        'is_favorite': false,
        'habitat': 'Picos sagrados e cumes ventosos',
        'weaknesses': ['Encantamentos', 'Engano'],
      },
      {
        'name': 'Fênix',
        'category': 'Celestial',
        'description':
            'Ave de fogo eterno que renasce de suas próprias cinzas a cada morte. Suas lágrimas têm poder de cura milagrosa. Cada ciclo de renascimento dura exatamente quinhentos anos.',
        'rarity': 'Lendário',
        'image_path': 'assets/images/creatures/fenix.jpg',
        'is_favorite': false,
        'habitat': 'Desertos quentes e templos abandonados',
        'weaknesses': ['Água Benta', 'Sombra Eterna'],
      },
      {
        'name': 'Basilisco',
        'category': 'Monstro',
        'description':
            'O Rei das Serpentes. Seu olhar transforma qualquer ser vivo em pedra num piscar de olhos. Apenas o reflexo de seu próprio olhar pode deter este terror rastejante.',
        'rarity': 'Raro',
        'image_path': 'assets/images/creatures/basilisco.jpg',
        'is_favorite': false,
        'habitat': 'Catacumbas e ruínas de templos antigos',
        'weaknesses': ['Espelhos', 'Galos', 'Doninhas'],
      },
      {
        'name': 'Sereia',
        'category': 'Aquático',
        'description':
            'Ser dual das profundezas marinhas, metade mulher de beleza incomparável, metade peixe das águas frias. Seu canto hipnótico atrai marinheiros para os abismos sem retorno.',
        'rarity': 'Raro',
        'image_path': 'assets/images/creatures/sereia.jpg',
        'is_favorite': false,
        'habitat': 'Recifes traiçoeiros e ilhotas no mar aberto',
        'weaknesses': ['Cera', 'Música Pura', 'Águas Doces'],
      },
      {
        'name': 'Lobisomem',
        'category': 'Amaldiçoado',
        'description':
            'Homem amaldiçoado a transformar-se em fera lupina sob a lua cheia. Mantém memória humana fragmentada, mas a fome bestial sobrepuja qualquer remorso. A maldição passa pela mordida.',
        'rarity': 'Épico',
        'image_path': 'assets/images/creatures/lobisomem.jpg',
        'is_favorite': false,
        'habitat': 'Florestas densas próximas a aldeias',
        'weaknesses': ['Prata', 'Lua Nova', 'Acônito'],
      },
    ];
  }
}
