import 'package:flutter/foundation.dart';

import 'api_service.dart';

/// Represents a Product & Services category from the Laravel API.
class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['category_name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {'name': name};
}

/// Represents a Product or Service item from the Laravel API.
class ProductItem {
  const ProductItem({
    required this.id,
    required this.name,
    this.sku = '',
    this.categoryId,
    this.category,
    this.imagePath,
    this.salesPrice,
    this.incomeAccount,
    this.purchaseCost,
    this.expenseAccount,
  });

  final String id;
  final String name;
  final String sku;
  final String? categoryId;
  final String? category;
  final String? imagePath;
  final double? salesPrice;
  final String? incomeAccount;
  final double? purchaseCost;
  final String? expenseAccount;

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    final rawSales = json['sales_price'] ?? json['salesPrice'];
    final salesPrice = rawSales is num
        ? rawSales.toDouble()
        : double.tryParse(rawSales?.toString() ?? '');

    final rawCost =
        json['purchase_cost'] ?? json['purchaseCost'] ?? json['purchase_price'];
    final purchaseCost = rawCost is num
        ? rawCost.toDouble()
        : double.tryParse(rawCost?.toString() ?? '');

    final rawCategory = json['category'];
    final categoryName = rawCategory is Map<String, dynamic>
        ? rawCategory['name']?.toString()
        : (json['category_name'] ?? rawCategory)?.toString();
    final categoryId = (json['category_id'] ??
            (rawCategory is Map<String, dynamic> ? rawCategory['id'] : null))
        ?.toString();

    return ProductItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      sku: (json['sku'] ?? '').toString(),
      categoryId: categoryId,
      category: categoryName,
      imagePath: (json['image_path'] ?? json['imagePath'])?.toString(),
      salesPrice: salesPrice,
      incomeAccount:
          (json['income_account'] ?? json['incomeAccount'])?.toString(),
      purchaseCost: purchaseCost,
      expenseAccount:
          (json['expense_account'] ?? json['expenseAccount'])?.toString(),
    );
  }

  Map<String, dynamic> toJson({String? resolvedCategoryId}) {
    final effectiveCategoryId = categoryId ?? resolvedCategoryId;
    return {
      'name': name.trim(),
      'type': 'product',
      if (sku.isNotEmpty) 'sku': sku.trim(),
      if (effectiveCategoryId != null && effectiveCategoryId.isNotEmpty)
        'category_id': effectiveCategoryId,
      if (category != null) 'category': category,
      if (imagePath != null) 'image_path': imagePath,
      if (salesPrice != null) 'sales_price': salesPrice,
      if (incomeAccount != null) 'income_account': incomeAccount,
      if (purchaseCost != null) 'purchase_cost': purchaseCost,
      if (purchaseCost != null) 'purchase_price': purchaseCost,
      if (expenseAccount != null) 'expense_account': expenseAccount,
    };
  }
}

/// Manages Product Categories and Products & Services via Laravel REST API.
class ProductService extends ChangeNotifier {
  ProductService._internal();

  static final ProductService instance = ProductService._internal();

  final List<ProductCategory> _categories = [];
  final List<ProductItem> _products = [];

  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  List<ProductCategory> get categories => List.unmodifiable(_categories);
  List<ProductItem> get products => List.unmodifiable(_products);

  String? _findCategoryIdByName(String? categoryName) {
    if (categoryName == null) return null;
    for (final cat in _categories) {
      if (cat.name == categoryName) return cat.id;
    }
    return null;
  }

  /// Loads categories (`GET /product-categories`) and products (`GET /products-services`).
  Future<void> ensureLoaded({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !forceRefresh) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        ApiService.get('/product-categories'),
        ApiService.get('/products-services'),
      ]);

      final loadedCategories = ApiService.extractList(results[0])
          .map(ProductCategory.fromJson)
          .where((c) => c.id.isNotEmpty)
          .toList();

      final loadedProducts = ApiService.extractList(results[1])
          .map(ProductItem.fromJson)
          .where((p) => p.id.isNotEmpty)
          .toList();

      _categories
        ..clear()
        ..addAll(loadedCategories);
      _products
        ..clear()
        ..addAll(loadedProducts);
      _hasLoaded = true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Creates a category via `POST /product-categories` and refreshes.
  Future<ProductCategory> addCategory(String name) async {
    final response =
        await ApiService.post('/product-categories', {'name': name.trim()});
    final map = ApiService.extractMap(response);
    final created = map.isNotEmpty
        ? ProductCategory.fromJson(map)
        : ProductCategory(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: name.trim(),
          );
    await ensureLoaded(forceRefresh: true);
    return created;
  }

  /// Updates a category via `PUT /product-categories/{id}` and refreshes.
  Future<ProductCategory> updateCategory(
    ProductCategory existing,
    String newName,
  ) async {
    final response = await ApiService.put(
      '/product-categories/${existing.id}',
      {'name': newName.trim()},
    );
    final map = ApiService.extractMap(response);
    final updated = map.isNotEmpty
        ? ProductCategory.fromJson(map)
        : ProductCategory(id: existing.id, name: newName.trim());
    await ensureLoaded(forceRefresh: true);
    return updated;
  }

  /// Deletes a category via `DELETE /product-categories/{id}` and refreshes.
  Future<void> deleteCategory(String id) async {
    await ApiService.delete('/product-categories/$id');
    await ensureLoaded(forceRefresh: true);
  }

  /// Generates a unique SKU via `POST /products-services/generate-sku`.
  Future<String> generateSku() async {
    final response =
        await ApiService.post('/products-services/generate-sku', {});
    final map = ApiService.extractMap(response);
    final sku = map['sku'] ?? response['sku'];
    if (sku == null || sku.toString().isEmpty) {
      throw Exception('Unable to generate SKU.');
    }
    return sku.toString();
  }

  /// Creates a product/service via `POST /products-services` and refreshes.
  Future<ProductItem> addProduct(ProductItem item) async {
    final resolvedCategoryId = _findCategoryIdByName(item.category);
    final response = await ApiService.post(
      '/products-services',
      item.toJson(resolvedCategoryId: resolvedCategoryId),
    );
    final map = ApiService.extractMap(response);
    final created = map.isNotEmpty ? ProductItem.fromJson(map) : item;
    await ensureLoaded(forceRefresh: true);
    return created;
  }

  /// Updates a product/service via `PUT /products-services/{id}` and refreshes.
  Future<ProductItem> updateProduct(ProductItem item) async {
    final resolvedCategoryId = _findCategoryIdByName(item.category);
    final response = await ApiService.put(
      '/products-services/${item.id}',
      item.toJson(resolvedCategoryId: resolvedCategoryId),
    );
    final map = ApiService.extractMap(response);
    final updated = map.isNotEmpty ? ProductItem.fromJson(map) : item;
    await ensureLoaded(forceRefresh: true);
    return updated;
  }

  /// Deletes a product/service via `DELETE /products-services/{id}` and refreshes.
  Future<void> deleteProduct(String id) async {
    await ApiService.delete('/products-services/$id');
    await ensureLoaded(forceRefresh: true);
  }
}
