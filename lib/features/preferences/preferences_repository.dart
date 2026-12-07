import 'package:pawspot/features/reports/sighting_report.dart';

enum PetFilter { all, dogs, cats }

extension PetFilterLabel on PetFilter {
  String get label => switch (this) {
    PetFilter.all => 'Todas las mascotas',
    PetFilter.dogs => 'Solo perros',
    PetFilter.cats => 'Solo gatos',
  };

  bool includes(PetType type) => switch (this) {
    PetFilter.all => true,
    PetFilter.dogs => type == PetType.dog,
    PetFilter.cats => type == PetType.cat,
  };
}

abstract class PreferencesRepository {
  Future<PetFilter> loadFilter();

  Future<void> saveFilter(PetFilter filter);
}
