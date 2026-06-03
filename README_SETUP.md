# Bestiário Mágico — Versão Corrigida 🐉

Projeto Flutter com tema de Grimório Medieval.
**Plataformas:** Chrome (Web) + Android
**Banco de dados:** Firebase Cloud Firestore

---

## ✅ Erros Corrigidos

### 1. Erro Crítico — `sqflite` não funciona em Chrome/Web
**Arquivo:** `pubspec.yaml`, `lib/core/database/db_helper.dart`
- **Original:** usava `sqflite` e `sqflite_common_ffi` (exclusivos de Android/Desktop)
- **Corrigido:** substituído por `firebase_core` + `cloud_firestore` (funciona em Chrome e Android)

### 2. Erro Crítico — `import 'dart:io'` quebra a build Web
**Arquivos:** `main.dart`, `db_helper.dart`
- **Original:** `import 'dart:io'` + `Platform.isWindows`, `Platform.isLinux`
- **Corrigido:** removido completamente. Firebase não precisa de checks de plataforma

### 3. Erro de Tipo — `id` incompatível com Firestore
**Arquivo:** `creature.dart`, `creature_repository.dart`, `creature_provider.dart`
- **Original:** `id` era `int` (tipo do SQLite)
- **Corrigido:** `id` agora é `String` (tipo dos Document IDs do Firestore)

### 4. Erro de Tipo — `List` sem genérico
**Arquivo:** `favorites_screen.dart`
- **Original:** `List creatures` (sem tipo) — compilava mas falhava em runtime
- **Corrigido:** `List<Creature> creatures`

### 5. Crash de Null Safety — `pageController.page` sem guard
**Arquivo:** `details_screen.dart` → `_PageTurnTransition`
- **Original:** `pageController.page` era lido fora do guard `haveDimensions`,
  causando null crash quando o widget ainda não tinha dimensões
- **Corrigido:** toda leitura de `.page` está dentro de `hasClients && haveDimensions`

### 6. Bug Assíncrono — `toggleFavorite` sem `await`
**Arquivo:** `details_screen.dart` → `_handleFavorite`
- **Original:** `setState` era chamado imediatamente, antes do Firestore completar
- **Corrigido:** `_handleFavorite` é agora `async`, com `await` e check `mounted`

---

## 🚀 Configuração do Firebase (sem modo administrador)

### Passo 1 — Criar projeto no Firebase
1. Acesse https://console.firebase.google.com/
2. Clique em **Adicionar projeto** → dê um nome (ex: `bestiario-magico`)
3. Vá em **Firestore Database** → **Criar banco de dados** → **Modo de teste**

### Passo 2 — Configurar para Android
1. No Console Firebase: **Adicionar app** → **Android**
2. Nome do pacote: `com.example.bestiario_magico`
3. Baixe o `google-services.json` e coloque em `android/app/`
4. Em `android/build.gradle` (raiz), adicione em `dependencies`:
   ```groovy
   classpath 'com.google.gms:google-services:4.4.2'
   ```
5. No final de `android/app/build.gradle`:
   ```groovy
   apply plugin: 'com.google.gms.google-services'
   ```

### Passo 3 — Configurar para Chrome/Web
1. No Console Firebase: **Adicionar app** → **Web**
2. Registre o app e copie os valores do bloco `firebaseConfig`
3. Abra `lib/firebase_options.dart` e substitua os placeholders:
   ```dart
   static const FirebaseOptions web = FirebaseOptions(
     apiKey: 'SEU_API_KEY_REAL',
     appId: 'SEU_APP_ID_REAL',
     // etc.
   );
   ```

### Passo 4 — (Opcional) FlutterFire CLI automático
Se tiver Node.js instalado, este método gera o `firebase_options.dart` automaticamente:
```bash
npx firebase-tools login
dart pub global activate flutterfire_cli
flutterfire configure
```
> Não requer modo administrador no Windows — apenas Node.js e Dart no PATH.

### Passo 5 — Executar
```bash
# Instalar dependências
flutter pub get

# Chrome
flutter run -d chrome

# Android (emulador ou dispositivo físico)
flutter run -d android
```

---

## 📁 Estrutura de Arquivos

```
lib/
├── firebase_options.dart          ← PREENCHER com suas chaves Firebase
├── main.dart                      ← CORRIGIDO
├── core/
│   ├── services/
│   │   └── firestore_service.dart ← NOVO (substitui db_helper.dart)
│   ├── theme/
│   │   └── grimmoire_theme.dart
│   └── widgets/
│       ├── grimmoire_card.dart
│       ├── rarity_indicator.dart
│       └── parchment_background.dart
└── features/bestiary/
    ├── data/repositories/
    │   └── creature_repository_impl.dart  ← CORRIGIDO (Firestore)
    ├── domain/
    │   ├── entities/creature.dart         ← CORRIGIDO (id: String)
    │   └── repositories/creature_repository.dart ← CORRIGIDO
    └── presentation/
        ├── pages/
        │   ├── home_screen.dart
        │   ├── favorites_screen.dart      ← CORRIGIDO (List<Creature>)
        │   └── details_screen.dart        ← CORRIGIDO (null safety + async)
        └── providers/
            └── creature_provider.dart     ← CORRIGIDO (String id)
```

---

## 📝 Notas sobre assets

Crie as pastas de assets ou o app exibirá o placeholder do grimório:
```
assets/
├── fonts/
│   ├── Eater-Regular.ttf
│   └── IMFellEnglishSC-Regular.ttf
└── images/
    ├── parchment_texture.png
    └── creatures/
        ├── dragon.png
        ├── wyvern.png
        └── ... (um arquivo por criatura)
```

Sem os assets, o app funciona normalmente — as fontes fazem fallback para
Google Fonts (requer internet) e as imagens exibem o placeholder artístico.
