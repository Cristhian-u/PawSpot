# Registro de desarrollo

## 2026-12-09 · Integración real con Firebase (T08/T10) y entrega

- Proyecto Firebase Spark `pawspot-fc956` con app Android `com.example.pawspot`. Los cuatro valores de cliente se copiaron del `google-services.json` a `config/firebase.local.json` (ignorado por Git). Authentication con correo/contraseña estaba activo; Cloud Firestore se creó en la consola y `firestore.rules` se publicó desde la pestaña Reglas. No se activó Blaze.
- El APK de depuración (unos 250 MB) no cabía en el emulador; se usó `flutter build apk --release --target-platform android-x64 --dart-define-from-file=config/firebase.local.json` (22 MB).
- GPS: con `LocationSettings` el plugin usaba Google Play Services, que abre el diálogo «Precisión de la ubicación» y falla si se rechaza. `location_service.dart` usa ahora `AndroidSettings(forceLocationManager: true)`, que lee el GPS del sistema sin ese diálogo. Verificado en el emulador con `adb emu geo fix -66.1568 -17.3895`.
- Flujo validado en el emulador Pixel 7 Pro y grabado en video: registro de cuenta de prueba, publicación de un perro con foto de galería, descripción y GPS, listado, detalle con foto, marcador en el mapa, «Mis reportes» y filtro «Solo gatos» (lista y mapa vacíos). El reporte quedó en `reports` y su foto en `report_photos`.
- Prueba con segunda cuenta contra Firestore real (API REST, 8/8 correctas): la segunda cuenta ve el reporte y su foto; su historial está vacío; sin sesión no se puede leer; se rechaza publicar a nombre de otro usuario, editar o borrar un reporte ajeno y crear un reporte sin foto o sin campos obligatorios.
- `flutter analyze` sin incidencias en el archivo modificado; `flutter test`: 4 pruebas aprobadas.
- Pendiente opcional: desplegar `firestore.indexes.json` con Firebase CLI (excluye `imageBase64` de la indexación) y definir el `applicationId` definitivo antes de publicar en tiendas.

## 2026-12-03 · Implementación del MVP en código

- Añadidos modelo de avistamiento, repositorio Firestore, listado, detalle, formulario, cámara/galería, GPS, fecha/hora, mapa con marcadores, historial y filtro local.
- Las fotos se redimensionan a un máximo de 800 px, se recodifican a JPEG sin EXIF y se guardan como Base64 en documentos separados de Firestore, con un límite de 500 KB por JPEG. Se eligió esta vía para evitar Firebase Storage y su requisito de Blaze en el MVP universitario. No se activó ningún servicio de pago.
- Se añadieron `firestore.rules` y `firestore.indexes.json`. La creación de reporte y foto usa una escritura por lotes. Una prueba con Firebase Emulator Suite verificó creación conjunta, lectura autenticada y denegación de lectura anónima, foto aislada, edición y eliminación. Falta despliegue y prueba con Firebase real.
- Las coordenadas se redondean a cuatro decimales antes de enviarlas. El mapa usa atribución visible y una identificación de PawSpot para las teselas OpenStreetMap.
- `flutter analyze` terminó sin incidencias. `flutter test` aprobó cuatro pruebas, incluida la reducción y recodificación de fotos. Estas pruebas usan servicios falsos y no validan Firebase real.
- `flutter doctor -v` informa Android SDK y licencias correctas. Se instaló NDK `28.2.13676358` mediante Android CLI; Gradle instaló también CMake 3.22.1 y Android Platform 34. `flutter build apk --debug` terminó correctamente y generó `build/app/outputs/flutter-apk/app-debug.apk`. El APK no contiene configuración Firebase.
- El APK se instaló y abrió en un emulador Pixel 7 Pro. Se revisaron Inicio, Mapa, Reportar y Perfil; se corrigió la tarjeta vacía de Mapa y se verificó en un APK reconstruido. El filtro «Solo perros» persistió tras cerrar y reabrir la app. No se probó el flujo de publicación con backend real.
- `npm test` en `firestore_tests/` pasó con el emulador local de Firestore. La dependencia gRPC de las pruebas se actualizó mediante un override; `npm install` informó cero vulnerabilidades.
- Pendientes de integración: `applicationId` definitivo, ID y configuración de un proyecto Firebase Spark, despliegue/verificación de reglas, prueba en Android con dos cuentas y revisión de cuota de Firestore.

## 2026-12-03 · Inicio de T03

- Añadidos `firebase_core` y `firebase_auth`; no se creó ningún proyecto ni se activó facturación.
- Implementados formularios de registro e inicio de sesión, validación, mensajes de error, lectura del estado de sesión y cierre de sesión. El perfil muestra el correo al recibir un usuario autenticado.
- La app conserva las cuatro pestañas cuando no hay configuración Firebase; en ese caso el perfil informa que falta conectar el proyecto.
- La configuración se recibe mediante `--dart-define-from-file=config/firebase.local.json`. Solo se guarda en Git una plantilla vacía.
- El CLI de Firebase instalado no pudo listar proyectos por problemas de conexión y autenticación. Falta el ID del proyecto y definir el `applicationId` Android definitivo antes de registrar la app.
- Las pruebas locales de interfaz cubren navegación, validación, registro, cierre e inicio de sesión con un servicio de prueba; esto no equivale a una prueba contra Firebase real.
- `flutter build apk --debug` no pudo finalizar: falta Android NDK `28.2.13676358` y la instalación automática del SDK no encontró ese paquete. El SDK Flutter instalado requiere esa versión. Instalarla desde Android Studio/SDK Manager y repetir la compilación.
- Pendiente: configurar y probar Firebase Authentication en Android, completar las herramientas/licencias del SDK y decidir el almacenamiento de fotografías sin activar pagos.

## 2026-12-02 · T02

- Repositorio inicial: solo README y `.gitignore`; no existía un proyecto Flutter.
- Entorno detectado: Flutter 3.50.0 estable y Dart 3.14.0.
- Proyecto Flutter creado para Android con identificador provisional `com.example.pawspot`.
- Implementados tema verde pastel, navegación inferior y cuatro pantallas iniciales con estados vacíos. Las acciones futuras están deshabilitadas y no se usan datos simulados.
- Añadida una prueba de navegación y de publicación deshabilitada.
- Documentada la exigencia de Blaze para Firebase Storage y alternativas gratuitas que requieren evaluación posterior. No se activaron servicios externos.
- `flutter doctor -v`: falta `cmdline-tools` del SDK Android y el estado de licencias es desconocido. La advertencia de Visual Studio afecta a compilaciones Windows, no al objetivo Android.
- `flutter analyze`: sin incidencias. `flutter test`: 1 prueba de navegación aprobada.
- No se ejecutó en Android durante T02: `flutter doctor` no detecta un dispositivo Android y faltan herramientas y licencias del SDK.

## Decisiones pendientes

- Confirmar con el equipo el `applicationId` definitivo y el proyecto Firebase Spark antes de la integración real.
- Evaluar una alternativa de almacenamiento de imágenes si el uso supera el volumen previsto para el MVP.
- Validar reglas, permisos y precisión publicada con pruebas en Android y cuentas reales.
