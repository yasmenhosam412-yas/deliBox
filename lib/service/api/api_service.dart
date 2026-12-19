
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../features/address/data/models/location_responses.dart';
import '../../features/cart/models/cart_response_model.dart';
import '../../features/custom_order/models/upload_url_response.dart';
import '../../features/home/data/models/services_response.dart';
import '../../features/home/data/models/stores_page.dart';
import '../../features/notifications/models/notifications_response.dart';
import '../../features/orders/models/created_order_response.dart';
import '../../features/orders/models/order_model.dart';
import '../../features/product/data/models/product_item_model.dart';
import '../../features/product/data/product_list_parser.dart';
import '../../features/store/models/best_seller_model.dart';
import '../../features/store/models/store_response_model.dart';
import 'models/message_response.dart';
import 'models/profile_response.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: "")
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  // --- Cities and Regions ---

  @GET('/city')
  Future<CityListResponse> getClientCity();

  @GET('/cities/{cityId}/regions')
  Future<RegionListResponse> getRegionsByCity(
    @Path('cityId') int cityId,
  );

  // --- Services and Stores ---

  @GET('/services')
  Future<ServicesResponse> fetchServices();

  @GET('/services/{serviceId}/stores')
  Future<StoresPage> getStoresByService(
    @Path('serviceId') serviceId, {
    @Query('page') int page = 1,
  });

  @GET('/services/{serviceId}/stores/{storeId}')
  Future<StoreResponseModel> getStoresCategory(
    @Path('serviceId') String serviceId,
    @Path('storeId') String storeId,
  );

  @GET('/services/{serviceId}/stores/{storeId}/products')
  Future<ProductsPage> getProductsByServiceAndStore(
    @Path('serviceId') String serviceId,
    @Path('storeId') String storeId,
  );

  @GET('/services/{serviceId}/stores/{storeId}/products/best-sales')
  Future<BestSalesResponse> getBestSalesProducts(
    @Path('serviceId') String serviceId,
    @Path('storeId') String storeId,
  );

  @GET(
    '/services/{serviceId}/stores/{storeId}/categories/{categoryId}/products',
  )
  Future<ProductsPage> getProductsByStoreCategory(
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

  @GET('/services/{serviceId}/stores/{storeId}/products/search')
  Future<ProductsPage> searchProducts(
    @Path('serviceId') String serviceId,
    @Path('storeId') String storeId, {
    @Query('query') required String query,
    @Query('page') int page = 1,
    @Query('per_page') int perPage = 15,
  });

  // --- Addresses ---

  @POST('/addresses')
  Future<AddressResponse> addAddress(
    @Body() Map<String, dynamic> body,
  );

  @GET('/addresses')
  Future<AddressListResponse> getAddresses();

  @GET('/addresses/{addressId}')
  Future<AddressResponse> editAddress(
    @Path('addressId') int addressId,
  );

  @PUT('/addresses/{addressId}')
  Future<AddressResponse> updateAddress(
    @Path('addressId') int addressId,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/addresses/{addressId}')
  Future<MessageResponse> deleteAddress(
    @Path('addressId') int addressId,
  );

  // --- Profile and Notifications ---

  @GET('/profile')
  Future<ProfileResponse> getProfile();

  @PUT('/profile')
  Future<ProfileResponse> updateProfile(
    @Body() Map<String, dynamic> body,
  );

  @GET('/notifications')
  Future<NotificationsResponse> getNotifications({
    @Query('page') int page = 1,
  });

  @PATCH('/notifications/{notificationId}/read')
  Future<MessageResponse> markNotificationAsRead(
    @Path('notificationId') String notificationId,
  );

  // --- Cart ---

  @GET('/cart')
  Future<CartResponseModel> getCart();

  @POST('/cart/items')
  Future<CartResponseModel> addToCart({
    @Body() required Map<String, dynamic> body,
  });

  @DELETE('/cart/items/{itemId}')
  Future<CartResponseModel> removeCartItem(
    @Path('itemId') String itemId,
  );

  @DELETE('/cart')
  Future<CartResponseModel> clearCart();

  // --- Orders and Checkout ---

  @GET('/orders')
  Future<OrdersPage> getOrders({
    @Query('page') int page = 1,
  });

  @POST('/orders')
  Future<CreatedOrderResponse> createOrder({
    @Body() required Map<String, dynamic> body,
  });

  // --- Custom Orders ---

  @POST('/custom-orders/uploads')
  Future<UploadUrlResponse> createUploadUrl();

  @POST('/custom-orders')
  Future<CreatedOrderResponse> createCustomOrder({
    @Body() required Map<String, dynamic> body,
  });

  // --- Payment Destinations ---

  @GET('/payment-destinations')
  Future<dynamic> getPaymentDestinations();

  // --- Ratings ---

  @POST('/orders/{orderId}/ratings/store')
  Future<MessageResponse> rateStore(
    @Path('orderId') int orderId,
    @Body() Map<String, dynamic> body,
  );

  @POST('/orders/{orderId}/ratings/driver')
  Future<MessageResponse> rateDriver(
    @Path('orderId') int orderId,
    @Body() Map<String, dynamic> body,
  );
}
