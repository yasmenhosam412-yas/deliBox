abstract class CustomOrderState {}
class CustomOrderInitial extends CustomOrderState {}
class CustomOrderImagePicked extends CustomOrderState {}
class CustomOrderPaymentChanged extends CustomOrderState {}
class CustomOrderLoading extends CustomOrderState {}
class CustomOrderSuccess extends CustomOrderState {
  final int? orderId;
  final String message;
  CustomOrderSuccess({this.orderId, this.message = ''});
}
class CustomOrderError extends CustomOrderState {
  final String message;
  CustomOrderError(this.message);
}
