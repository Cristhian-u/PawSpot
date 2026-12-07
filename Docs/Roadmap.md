# Plan de trabajo

Fecha límite: **9 de diciembre de 2026**. «Código listo» indica implementación local; una tarea de integración se cierra después de verificarla en Android con Firebase real.

| Tarea | Fecha límite | Objetivo | Estado |
| --- | --- | --- | --- |
| T02 | 2 dic | Proyecto Flutter, arquitectura, tema, navegación y documentación inicial | Código listo; pruebas locales pasaron |
| T03 | 3 dic | Registro e inicio de sesión | Código listo; falta proyecto Firebase y Android |
| T04 | 4 dic | Modelo, Firestore, listado, detalle y reglas | Código y prueba local de reglas listos; falta despliegue real |
| T05 | 5 dic | Formulario, cámara/galería, GPS, fecha/hora y fotos sin pago | Código listo; falta prueba en dispositivo y Firestore |
| T06 | 6 dic | OpenStreetMap, marcadores y detalle | Código listo; falta prueba en Android |
| T07 | 7 dic | Perfil, historial y preferencias | Código listo; falta prueba de persistencia en Android |
| T08 | 8 dic | Pruebas integrales Android, seguridad y correcciones | En curso: interfaz y preferencias en emulador; falta flujo Firebase real |
| Entrega | 9 dic | Demostración y documentación final | Pendiente |

## Criterios de cierre

- Una persona se registra, inicia sesión y publica con foto, GPS y fecha/hora reales.
- Otra cuenta consulta el reporte en listado, detalle y mapa; el historial propio solo muestra sus reportes.
- El filtro local sobrevive al reinicio.
- Las reglas y permisos se verifican en Android; `flutter analyze`, `flutter test` y `flutter build apk` terminan correctamente.

## Siguientes pasos de integración

1. Definir el `applicationId` final y crear/seleccionar proyecto Firebase Spark.
2. Registrar Android, habilitar Email/Password y Firestore, configurar los cuatro valores locales.
3. Desplegar reglas e índices; probar creación, lectura y denegación de escrituras indebidas con dos cuentas.
4. Instalar el NDK requerido, compilar APK y probar cámara, galería, GPS, mapa, red y preferencias en dispositivo.
