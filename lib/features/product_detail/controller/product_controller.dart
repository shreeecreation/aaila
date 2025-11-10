import 'package:aaila/core/services/product_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final productServiceProvider = Provider((ref) => ProductService());

final productByCategoryProvider = FutureProvider.family((
  ref,
  String categoryId,
) async {
  final service = ref.read(productServiceProvider);
  return await service.getProductsByCategory(categoryId);
});
