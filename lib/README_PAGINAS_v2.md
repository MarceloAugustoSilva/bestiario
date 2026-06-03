# Páginas do Bestiário — v2

Este conjunto de arquivos implementa o modelo de página de criatura para o
bestiário, conforme solicitado. Substitua os arquivos correspondentes no
projeto (mesmo caminho relativo) e o app já abre o novo modelo na próxima
execução.

## Arquivos modificados/criados

### Modificados
- **`lib/features/bestiary/domain/entities/creature.dart`**
  Adicionados os campos `weaknesses: List<String>` e `habitat: String`.
  `fromFirestore` faz parse seguro (com fallback) caso documentos antigos
  não tenham os campos.

- **`lib/core/services/firestore_service.dart`**
  Catálogo atualizado para as 14 criaturas pedidas: Dragão, Wyvern, Hydra,
  Pégaso, Unicórnio, Fada, Gnomo, Elfo, Elfo Sombrio, Grifo, Fênix,
  Basilisco, Sereia, Lobisomem.
  Adicionado **versionamento de seed** (`bestiario_meta/seed`). Quando a
  constante `kSeedVersion` muda, o app limpa a coleção e re-popula sozinho.
  Isso significa que a próxima vez que o app abrir, ele apaga as criaturas
  antigas e insere as novas — sem precisar mexer no Firestore manualmente.

- **`lib/features/bestiary/presentation/pages/details_screen.dart`**
  Tela de detalhes redesenhada como página de grimório, com:
  - cabeçalho ornamental
  - título + categoria
  - ilustração emoldurada
  - raridade (estrelas + selo colorido)
  - descrição com **capitular** (primeira letra grande, sépia)
  - bloco de habitat
  - chips de fraquezas com ícones temáticos
  - rodapé com **número de página em algarismos romanos** (`I de XIV`)
  - efeito 3D de virar a página entre criaturas

### Criados
- **`lib/core/widgets/book_page_turn.dart`**
  Widget que aplica rotação 3D + sombra gradiente à página dentro de um
  `PageView`, simulando uma folha de pergaminho sendo virada.

- **`lib/core/widgets/weakness_chip.dart`**
  Componente que exibe uma fraqueza com ícone + cor temática. Resolve
  automaticamente as palavras-chave (prata → escudo prateado, fogo →
  chama vermelha, gelo → floco azul, lua nova → meia-lua escura,
  acônito → flor verde, espelho → ícone de espelho etc.).

## Imagens

Cada criatura aponta para um `image_path` em `assets/images/creatures/`.
Use estes nomes de arquivo (todos `.png` ou outro formato Flutter aceita;
basta atualizar o `image_path` no seed se preferir):

| Criatura       | Arquivo esperado            |
|----------------|-----------------------------|
| Dragão         | `dragao.png`                |
| Wyvern         | `wyvern.png`                |
| Hydra          | `hydra.png`                 |
| Pégaso         | `pegaso.png`                |
| Unicórnio      | `unicornio.png`             |
| Fada           | `fada.png`                  |
| Gnomo          | `gnomo.png`                 |
| Elfo           | `elfo.png`                  |
| Elfo Sombrio   | `elfo_sombrio.png`          |
| Grifo          | `grifo.png`                 |
| Fênix          | `fenix.png`                 |
| Basilisco      | `basilisco.png`             |
| Sereia         | `sereia.png`                |
| Lobisomem      | `lobisomem.png`             |

Enquanto as imagens não existirem, o `errorBuilder` mostra um placeholder
sépia com o texto "Ilustração a ser revelada" — não quebra o app.

Para que o Flutter carregue de fato os arquivos, descomente e ajuste a
seção `assets:` no `pubspec.yaml`:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/images/creatures/
```

## Ajustes finos (opcional)

- **Catálogo de criaturas** → `firestore_service.dart`, lista `_seedData()`.
  Para alterar descrição, raridade, habitat ou fraquezas de qualquer
  criatura, edite ali e incremente `kSeedVersion`.

- **Intensidade do efeito de virar página** → `book_page_turn.dart`,
  constante `maxAngle`. Atualmente `0.4 * π` (~72°). Valores menores
  (ex.: `0.25 * π`) tornam a virada mais sutil; maiores ficam dramáticos.

- **Capitular da descrição** → `details_screen.dart`, classe
  `_DropCapText`, parâmetro `fontSize: 36` para o `firstLetter`.

- **Novos ícones de fraqueza** → `weakness_chip.dart`, função
  `_resolveVisual`. Basta adicionar uma nova cláusula `if (w.contains(...))`
  com o ícone e a cor desejados.

## O que NÃO foi alterado

- `main.dart`, `creature_provider.dart`, `creature_repository.dart`,
  `creature_repository_impl.dart`, `grimmoire_card.dart`,
  `rarity_indicator.dart`, `parchment_background.dart`, `grimmoire_theme.dart`,
  `home_screen.dart`, `favorites_screen.dart` — todos ficam como estão.

  Os novos campos `weaknesses` e `habitat` são opcionais no construtor
  do `Creature`, com defaults (`[]` e `'—'`), portanto nenhum código
  existente quebra.
