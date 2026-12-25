import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/shared/storage/local_repository.dart';
import 'package:trovero/shared/storage/local_storage.dart';

/// Acesso às categorias salvas.
class CategoryRepository extends LocalRepository<Category> {
  CategoryRepository([LocalStorage? storage])
    : super((storage ?? LocalStorage.instance).categories, Category.fromMap);
}
