import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../features/cart/models/cart_response_model.dart';
import '../../features/product/data/models/product_item_model.dart';
import '../../features/store/models/store_response_model.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: "https://api.deilbox.cloud/api/v1/client")
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  // --- المدن والمناطق ---
  @GET('/city')
  Future<dynamic> getClientCity();

  @GET('/cities/{cityId}/regions')
  Future<dynamic> getRegionsByCity(@Path('cityId') int cityId);

  // --- الخدمات والمتاجر ---
  @GET('/services')
  Future<dynamic> fetchServices(); // 👈 تعديل لتجنب إيرور الـ Cast المباشر

  @GET('/services/{serviceId}/stores')
  Future<dynamic> getStoresByService(
    @Path('serviceId') serviceId, {
    @Query('page') int page = 1,
  });

  @GET('/services/{serviceId}/stores/{storeId}')
  Future<StoreResponseModel> getStoresCategory(
    @Path('serviceId') String serviceId,
    @Path('storeId') String storeId,
  );

  @GET('/services/{serviceId}/stores/{storeId}/products')
  Future<dynamic> getProductsByServiceAndStore(
    @Path('serviceId') String serviceId,
    @Path('storeId') String storeId,
  );

  /// Products of one store category:
  /// GET /services/{serviceId}/stores/{storeId}/categories/{categoryId}/products
  @GET(
    '/services/{serviceId}/stores/{storeId}/categories/{categoryId}/products',
  )
  Future<dynamic> getProductsByStoreCategory(
    @Path('serviceId') String serviceId,
    @Path('storeId') String storeId,
    @Path('categoryId') String categoryId, {
    @Query('page') int page = 1,
  });

  @GET('/services/{serviceId}/stores/{storeId}/products/{productId}')
  Future<ProductItemModel> getProductDetails(
    @Path('serviceId') String serviceId,
    @Path('storeId') String storeId,
    @Path('productId') String productId,
  );
  // --- العناوين ---
  @POST('/addresses')
  Future<dynamic> addAddress(@Body() Map<String, dynamic> body);

  @GET('/addresses')
  Future<dynamic> getAddresses();

  @GET('/addresses/{addressId}')
  Future<dynamic> editAddress(@Path('addressId') int addressId);

  @PUT('/addresses/{addressId}')
  Future<dynamic> updateAddress(
    @Path('addressId') int addressId,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/addresses/{addressId}')
  Future<dynamic> deleteAddress(@Path('addressId') int addressId);

  // --- الملف الشخصي والإشعارات ---
  @GET('/profile')
  Future<dynamic> getProfile();

  @PUT('/profile')
  Future<dynamic> updateProfile(@Body() Map<String, dynamic> body);

  @GET('/notifications')
  Future<dynamic> getNotifications();

  @PATCH('/notifications/{notificationId}/read')
  Future<dynamic> markNotificationAsRead(
    @Path('notificationId') int notificationId,
  );

  // --- السلة (Cart) ---
  @GET('/cart')
  Future<CartResponseModel> getCart();

  @POST('/cart/items')
  Future<CartResponseModel> addToCart({
    @Body() required Map<String, dynamic> body,
  });

  @DELETE('/cart/items/{itemId}')
  Future<CartResponseModel> removeCartItem(@Path('itemId') String itemId);

  @DELETE('/cart')
  Future<CartResponseModel> clearCart();

  // --- الطلبات وتأكيد الدفع (Orders & Checkout) ---
  @GET('/orders')
  Future<dynamic> getOrders({@Query('page') int page = 1});

  @POST('/orders')
  Future<dynamic> createOrder({@Body() required Map<String, dynamic> body});

  // --- الطلبات الخاصة (Custom Orders) ---
  @POST('/custom-orders/uploads')
  Future<dynamic> createUploadUrl();

  @POST('/custom-orders')
  Future<dynamic> createCustomOrder({
    @Body() required Map<String, dynamic> body,
  });

  // --- التقييمات (Ratings) ---
  @POST('/orders/{orderId}/ratings/store')
  Future<dynamic> rateStore(
    @Path('orderId') int orderId,
    @Body() Map<String, dynamic> body,
  );

  @POST('/orders/{orderId}/ratings/driver')
  Future<dynamic> rateDriver(
    @Path('orderId') int orderId,
    @Body() Map<String, dynamic> body,
  );

  @GET('/services/{serviceId}/stores/{storeId}/products/search')
  Future<dynamic> searchProducts(
    @Path('serviceId') String serviceId,
    @Path('storeId') String storeId, {
    @Query('query') required String query,
    @Query('page') int page = 1,
    @Query('per_page') int perPage = 15,
  });
}
