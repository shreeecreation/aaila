import 'package:aaila/core/services/category_service.dart';
import 'package:aaila/core/services/product_service.dart';
import 'package:aaila/features/category/controller/category_controller.dart';
import 'package:aaila/features/product_detail/controller/product_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// HomeControllerProvider
final homeControllerProvider = Provider((ref) {
  return HomeController(
    categoryService: ref.read(categoryServiceProvider),
    productService: ref.read(productServiceProvider),
  );
});

// Async State for HomeScreen (Categories + Featured Products)
// final homeDataProvider = FutureProvider<HomeData>((ref) async {
//   final controller = ref.read(homeControllerProvider);
//   // return await controller.loadHomeData();
// });

class HomeController {
  final CategoryService categoryService;
  final ProductService productService;

  HomeController({required this.categoryService, required this.productService});

  // Future<HomeData> loadHomeData() async {
  //   final categories = await categoryService.getCategories();
  //   final featured = await productService.getFeaturedProducts();
  //   return HomeData(categories: categories, featuredProducts: featured);
  // }
}

// class HomeData {
//   final List<CategoryModel> categories;
//   final List<ProductModel> featuredProducts;

//   HomeData({required this.categories, required this.featuredProducts});
// }
