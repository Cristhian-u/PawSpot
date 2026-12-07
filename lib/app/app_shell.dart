import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:pawspot/features/auth/auth_service.dart';
import 'package:pawspot/features/home/home_screen.dart';
import 'package:pawspot/features/map/map_screen.dart';
import 'package:pawspot/features/profile/profile_screen.dart';
import 'package:pawspot/features/preferences/local_preferences_repository.dart';
import 'package:pawspot/features/preferences/preferences_repository.dart';
import 'package:pawspot/features/reports/new_report_screen.dart';
import 'package:pawspot/features/reports/location_service.dart';
import 'package:pawspot/features/reports/photo_selection_service.dart';
import 'package:pawspot/features/reports/report_repository.dart';

class AppShell extends StatefulWidget {
  const AppShell({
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
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  AuthUser? _user;
  PetFilter _filter = PetFilter.all;
  StreamSubscription<AuthUser?>? _authSubscription;
  late final PreferencesRepository _preferences;

  @override
  void initState() {
    super.initState();
    _preferences = widget.preferencesRepository ?? LocalPreferencesRepository();
    _loadFilter();
    _authSubscription = widget.authService?.authStateChanges.listen((user) {
      if (mounted) setState(() => _user = user);
    });
  }

  Future<void> _loadFilter() async {
    try {
      final filter = await _preferences.loadFilter();
      if (mounted) setState(() => _filter = filter);
    } catch (_) {
      // Se conserva el filtro «Todas» si las preferencias locales no están disponibles.
    }
  }

  Future<void> _changeFilter(PetFilter filter) async {
    final previous = _filter;
    setState(() => _filter = filter);
    try {
      await _preferences.saveFilter(filter);
    } catch (_) {
      if (mounted) {
        setState(() => _filter = previous);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo guardar la preferencia.')),
        );
      }
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(
        onOpenMap: () => setState(() => _selectedIndex = 1),
        user: _user,
        reports: widget.reportRepository,
        filter: _filter,
      ),
      MapScreen(
        active: _selectedIndex == 1,
        user: _user,
        reports: widget.reportRepository,
        filter: _filter,
      ),
      NewReportScreen(
        user: _user,
        reports: widget.reportRepository,
        onPublished: () => setState(() => _selectedIndex = 0),
        locationService: widget.locationService,
        photoSelectionService: widget.photoSelectionService,
      ),
      ProfileScreen(
        authService: widget.authService,
        reports: widget.reportRepository,
        filter: _filter,
        onFilterChanged: _changeFilter,
        setupMessage: widget.setupMessage,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.pets_rounded, size: 25),
            SizedBox(width: 9),
            Text('PawSpot', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            key: Key('nav_home'),
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            key: Key('nav_map'),
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Mapa',
          ),
          NavigationDestination(
            key: Key('nav_report'),
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Reportar',
          ),
          NavigationDestination(
            key: Key('nav_profile'),
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
