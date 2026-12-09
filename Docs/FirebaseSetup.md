# Configuración de Firebase para Android

PawSpot usa Authentication y Cloud Firestore. **El 9 de diciembre de 2026 se conectó y probó con el proyecto Spark `pawspot-fc956`** (app Android `com.example.pawspot`). Sigue estos pasos para otro entorno sin habilitar Blaze ni Firebase Storage.

## 1. Registrar la app

1. Define el `applicationId` definitivo en `android/app/build.gradle.kts`; `com.example.pawspot` es provisional. Si lo cambias, ajusta también el paquete de `MainActivity.kt` o regenera Android con el identificador final.
2. Crea o selecciona un proyecto Firebase en Spark y registra una app Android con ese `applicationId`.
3. En Authentication, habilita **Correo electrónico/contraseña**.
4. Crea Cloud Firestore en una región adecuada. No dejes «modo de prueba» como configuración definitiva.

## 2. Configuración local

Copia `config/firebase.example.json` a `config/firebase.local.json` y rellena `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID` y `FIREBASE_PROJECT_ID` con los valores de la app. El archivo está ignorado por Git.

```bash
flutter run --dart-define-from-file=config/firebase.local.json
```

Los identificadores de cliente no reemplazan las reglas de seguridad. Nunca guardes contraseñas, tokens administrativos o claves privadas de cuentas de servicio en este archivo.

## 3. Probar las reglas localmente

Con Node.js y Firebase CLI instalados, abre dos terminales en la raíz del repositorio:

```bash
firebase emulators:start --project demo-pawspot --only firestore
```

```bash
npm --prefix firestore_tests ci
npm --prefix firestore_tests test
```

La prueba confirma permisos de lectura y escritura con usuarios simulados; no utiliza credenciales ni datos en la nube. Se ejecutó correctamente durante el desarrollo.

## 4. Reglas e índices reales

Revisa `firestore.rules` y `firestore.indexes.json` con el proyecto correcto. Inicia sesión en Firebase CLI y despliega solo Firestore:

```bash
firebase login
firebase deploy --project ID_DEL_PROYECTO --only firestore
```

La subida usa un lote con documentos en `reports` y `report_photos`. Comprueba con dos cuentas que se puede crear y leer, que el historial queda filtrado por dueño y que una modificación no autorizada se rechaza. Las reglas se publicaron desde la consola (Firestore → Reglas) y se validaron en el proyecto real con dos cuentas el 9 de diciembre de 2026. Si Firebase CLI no tiene sesión, pegar `firestore.rules` en la consola y pulsar Publicar es suficiente.

Para la app solo hacen falta los cuatro valores de `config/firebase.local.json`; se pueden copiar del `google-services.json` descargado de la consola (`current_key`, `mobilesdk_app_id`, `project_number` y `project_id`).

## 5. Android

Comprueba `flutter doctor -v`, instala el NDK `28.2.13676358` desde Android SDK Manager si falta y acepta las licencias. Sigue la prueba manual del [README](../README.md).

## Fuentes oficiales

- [Configurar Firebase para Flutter](https://firebase.google.com/docs/flutter/setup)
- [Autenticación con correo y contraseña](https://firebase.google.com/docs/auth/flutter/password-auth)
- [Reglas de Firestore y `getAfter`](https://firebase.google.com/docs/firestore/security/rules-conditions)
- [Cuotas de Firestore](https://firebase.google.com/docs/firestore/pricing)
- [Requisitos de Firebase Storage](https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024)
