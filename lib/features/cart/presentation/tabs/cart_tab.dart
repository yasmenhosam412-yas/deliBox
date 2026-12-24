import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../core/utils/payment_config.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../address/logic/address_cubit.dart';
import '../../models/cart_response_model.dart';
import '../../widgets/cart_payment_section.dart';
import '../../logic/cart_cubit.dart';
import '../../logic/cart_state.dart';
import '../../widgets/cart_header.dart';
import '../../widgets/cart_products.dart';
import '../../widgets/cart_store_card.dart';
import '../../widgets/cart_summary_section.dart';
import '../../widgets/checkout_address_sheet.dart';

class CartTab extends StatefulWidget {
  const CartTab({super.key});

  @override
  State<CartTab> createState() => _CartTabState();
}

class _CartTabState extends State<CartTab> {
  String _paymentMethod = PaymentConfig.cash;
  File? _transferReceipt;

  bool get _isWallet => _paymentMethod == PaymentConfig.wallet;

  @override
  void initState() {
    super.initState();
    // Always show fresh data when the tab is opened. If a cart is already
    // in memory it stays on screen while this refreshes in the background.
    context.read<CartCubit>().fetchCart();
    context.read<CartCubit>().fetchPaymentDestinations();
  }

  Future<void> _onCheckout(BuildContext context) async {
    final cartCubit = context.read<CartCubit>();
    if (_isWallet) {
      if (cartCubit.destinationsLoading) {
        UiUtils.showSnackBarWarning(
          context,
          "جاري تحميل أرقام التحويل، حاول بعد لحظات",
        );
        return;
      }
      if (cartCubit.selectedDestination == null) {
        UiUtils.showSnackBarWarning(context, "من فضلك اختر رقم التحويل أولاً");
        return;
      }
      if (_transferReceipt == null) {
        UiUtils.showSnackBarWarning(context, "من فضلك ارفع صورة التحويل أولاً");
        return;
      }
    }

    // Show the saved addresses; tapping one places the order with it.
    final address = await showCheckoutAddressSheet(
      context,
      onAddAddress: () => Navigator.pushNamed(
        context,
        Routes.address,
        arguments: {'cubit': context.read<AddressCubit>()},
      ),
    );
    if (address == null || !context.mounted) return;

    final addressId = address.id;
    if (addressId == null) {
      UiUtils.showSnackBarError(context, "تعذر استخدام هذا العنوان");
      return;
    }

    context.read<AddressCubit>().selectActiveAddress(address);
    context.read<CartCubit>().checkout(
      addressId: addressId,
      paymentMethod: _paymentMethod,
      transferReceipt: _isWallet ? _transferReceipt : null,
      paymentDestinationId: _isWallet
          ? cartCubit.selectedDestination?.id
          : null,
    );
  }

  Future<void> _confirmClear() async {
    final cubit = context.read<CartCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            "إفراغ السلة",
            style: getBoldStyle(fontSize: 18, color: ColorManager.gradientDark),
          ),
          content: Text(
            "هل تريد حذف جميع المنتجات من السلة؟",
            style: getRegularStyle(fontSize: 14, color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                "إلغاء",
                style: getBoldStyle(fontSize: 14, color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                "حذف الكل",
                style: getBoldStyle(fontSize: 14, color: ColorManager.error),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) cubit.clearCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: BlocConsumer<CartCubit, CartState>(
          listenWhen: (previous, current) =>
              current is CartCheckoutSuccess ||
              (current is CartSuccess && current.errorMessage != null),
          listener: (context, state) {
            if (state is CartCheckoutSuccess) {
              // Order placed: start the next one from a clean payment form.
              setState(() {
                _paymentMethod = PaymentConfig.cash;
                _transferReceipt = null;
              });
              final orderLabel = state.orderId != null
                  ? " رقم #${state.orderId}"
                  : "";
              UiUtils.showSnackBar(
                context,
                state.message.isNotEmpty
                    ? state.message
                    : "تم إرسال طلبك بنجاح$orderLabel",
                kind: SnackKind.success,
                actionLabel: "تتبع الطلب",
                onAction: () {
                  final order = state.order;
                  final orderId = order?.id ?? state.orderId;
                  if (order != null && order.id > 0) {
                    Navigator.pushNamed(
                      context,
                      Routes.orderTracking,
                      arguments: order,
                    );
                    return;
                  }
                  if (orderId != null && orderId > 0) {
                    Navigator.pushNamed(
                      context,
                      Routes.orderTracking,
                      arguments: orderId,
                    );
                    return;
                  }
                  Navigator.pushNamed(context, Routes.orders);
                },
              );
            } else if (state is CartSuccess && state.errorMessage != null) {
              UiUtils.showSnackBar(
                context,
                state.errorMessage!,
                kind: SnackKind.error,
                actionLabel: "تحديث",
                onAction: () =>
                    context.read<CartCubit>().fetchCart(silent: true),
              );
            }
          },
          builder: (context, state) {
            if (state is CartLoading || state is CartInitial) {
              return const InfoListSkeleton();
            }

            if (state is CartError) {
              return CustomErrorWidget(
                title: state.isNetworkError
                    ? 'لا يوجد اتصال بالإنترنت'
                    : 'تعذر تحميل السلة',
                message: state.message,
                icon: state.isNetworkError
                    ? Icons.wifi_off_rounded
                    : Icons.error_outline_rounded,
                onRetry: () => context.read<CartCubit>().fetchCart(),
              );
            }

            if (state is CartSuccess) {
              final cartData = state.cartModel.data;

              if (cartData == null || cartData.items.isEmpty) {
                return _buildMessage(
                  icon: Icons.shopping_cart_outlined,
                  title: "السلة فارغة حالياً",
                  subtitle: "أضف منتجات من المتاجر لتظهر هنا",
                  onRefresh: () =>
                      context.read<CartCubit>().fetchCart(silent: true),
                );
              }

              return _buildCart(context, state);
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildCart(BuildContext context, CartSuccess state) {
    final cartData = state.cartModel.data!;
    final isUpdating = state.isUpdating;

    return Column(
      children: [
        SizedBox(
          height: 3.h,
          child: isUpdating
              ? const LinearProgressIndicator(
                  color: ColorManager.gradientDark,
                  backgroundColor: Colors.transparent,
                )
              : null,
        ),
        Expanded(
          child: RefreshIndicator(
            color: ColorManager.gradientDark,
            onRefresh: () => context.read<CartCubit>().fetchCart(silent: true),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Column(
                children: [
                  CartHeader(
                    itemCount: cartData.items.length,
                    onClear: _confirmClear,
                  ),
                  SizedBox(height: 12.h),
                  CartStoreCard(store: cartData.store),
                  SizedBox(height: 16.h),
                  // Buttons stay active: changes are applied instantly and
                  // synced with the server in the background.
                  CartProductsList(items: cartData.items),
                  SizedBox(height: 16.h),
                  CartSummarySection(
                    items: cartData.items,
                    deliveryFee: cartData.deliveryFee,
                  ),
                  SizedBox(height: 16.h),
                  CartPaymentSection(
                    method: _paymentMethod,
                    onMethodChanged: (method) {
                      setState(() => _paymentMethod = method);
                      if (method == PaymentConfig.wallet) {
                        context.read<CartCubit>().ensureDestinationSelected();
                      }
                    },
                    receipt: _transferReceipt,
                    onReceiptChanged: (file) =>
                        setState(() => _transferReceipt = file),
                    totalAmount: roundMoney(
                      CartSummarySection.subTotalOf(cartData.items) +
                          (cartData.deliveryFee ?? 0),
                    ),
                    destinations: context.read<CartCubit>().paymentDestinations,
                    selectedDestinationId:
                        context.read<CartCubit>().selectedDestinationId,
                    onDestinationSelected: context
                        .read<CartCubit>()
                        .selectPaymentDestination,
                    destinationsLoading:
                        context.read<CartCubit>().destinationsLoading,
                    destinationsError:
                        context.read<CartCubit>().destinationsError,
                    onRetryDestinations: context
                        .read<CartCubit>()
                        .fetchPaymentDestinations,
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 95.h),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            height: 54.h,
            child: ElevatedButton(
              onPressed: isUpdating ? null : () => _onCheckout(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorManager.gradientDark,
                disabledBackgroundColor: ColorManager.gradientDark.withValues(
                  alpha: 0.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                textDirection: TextDirection.rtl,
                children: [
                  const Icon(Icons.shopping_bag_rounded, color: Colors.white),
                  SizedBox(width: 7.w),
                  Text(
                    "تأكيد الطلب والدفع  ←",
                    style: getBoldStyle(fontSize: 16, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    String? subtitle,
    Future<void> Function()? onRefresh,
  }) {
    final content = Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72.sp, color: Colors.grey.shade400),
            SizedBox(height: 16.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: getBoldStyle(fontSize: 16, color: Colors.grey.shade700),
            ),
            if (subtitle != null) ...[
              SizedBox(height: 6.h),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: getRegularStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );

    if (onRefresh == null) return content;

    return RefreshIndicator(
      color: ColorManager.gradientDark,
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(height: constraints.maxHeight, child: content),
        ),
      ),
    );
  }
}
