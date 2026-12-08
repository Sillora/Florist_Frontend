import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../models/catalog.dart';

class CatalogService {
  final _api = ApiClient.instance;
  Future<List<CategoryModel>> categories() async {
    final r = await _api.get(Api.categories);
    return (r['data'] as List).map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }
  Future<List<ProductModel>> products({String? q, String? category, String sort = 'pop', int limit = 60}) async {
    final r = await _api.get(Api.products, query: {
      if (q != null && q.isNotEmpty) 'q': q,
      if (category != null && category != 'all') 'category': category,
      'sort': sort, 'limit': limit,
    });
    final d = r['data'];
    final list = d is Map ? d['products'] as List : d as List;
    return list.map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }
  Future<ProductModel> detail(String id) async =>
      ProductModel.fromJson(Map<String, dynamic>.from((await _api.get(Api.product(id)))['data']));
}