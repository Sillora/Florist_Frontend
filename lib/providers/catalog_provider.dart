import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/catalog.dart';
import '../data/services/catalog_service.dart';

class CatalogProvider extends ChangeNotifier {
  final _s = CatalogService();
  List<CategoryModel> categories = [];
  List<ProductModel> products = [];
  Set<String> favorites = {};
  bool loading = false;
  String filter = 'all', sort = 'pop', query = '';

  Future<void> loadFavorites() async {
    final sp = await SharedPreferences.getInstance();
    favorites = (sp.getStringList('favs') ?? []).toSet();
    notifyListeners();
  }
  Future<void> toggleFav(String id) async {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList('favs', favorites.toList());
    notifyListeners();
  }

  Future<void> fetch() async {
    loading = true; notifyListeners();
    try {
      categories = await _s.categories();
      products = await _s.products(q: query, category: filter == 'fav' ? null : filter, sort: sort);
    } catch (_) {}
    loading = false; notifyListeners();
  }

  List<ProductModel> get visible {
    var list = filter == 'fav' ? products.where((p) => favorites.contains(p.id)).toList() : products;
    return list;
  }
  List<ProductModel> get bestSellers {
    final l = [...products]..sort((a, b) => b.soldCount.compareTo(a.soldCount));
    return l.take(6).toList();
  }
  void setFilter(String f) { filter = f; fetch(); }
  void setSort(String s) { sort = s; fetch(); }
  void setQuery(String q) { query = q; fetch(); }
}