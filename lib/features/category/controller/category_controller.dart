import 'package:aaila/core/services/category_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final categoryServiceProvider = Provider((ref) => CategoryService());

final categoriesProvider = FutureProvider((ref) async {
  final service = ref.read(categoryServiceProvider);
  return await service.getCategories();
});
