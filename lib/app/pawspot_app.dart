import 'package:material_ui/material_ui.dart';
import 'package:pawspot/app/app_shell.dart';
import 'package:pawspot/app/app_theme.dart';
import 'package:pawspot/features/auth/auth_service.dart';
import 'package:pawspot/features/preferences/preferences_repository.dart';
import 'package:pawspot/features/reports/location_service.dart';
import 'package:pawspot/features/reports/photo_selection_service.dart';
import 'package:pawspot/features/reports/report_repository.dart';

class PawSpotApp extends StatelessWidget {
  const PawSpotApp({
    this.authService,
    this.reportRepository,
    this.preferencesRepository,
    this.locationService,
    this.photoSelectionService,
    this.setupMessage,
    super.key,
  });

  final AuthService? authService;
  final ReportRepository? reportRepository;
  final PreferencesRepository? preferencesRepository;
  final LocationService? locationService;
  final PhotoSelectionService? photoSelectionService;
  final String? setupMessage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PawSpot',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AppShell(
        authService: authService,
        reportRepository: reportRepository,
        preferencesRepository: preferencesRepository,
        locationService: locationService,
        photoSelectionService: photoSelectionService,
        setupMessage: setupMessage,
      ),
    );
  }
}
