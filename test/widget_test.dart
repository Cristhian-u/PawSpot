import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pawspot/app/pawspot_app.dart';

import 'support/test_preferences_repository.dart';

void main() {
  testWidgets('permite recorrer las cuatro secciones iniciales', (
    tester,
  ) async {
    await tester.pumpWidget(
      PawSpotApp(preferencesRepository: TestPreferencesRepository()),
    );

    expect(find.text('Avistamientos recientes'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_map')));
    await tester.pumpAndSettle();
    expect(find.text('Mapa de avistamientos'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_report')));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo avistamiento'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Publicar reporte'),
      250,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('new_report_list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    final publishButton = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Publicar reporte'),
        matching: find.byWidgetPredicate((widget) => widget is FilledButton),
      ),
    );
    expect(publishButton.onPressed, isNull);

    await tester.tap(find.byKey(const Key('nav_profile')));
    await tester.pumpAndSettle();
    expect(find.text('Tu perfil'), findsOneWidget);
    expect(find.text('Aún no hay una sesión activa'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_home')));
    await tester.pumpAndSettle();
    expect(find.text('Avistamientos recientes'), findsOneWidget);
  });
}
