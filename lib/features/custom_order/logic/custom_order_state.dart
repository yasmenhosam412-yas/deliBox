abstract class CustomOrderState {}
class CustomOrderInitial extends CustomOrderState {}
class CustomOrderImagePicked extends CustomOrderState {}
class CustomOrderPaymentChanged extends CustomOrderState {}
class CustomOrderLoading extends CustomOrderState {}
class CustomOrderSuccess extends CustomOrderState {
  final int? orderId;
  CustomOrderSuccess({this.orderId});
}
class CustomOrderError extends CustomOrderState {
  final String message;
  CustomOrderError(this.message);
}
