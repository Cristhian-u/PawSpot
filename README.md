# PawSpot

PawSpot es una aplicación Flutter para compartir avistamientos de perros y gatos extraviados. El MVP universitario tiene entrega prevista para el **9 de diciembre de 2026** y está orientado a Android.

## Funciones implementadas en el código

- Registro, inicio y cierre de sesión con Firebase Authentication (correo y contraseña).
- Publicación con tipo de mascota, foto de cámara o galería, GPS, fecha y hora, y descripción opcional.
- Listado reciente y detalle, mapa OpenStreetMap con marcadores, perfil e historial propio.
- Filtro de perros, gatos o todos, guardado con SharedPreferences.
- Interfaz Material 3 verde pastel y estados vacíos reales. **No hay reportes ni cuentas simulados en la aplicación**; las pruebas automatizadas usan servicios falsos.

La integración extremo a extremo **está validada** (9 de diciembre de 2026) con el proyecto Firebase Spark `pawspot-fc956` en un emulador Android Pixel 7 Pro: registro, publicación con foto de galería, GPS y descripción, listado, detalle, mapa, historial y filtro. Las reglas de `firestore.rules` están publicadas y se comprobaron con dos cuentas reales (ver [Docs/DevelopmentLog.md](Docs/DevelopmentLog.md)). Sin Firebase, la app explica qué falta y no permite publicar.

## Tecnología y almacenamiento

Flutter y Dart, Firebase Authentication, Cloud Firestore, `image_picker`, `geolocator`, `flutter_map` con OpenStreetMap y `shared_preferences`. Las fotos se reducen a JPEG de hasta 800 px por lado mayor, se recodifican sin metadatos y se guardan en documentos separados de Firestore (máximo 500 KB por foto). Es una solución para el MVP de bajo volumen, sujeta a las cuotas de Firestore. **Firebase Storage no se usa porque requiere activar Blaze**; no se activó ningún servicio de pago. Ver [Docs/MVP.md](Docs/MVP.md).

El mapa usa teselas públicas de OpenStreetMap con atribución visible, identificación de la app y caché de `flutter_map`. Para uso amplio hay que revisar la [política de teselas](https://operations.osmfoundation.org/policies/tiles/) y evaluar otro proveedor.

## Requisitos y ejecución

- Flutter 3.50.0 y Dart 3.14.0, o versiones compatibles con `pubspec.yaml`.
- Android SDK, NDK `28.2.13676358`, licencias aceptadas y emulador o teléfono.
- Para el flujo real: proyecto Firebase Spark, app Android registrada, Authentication y Firestore habilitados.

```bash
flutter doctor -v
flutter pub get
flutter run
```

Sin Firebase se pueden revisar las pantallas y navegación. Para el flujo real, define el `applicationId` definitivo (hoy `com.example.pawspot`), sigue [Docs/FirebaseSetup.md](Docs/FirebaseSetup.md) y ejecuta:

```bash
flutter run --dart-define-from-file=config/firebase.local.json
```

`config/firebase.local.json` está ignorado por Git. Nunca incluyas contraseñas, claves privadas o tokens administrativos en el repositorio.

## Verificaciones

```bash
flutter analyze
flutter test
flutter build apk --debug
```

Para instalar en un emulador con poco espacio conviene el APK release de una sola arquitectura (unos 22 MB; el de depuración ocupa unos 250 MB):

```bash
flutter build apk --release --target-platform android-x64 --dart-define-from-file=config/firebase.local.json
```

Las pruebas automatizadas usan servicios falsos; la conectividad con Firebase se validó manualmente en el emulador. Ver [Docs/DevelopmentLog.md](Docs/DevelopmentLog.md).

## Prueba manual en Android

1. Recorre Inicio, Mapa, Reportar y Perfil; revisa los estados vacíos y el estilo.
2. Con Firebase configurado, registra una cuenta de prueba, cierra sesión y vuelve a entrar.
3. Toma o elige una foto, permite obtener GPS, ajusta fecha/hora si procede y publica.
4. Comprueba listado, foto y detalle; pulsa el marcador del mapa para abrir el detalle.
5. Revisa el historial propio. Cambia el filtro, reinicia y comprueba que se conserva.
6. Con otra cuenta, verifica que el reporte sea visible en listado/mapa, pero no en su historial.

## Estructura

- `lib/app/`: inicio, tema y navegación.
- `lib/features/`: autenticación, reportes, mapa, perfil y preferencias.
- `test/`: pruebas de interfaz y flujo con servicios falsos.
- `firestore_tests/`: prueba local de permisos con Firebase Emulator Suite.
- `firestore.rules`, `firestore.indexes.json`: acceso y datos. Las reglas están publicadas y probadas en Firebase real; la exclusión de índice de `imageBase64` es opcional y se despliega con Firebase CLI.
- `Docs/`: alcance, plan, configuración y registro de desarrollo.

Consulta [Docs/MVP.md](Docs/MVP.md), [Docs/Roadmap.md](Docs/Roadmap.md) y [Docs/DevelopmentLog.md](Docs/DevelopmentLog.md).
