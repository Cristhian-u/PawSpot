# Registro de desarrollo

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
