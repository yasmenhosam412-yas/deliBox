import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../features/home/data/models/service_model.dart';
import '../../features/product/data/models/product_item_model.dart';
import '../../features/address/data/models/city_model.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: "https://enable-overtly-dorsal.ngrok-free.dev/api/v1/client/")
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  // ==================== 1. City & Regions ====================
  @GET('/city')
  Future<dynamic> getClientCity();

  @GET('/cities/{cityId}/regions')
  Future<dynamic> getRegionsByCity(
      @Path('cityId') int cityId,
      );

  // ==================== 2. Services & Stores ====================
  @GET('services')
  Future<List<ServiceModel>> fetchServices();

  @GET('services/{serviceId}/stores')
  Future<dynamic> getStoresByService(
      @Path('serviceId') String serviceId,
      );

  @GET('services/{serviceId}/stores/{storeId}')
  Future<dynamic> getStoresCategory(
      @Path('serviceId') String serviceId,
      @Path('storeId') String storeId,
      );

  @GET('services/{serviceId}/stores/{storeId}/products')
  Future<List<ProductItemModel>> getProductsByServiceAndStore(
      @Path('serviceId') String serviceId,
      @Path('storeId') String storeId,
      );

  @GET('services/{serviceId}/stores/{storeId}/products/{productId}')
  Future<ProductItemModel> getProductDetails(
      @Path('serviceId') String serviceId,
      @Path('storeId') String storeId,
      @Path('productId') String productId,
      );

  // ==================== 3. Addresses ====================
  @POST('/addresses')
  Future<dynamic> addAddress(
      @Body() Map<String, dynamic> body,
      );

  @GET('/addresses')
  Future<dynamic> getAddresses();

  @GET('/addresses/{addressId}')
  Future<dynamic> editAddress(
      @Path('addressId') int addressId,
      );

  @PUT('/addresses/{addressId}')
  Future<dynamic> updateAddress(
      @Path('addressId') int addressId,
      @Body() Map<String, dynamic> body,
      );

  @DELETE('/addresses/{addressId}')
  Future<dynamic> deleteAddress(
      @Path('addressId') int addressId,
      );

  // ==================== 4. Profile ====================
  @GET('/profile')
  Future<dynamic> getProfile();

  @PUT('/profile')
  Future<dynamic> updateProfile(
      @Body() Map<String, dynamic> body,
      );

  // ==================== 5. Notifications ====================
  @GET('/notifications')
  Future<dynamic> getNotifications();

  @PATCH('/notifications/{notificationId}/read')
  Future<dynamic> markNotificationAsRead(
      @Path('notificationId') int notificationId,
      );

  // ==================== 6. Cart & Orders ====================
  @POST('/cart/items')
  Future<dynamic> addToCart({
    @Body() required Map<String, dynamic> body,
  });

  @DELETE('/cart/items/{itemId}')
  Future<dynamic> removeCartItem(
      @Path('itemId') String itemId,
      );

  @DELETE('/cart')
  Future<dynamic> clearCart();
}