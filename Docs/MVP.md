# Alcance del MVP de PawSpot

**Entrega:** 9 de diciembre de 2026. **Plataforma principal:** Android.

## Objetivo

Permitir que usuarios registrados publiquen y consulten avistamientos de perros y gatos extraviados con fotografía, ubicación aproximada y momento observado.

## Funciones

| Función | Estado del código | Validación pendiente |
| --- | --- | --- |
| Registro e inicio de sesión | Formularios y servicio Firebase Authentication | Proyecto real y Android |
| Crear reportes | Formulario y escritura atómica de metadatos y foto | Firestore real y reglas desplegadas |
| Cámara y galería | Image Picker y preparación de JPEG | Dispositivos Android |
| Fotografías en la nube | Documentos `report_photos` en Cloud Firestore | Cuota, tamaño y uso real |
| GPS, fecha y hora | Geolocator; momento actual o elección manual | Dispositivo y permisos |
| Mapa interactivo | OpenStreetMap y flutter_map con marcadores | Red y Android |
| Listado y detalle | Hasta 100 reportes recientes y foto bajo demanda | Firebase real |
| Perfil e historial | Consulta filtrada por ID del usuario | Firebase real |
| Preferencias locales | Filtro de especie con SharedPreferences | Persistencia en Android |

La interfaz muestra mensajes claros cuando no hay configuración, sesión o datos. **Los reportes simulados solo existen dentro de las pruebas automatizadas.**

## Arquitectura

Carpetas por función, modelos pequeños y servicios con interfaces donde se necesitan datos externos. `AppShell` conserva navegación y filtro. Firestore y Authentication tienen implementaciones concretas; las pruebas inyectan implementaciones en memoria. No se añadió un gestor de estado externo. El `applicationId` `com.example.pawspot` es provisional y debe definirse antes de registrar Android en Firebase.

## Fotografías y costes

[Cloud Storage for Firebase requiere Blaze](https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024), así que el MVP guarda JPEG reducidos como Base64 en una colección separada de Firestore. [Firestore ofrece cuota gratuita en Spark](https://firebase.google.com/docs/firestore/pricing) y tiene [límite de 1 MiB por documento](https://firebase.google.com/docs/firestore/quotas). La app limita cada JPEG a 500 KB y las reglas limitan la cadena a 700 000 caracteres. Esta solución aumenta lecturas y almacenamiento y no conviene para una biblioteca de fotos grande. No se creó un bucket de Storage ni se activó Blaze.

## Seguridad y privacidad

- Se exige sesión para leer reportes y fotos. Un reporte nuevo debe pertenecer al usuario autenticado.
- Reporte y foto se crean en una escritura por lotes; las reglas comprueban ambos documentos. Edición y eliminación quedan fuera del MVP.
- La foto se recodifica sin EXIF y las coordenadas se redondean a cuatro decimales. La ubicación aproximada es visible para cualquier usuario registrado.
- El permiso de ubicación se solicita al obtener la posición. La cámara se abre solo al elegirla.
- Las reglas pasaron la prueba de permisos en el emulador local de Firestore y, el 9 de diciembre de 2026, **se publicaron y verificaron en el proyecto Firebase real** con dos cuentas.

## Fuera de alcance

Mensajería, notificaciones, búsqueda avanzada, moderación, eliminación/edición de reportes, seguimiento de casos, despliegue a tiendas y escalado de infraestructura.
