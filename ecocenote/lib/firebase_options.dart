// GENERADO AUTOMÁTICAMENTE — normalmente no editarías este archivo a mano.
//
// La forma más fácil de obtener el archivo real es correr, dentro de la
// carpeta del proyecto Flutter:
//
//     dart pub global activate flutterfire_cli
//     flutterfire configure
//
// Eso te pedirá elegir tu proyecto de Firebase y las plataformas (Android/iOS/
// Web), y SOBREESCRIBIRÁ este archivo con tus valores reales (apiKey, appId,
// projectId, etc.), además de generar/actualizar los archivos nativos
// (android/app/google-services.json, ios/Runner/GoogleService-Info.plist).
//
// Los valores de abajo son PLACEHOLDERS y no funcionan tal cual — están aquí
// solo para que el proyecto compile mientras corres flutterfire configure.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions no ha sido configurado para esta plataforma. '
          'Corre `flutterfire configure` para generarlo.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCZrLoB6OxQj3BHjnpXQxamS5ZCNpzYe4M',
    appId: '1:160574715756:web:88f6ee559e356c60932549',
    messagingSenderId: '160574715756',
    projectId: 'ecocenote-bb6b4',
    authDomain: 'ecocenote-bb6b4.firebaseapp.com',
    storageBucket: 'ecocenote-bb6b4.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB2Sccc-baCVBRMbYOH2RldgoChVJ99jkc',
    appId: '1:160574715756:android:aece1cca3eb29ae2932549',
    messagingSenderId: 'REEMPLAZA',
    projectId: 'ecocenote-bb6b4',
    storageBucket: 'ecocenote-bb6b4.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB2Sccc-baCVBRMbYOH2RldgoChVJ99jkc',
    appId: '1:160574715756:android:aece1cca3eb29ae2932549',
    messagingSenderId: 'REEMPLAZA',
    projectId: 'ecocenote-bb6b4',
    storageBucket: 'ecocenote-bb6b4.appspot.com',
    iosBundleId: 'com.example.ecocenote',
  );
}
