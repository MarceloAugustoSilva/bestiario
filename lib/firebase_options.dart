// lib/firebase_options.dart
//
// Configuração do Firebase para o projeto "bestiario-magico".
//
// ⚠️ IMPORTANTE — geração automática (recomendado):
//   A forma mais correta de gerar este arquivo (com os valores certos de
//   Android, iOS e Web) é rodar, na raiz do projeto:
//
//       dart pub global activate flutterfire_cli
//       flutterfire configure
//
//   Esse comando registra o app Android no Firebase e sobrescreve este
//   arquivo com as chaves corretas. Não precisa de modo administrador.
//
//   Os valores abaixo já vêm preenchidos com o app WEB do seu projeto e
//   são suficientes para o Firestore funcionar em Android e Web. As chaves
//   de Firebase do lado cliente NÃO são secretas (a segurança fica nas
//   regras do Firestore), então podem ficar no código.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Plataforma não suportada: $defaultTargetPlatform. '
          'Rode "flutterfire configure" para adicioná-la.',
        );
    }
  }

  // ── Web (Chrome) ────────────────────────────────────────────────────────
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBh1aWVAydZ678rcrU4qxIM9ozUjninJn8',
    appId: '1:634428910947:web:b68ff084349c714623f756',
    messagingSenderId: '634428910947',
    projectId: 'bestiario-magico',
    authDomain: 'bestiario-magico.firebaseapp.com',
    storageBucket: 'bestiario-magico.firebasestorage.app',
    measurementId: 'G-TJ6P2YP88N',
  );

  // ── Android ─────────────────────────────────────────────────────────────
  // Reutiliza os valores do projeto (funciona para Firestore). Ao rodar

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyASnUC-ioSjOlhXZZR9S5xuS5_Dgrx2kio',
    appId: '1:634428910947:android:acd7f30edc338be323f756',
    messagingSenderId: '634428910947',
    projectId: 'bestiario-magico',
    storageBucket: 'bestiario-magico.firebasestorage.app',
  );

  // "flutterfire configure", o appId correto de Android é gerado aqui.
}