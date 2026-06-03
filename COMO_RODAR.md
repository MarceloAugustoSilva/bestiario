# Como rodar o Bestiário Mágico no celular (Android + Firebase)

Este projeto foi corrigido para usar **Cloud Firestore** como banco de dados.
As 14 criaturas são gravadas automaticamente no Firestore na primeira execução
(seed automático). As imagens são locais (ficam no próprio app, não precisam de
internet).

## Pré-requisitos
- Flutter instalado (`flutter --version` deve responder).
- Celular Android com **Depuração USB** ativada (ou um emulador).
- Internet ativa no celular/PC (o Firestore precisa de rede).

## Passo 1 — Gerar as pastas de plataforma
O projeto veio só com a pasta `lib/` e os assets. Na raiz do projeto, rode:

```bash
flutter create .
```

Isso cria as pastas `android/`, `ios/`, `web/` sem mexer no seu código `lib/`.

## Passo 2 — Configurar o Firebase (recomendado)
O arquivo `lib/firebase_options.dart` já vem preenchido com as chaves do seu
projeto `bestiario-magico` e funciona assim mesmo. Mas o jeito 100% correto
para Android é gerar automaticamente:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Selecione o projeto `bestiario-magico` e a plataforma **android**. Isso
registra o app e atualiza o `firebase_options.dart` com o appId certo.

> Não precisa de modo administrador — só Node/Dart no PATH.

## Passo 3 — Liberar o banco (modo de teste)
No console do Firebase → **Firestore Database** → aba **Regras**, deixe em
modo de teste enquanto faz a demonstração:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;   // somente para teste/aula
    }
  }
}
```

## Passo 4 — Instalar dependências e rodar
```bash
flutter pub get
flutter run
```

Com o celular conectado, o `flutter run` instala e abre o app direto no aparelho.

## Observação (APK de release)
Se for gerar um APK instalável (`flutter build apk`) em vez de `flutter run`,
adicione a permissão de internet em `android/app/src/main/AndroidManifest.xml`,
logo acima da tag `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

No modo `flutter run` (debug) essa permissão já vem por padrão.
