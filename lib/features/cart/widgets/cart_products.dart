import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../logic/cart_cubit.dart';
import '../models/cart_response_model.dart';

class CartProductsList extends StatelessWidget {
  final List<CartItemModel> items;

  const CartProductsList({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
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
              Text("المنتجات المطلوبة", style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark)),
              Text("عنصر (${items.length})", style: getRegularStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          SizedBox(height: 16.h),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) => Divider(height: 24.h),
            itemBuilder: (context, index) {
              final item = items[index];
              final product = item.product;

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
                          child: product?.imageUrl != null && product!.imageUrl!.isNotEmpty
                              ? Image.network(product.imageUrl!, fit: BoxFit.cover)
                              : const Icon(Icons.local_drink_rounded, color: ColorManager.gradientLight),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          textDirection: TextDirection.rtl,
                          children: [
                            Text(product?.name ?? '', style: getBoldStyle(fontSize: 15, color: ColorManager.gradientDark)),
                            SizedBox(height: 4.h),
                            Text("${product?.unitPrice ?? '0'} ج.م للواحدة", style: getRegularStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          children: [
                            // زر زيادة الكمية
                            GestureDetector(
                              onTap: () {
                                context.read<CartCubit>().addProductToCart(
                                  productId: product?.id ?? 0,
                                  quantity: item.quantity + 1,
                                  notes: item.notes,
                                  options: item.optionsJson,
                                );
                              },
                              child: const Icon(Icons.add_circle_rounded, color: ColorManager.gradientDark),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8.w),
                              child: Text("${item.quantity}", style: getBoldStyle(fontSize: 14, color: Colors.black)),
                            ),
                            // زر نقصان الكمية أو الحذف
                            GestureDetector(
                              onTap: () {
                                if (item.quantity > 1) {
                                  context.read<CartCubit>().addProductToCart(
                                    productId: product?.id ?? 0,
                                    quantity: item.quantity - 1,
                                    notes: item.notes,
                                    options: item.optionsJson,
                                  );
                                } else {
                                  context.read<CartCubit>().removeCartItem(item.id.toString());
                                }
                              },
                              child: const Icon(Icons.remove_circle_rounded, color: Colors.grey),
                            ),
                          ],
                        ),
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
                          const Icon(Icons.note_alt_outlined, color: Colors.amber, size: 16),
                          SizedBox(width: 6.w),
                          Text("ملاحظة: ${item.notes}", style: getRegularStyle(fontSize: 12, color: Colors.black87)),
                        ],
                      ),
                    ),
                  ],

                  if (item.optionsJson.isNotEmpty) ...[
                    SizedBox(height: 6.h),
                    ...item.optionsJson.map((option) {
                      final optionName = option['name'] ?? '';
                      final values = option['values'] as List? ?? [];
                      return Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Text(
                          "$optionName: ${values.map((v) => v['name']).join(', ')}",
                          style: getRegularStyle(fontSize: 11, color: Colors.blueGrey),
                        ),
                      );
                    }),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}