import 'package:pawspot/features/preferences/preferences_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalPreferencesRepository implements PreferencesRepository {
  LocalPreferencesRepository() : _preferences = SharedPreferencesAsync();

  static const _filterKey = 'preferred_pet_filter';
  final SharedPreferencesAsync _preferences;

  @override
  Future<PetFilter> loadFilter() async {
    final stored = await _preferences.getString(_filterKey);
    for (final filter in PetFilter.values) {
      if (filter.name == stored) return filter;
    }
    return PetFilter.all;
  }

  @override
  Future<void> saveFilter(PetFilter filter) =>
      _preferences.setString(_filterKey, filter.name);
}
