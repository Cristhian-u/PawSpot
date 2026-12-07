import 'package:pawspot/features/preferences/preferences_repository.dart';

class TestPreferencesRepository implements PreferencesRepository {
  PetFilter current = PetFilter.all;

  @override
  Future<PetFilter> loadFilter() async => current;

  @override
  Future<void> saveFilter(PetFilter filter) async {
    current = filter;
  }
}
