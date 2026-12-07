import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawspot/app/firebase_configuration.dart';
import 'package:pawspot/app/pawspot_app.dart';
import 'package:pawspot/features/auth/auth_service.dart';
import 'package:pawspot/features/auth/firebase_auth_service.dart';
import 'package:pawspot/features/reports/firestore_report_repository.dart';
import 'package:pawspot/features/reports/report_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AuthService? authService;
  ReportRepository? reportRepository;
  String? setupMessage;
  if (FirebaseConfiguration.isConfigured) {
    try {
      await Firebase.initializeApp(options: FirebaseConfiguration.options);
      authService = FirebaseAuthService(FirebaseAuth.instance);
      reportRepository = FirestoreReportRepository(FirebaseFirestore.instance);
    } catch (_) {
      setupMessage =
          'No se pudo iniciar Firebase. Revisa la configuración y la conexión.';
    }
  } else {
    setupMessage = 'Firebase aún no está configurado. Consulta el README para habilitar el acceso.';
  }

  runApp(
    PawSpotApp(
      authService: authService,
      reportRepository: reportRepository,
      setupMessage: setupMessage,
    ),
  );
}
