class CategoryModel {
  final String id, slug, name;
  final int count;
  CategoryModel({required this.id, required this.slug, required this.name, this.count = 0});
  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
      id: j['id'].toString(), slug: j['slug'] ?? '', name: j['name'] ?? '',
      count: j['_count']?['products'] ?? 0);
}

class VariantModel {
  final String id, name;
  final int priceDelta;
  final int? stock;
  VariantModel({required this.id, required this.name, required this.priceDelta, this.stock});
  factory VariantModel.fromJson(Map<String, dynamic> j) => VariantModel(
      id: j['id'].toString(), name: j['name'] ?? '',
      priceDelta: j['price_delta'] ?? 0, stock: j['stock']);
}

class ProductModel {
  final String id, name, sku;
  final String? description, icon, imageUrl, storeId, categoryId;
  final String categorySlug, categoryName;
  final int basePrice, soldCount, ratingCount;
  final double ratingAvg;
  final bool isActive;
  final List<VariantModel> variants;

  ProductModel({required this.id, required this.name, required this.sku,
    this.description, this.icon, this.imageUrl, this.storeId, this.categoryId,
    this.categorySlug = '', this.categoryName = '', required this.basePrice,
    this.soldCount = 0, this.ratingCount = 0, this.ratingAvg = 0, this.isActive = true,
    this.variants = const []});

  int get stock => variants.isEmpty ? 0 : (variants.first.stock ?? 0);

  factory ProductModel.fromJson(Map<String, dynamic> j) => ProductModel(
      id: j['id'].toString(), name: j['name'] ?? '', sku: j['sku'] ?? '',
      description: j['description'], icon: j['icon'], imageUrl: j['image_url'],
      storeId: j['store_id']?.toString(), categoryId: j['category_id']?.toString(),
      categorySlug: j['category']?['slug'] ?? '', categoryName: j['category']?['name'] ?? '',
      basePrice: j['base_price'] ?? 0, soldCount: j['sold_count'] ?? 0,
      ratingCount: j['rating_count'] ?? 0, ratingAvg: (j['rating_avg'] ?? 0).toDouble(),
      isActive: j['is_active'] ?? true,
      variants: (j['variants'] as List? ?? [])
          .map((e) => VariantModel.fromJson(Map<String, dynamic>.from(e))).toList());
}