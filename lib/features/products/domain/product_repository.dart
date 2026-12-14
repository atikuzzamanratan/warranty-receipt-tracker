import 'attachment.dart';
import 'category.dart';
import 'product.dart';

enum ProductSort { updatedAtDesc, nameAsc, purchaseDateDesc, expiryDateAsc }

/// Local persistence for products, categories and attachment metadata.
abstract class ProductRepository {
  Future<List<ProductCategory>> listCategories();

  Future<Product> createProduct(NewProduct input);

  Future<Product?> getProduct(String id, {bool includeAttachments = true});

  Future<List<Product>> listProducts({
    ProductSort sort = ProductSort.updatedAtDesc,
    String? categoryId,
    String? searchQuery,
    bool includeAttachments = false,
  });

  Future<Product> updateProduct(Product product);

  /// Deletes the product and attachment rows. Returns relative paths so callers
  /// can delete app-private files (Phase 5).
  Future<List<String>> deleteProduct(String id);

  Future<Attachment> addAttachment(String productId, NewAttachment input);

  Future<List<String>> removeAttachment(String attachmentId);

  Future<List<Attachment>> listAttachments(String productId);
}
