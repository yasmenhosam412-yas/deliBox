import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../logic/cart_cubit.dart';
import '../models/cart_response_model.dart';

class CartProductsList extends StatelessWidget {
  final List<CartItemModel> items;

  /// Disables the quantity / delete buttons while a request is running.
  final bool enabled;

  const CartProductsList({super.key, required this.items, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        textDirection: TextDirection.rtl,
        children: [
          Row(
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "المنتجات المطلوبة",
                style: getBoldStyle(
                  fontSize: 16,
                  color: ColorManager.gradientDark,
                ),
              ),
              Text(
                "عنصر (${items.length})",
                style: getRegularStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          // A plain Column: the page already scrolls, and a shrink-wrapped
          // ListView would measure every row twice.
          for (int i = 0; i < items.length; i++) ...[
            if (i != 0) Divider(height: 24.h),
            _CartItemTile(
              key: ValueKey(items[i].id),
              item: items[i],
              enabled: enabled,
            ),
          ],
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartItemModel item;
  final bool enabled;

  const _CartItemTile({super.key, required this.item, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CartCubit>();
    final product = item.product;
    final imageUrl = product?.imageUrl;
    final options = item.displayOptions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          textDirection: TextDirection.rtl,
          children: [
            Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        cacheWidth: 180,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.grey,
                        ),
                      )
                    : const Icon(
                        Icons.shopping_basket_rounded,
                        color: ColorManager.gradientLight,
                      ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                textDirection: TextDirection.rtl,
                children: [
                  Text(
                    product?.name ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: getBoldStyle(
                      fontSize: 15,
                      color: ColorManager.gradientDark,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "${item.unitPrice.toStringAsFixed(2)} ج.م للواحدة",
                    style: getRegularStyle(fontSize: 12, color: Colors.grey),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "${item.lineTotal.toStringAsFixed(2)} ج.م",
                    style: getBoldStyle(
                      fontSize: 13,
                      color: ColorManager.primaryGreen,
                    ),
                  ),
                ],
              ),
            ),
            _QuantityStepper(
              quantity: item.quantity,
              enabled: enabled,
              onIncrement: () =>
                  cubit.updateItemQuantity(item, item.quantity + 1),
              onDecrement: () =>
                  cubit.updateItemQuantity(item, item.quantity - 1),
            ),
          ],
        ),
        if (item.notes.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                const Icon(
                  Icons.note_alt_outlined,
                  color: Colors.amber,
                  size: 16,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    "ملاحظة: ${item.notes}",
                    style: getRegularStyle(fontSize: 12, color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (options.isNotEmpty) ...[
          SizedBox(height: 6.h),
          ...options.map(
            (option) => Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                option.key.isEmpty
                    ? option.value.join(', ')
                    : "${option.key}: ${option.value.join(', ')}",
                style: getRegularStyle(fontSize: 11, color: Colors.blueGrey),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final bool enabled;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _QuantityStepper({
    required this.quantity,
    required this.enabled,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = enabled ? ColorManager.gradientDark : Colors.grey;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkResponse(
            onTap: enabled ? onIncrement : null,
            radius: 20.r,
            child: Icon(Icons.add_circle_rounded, color: activeColor),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Text(
              "$quantity",
              style: getBoldStyle(fontSize: 14, color: Colors.black),
            ),
          ),
          InkResponse(
            onTap: enabled ? onDecrement : null,
            radius: 20.r,
            child: Icon(
              // At quantity 1 the minus button removes the item.
              quantity > 1 ? Icons.remove_circle_rounded : Icons.delete_rounded,
              color: quantity > 1
                  ? (enabled ? Colors.grey : Colors.grey.shade300)
                  : (enabled ? ColorManager.error : Colors.grey.shade300),
            ),
          ),
        ],
      ),
    );
  }
}
