import 'auth_service.dart';
import 'local_storage.dart';

/// Favourites of the logged-in user. We save the anime ID (not the name):
/// the ID never changes, it is unique, and it is what the API accepts in
/// filter[id]=1,5,11. A name can change, be translated, or be duplicated.
class FavouritesService {
  FavouritesService._();

  // One list per user: log in with another account -> a different list.
  static String get _key => 'favs_${AuthService.currentUser ?? 'guest'}';

  static Set<String> getIds() =>
      (LocalStorage.prefs.getStringList(_key) ?? <String>[]).toSet();

  /// Adds the id if it is missing, removes it if it is there.
  /// Returns the new set of ids.
  static Future<Set<String>> toggle(String id) async {
    final ids = getIds();
    if (!ids.remove(id)) ids.add(id);
    await LocalStorage.prefs.setStringList(_key, ids.toList());
    return ids;
  }
}
