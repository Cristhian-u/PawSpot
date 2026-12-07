import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawspot/app/pawspot_app.dart';
import 'package:pawspot/features/auth/auth_service.dart';
import 'package:pawspot/features/preferences/preferences_repository.dart';
import 'package:pawspot/features/reports/location_service.dart';
import 'package:pawspot/features/reports/photo_selection_service.dart';
import 'package:pawspot/features/reports/report_repository.dart';
import 'package:pawspot/features/reports/sighting_report.dart';

import 'support/test_preferences_repository.dart';

class SignedInAuthService implements AuthService {
  final user = const AuthUser(id: 'owner-1', email: 'ana@example.com');

  @override
  Stream<AuthUser?> get authStateChanges => Stream.value(user);

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}
}

class TestLocationService implements LocationService {
  @override
  Future<ReportLocation> currentLocation() async =>
      const ReportLocation(-16.5000, -68.1500);
}

class TestPhotoSelectionService implements PhotoSelectionService {
  TestPhotoSelectionService(this.photo);

  final Uint8List photo;

  @override
  Future<Uint8List?> pick(ImageSource source) async => photo;
}

class TestReportRepository implements ReportRepository {
  final _changes = StreamController<List<SightingReport>>.broadcast();
  final List<SightingReport> items = [];
  ReportDraft? lastDraft;

  @override
  Stream<List<SightingReport>> watchReports() async* {
    yield List.of(items);
    yield* _changes.stream;
  }

  @override
  Stream<List<SightingReport>> watchMine(String ownerId) async* {
    yield items.where((item) => item.ownerId == ownerId).toList();
    yield* _changes.stream.map(
      (reports) => reports.where((item) => item.ownerId == ownerId).toList(),
    );
  }

  @override
  Future<Uint8List?> loadPhoto(String reportId) async => lastDraft?.photoBytes;

  @override
  Future<String> create(ReportDraft draft) async {
    lastDraft = draft;
    items.add(
      SightingReport(
        id: 'report-1',
        ownerId: draft.ownerId,
        petType: draft.petType,
        description: draft.description,
        latitude: draft.latitude,
        longitude: draft.longitude,
        observedAt: draft.observedAt,
      ),
    );
    _changes.add(List.of(items));
    return 'report-1';
  }

  Future<void> dispose() => _changes.close();
}

Future<void> scrollToReport(
  WidgetTester tester,
  Finder target,
  double delta,
) async {
  await tester.scrollUntilVisible(
    target,
    delta,
    scrollable: find
        .descendant(
          of: find.byKey(const Key('new_report_list')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('publica un reporte y aplica el filtro local', (tester) async {
    final image = img.Image(width: 2, height: 2);
    final photo = Uint8List.fromList(img.encodeJpg(image));
    final reports = TestReportRepository();
    final preferences = TestPreferencesRepository();
    addTearDown(reports.dispose);

    await tester.pumpWidget(
      PawSpotApp(
        authService: SignedInAuthService(),
        reportRepository: reports,
        preferencesRepository: preferences,
        locationService: TestLocationService(),
        photoSelectionService: TestPhotoSelectionService(photo),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav_report')));
    await tester.pumpAndSettle();

    await scrollToReport(tester, find.byKey(const Key('report_publish')), 250);
    await tester.tap(find.byKey(const Key('report_publish')));
    await tester.pumpAndSettle();
    expect(find.text('Añade una fotografía.'), findsOneWidget);
    expect(reports.lastDraft, isNull);

    await scrollToReport(tester, find.text('Galería'), -250);
    await tester.tap(find.text('Galería'));
    await tester.pumpAndSettle();
    await scrollToReport(tester, find.text('Obtener ubicación GPS'), 250);
    await tester.tap(find.text('Obtener ubicación GPS'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      'Perro marrón con collar verde',
    );
    await scrollToReport(tester, find.byKey(const Key('report_publish')), 250);
    await tester.tap(find.byKey(const Key('report_publish')));
    await tester.pumpAndSettle();

    expect(reports.lastDraft?.ownerId, 'owner-1');
    expect(reports.lastDraft?.petType, PetType.dog);
    expect(reports.lastDraft?.latitude, -16.5);
    expect(find.text('Avistamientos recientes'), findsOneWidget);
    expect(find.text('Perro'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_profile')));
    await tester.pumpAndSettle();
    expect(find.text('Mis reportes'), findsOneWidget);
    expect(find.text('Perro'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byType(DropdownButtonFormField<PetFilter>),
      250,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('profile_list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<PetFilter>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(PetFilter.cats.label).last);
    await tester.pumpAndSettle();
    expect(preferences.current, PetFilter.cats);

    await tester.tap(find.byKey(const Key('nav_home')));
    await tester.pumpAndSettle();
    expect(find.text('Sin reportes para este filtro'), findsOneWidget);
  });
}
