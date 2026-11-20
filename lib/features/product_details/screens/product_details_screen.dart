import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../service/api/api_service.dart';
import '../../cart/logic/cart_cubit.dart';
import '../logic/product_details_cubit.dart';
import '../logic/product_details_state.dart';

class ProductDetailsScreen extends StatelessWidget {
  final String serviceId;
  final String storeId;
  final String productId;

  const ProductDetailsScreen({
    super.key,
    required this.serviceId,
    required this.storeId,
    required this.productId,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocProvider(
        create: (context) => ProductDetailsCubit(
          apiService: ApiService(DioClient().dio),
          serviceId: serviceId,
          storeId: storeId,
          productId: productId,
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFFFDFDFD),
          body: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
            builder: (context, state) {
              final cubit = context.read<ProductDetailsCubit>();

              if (state is ProductDetailsLoadingState ||
                  state is ProductDetailsInitial) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is ProductDetailsErrorState) {
                return SafeArea(
                  child: Column(
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: EdgeInsets.all(8.w),
                          child: const BackButton(
                            color: ColorManager.gradientDark,
                          ),
                        ),
                      ),
                      Expanded(
                        child: CustomErrorWidget(
                          message: state.message,
                          onRetry: cubit.fetchProductDetails,
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (state is ProductDetailsUpdatedState) {
                final product = state.product;
                final currentQty = state.quantity;
                final totalPrice = state.totalPrice;
                final selectedOptions = state.selectedOptions;

                return SafeArea(
                  child: Column(
                    children: [
                      // صورة المنتج من الـ API
                      Stack(
                        children: [
                          Container(
                            height: 250.h,
                            width: double.infinity,
                            color: Colors.grey[200],
                            child: product.imageUrl.isNotEmpty
                                ? Image.network(
                                    product.imageUrl,
                                    fit: BoxFit.cover,
                                    cacheWidth: 900,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.broken_image_rounded,
                                      size: 80,
                                      color: Colors.grey,
                                    ),
                                  )
                                : const Icon(
                                    Icons.image,
                                    size: 80,
                                    color: Colors.grey,
                                  ),
                          ),
                          Positioned(
                            top: 16.h,
                            right: 16.w,
                            child: CircleAvatar(
                              backgroundColor: Colors.white,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: ColorManager.gradientDark,
                                ),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // محتوى التفاصيل والأوبشنز الديناميكية
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.all(16.w),
                          physics: const BouncingScrollPhysics(),
                          children: [
                            Text(
                              product.name,
                              style: getBoldStyle(
                                fontSize: 22,
                                color: ColorManager.gradientDark,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              product.description,
                              style: getRegularStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            SizedBox(height: 20.h),

                            // رسم الأوبشنز القادمة من السيرفر بشكل ديناميكي بالكامل
                            ...product.options.map((group) {
                              bool isMultiple = group.type == 'multiple';
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        group.title,
                                        style: getBoldStyle(
                                          fontSize: 16,
                                          color: ColorManager.gradientDark,
                                        ),
                                      ),
                                      if (group.isRequired)
                                        Text(
                                          " (إجباري)",
                                          style: getRegularStyle(
                                            fontSize: 12,
                                            color: Colors.red,
                                          ),
                                        ),
                                    ],
                                  ),
                                  SizedBox(height: 10.h),
                                  Wrap(
                                    spacing: 8.w,
                                    runSpacing: 8.h,
                                    children: group.values.map((val) {
                                      final isSelected =
                                          selectedOptions[group.id]?.contains(
                                            val.id,
                                          ) ??
                                          false;
                                      return ChoiceChip(
                                        label: Text(
                                          !val.isAvailable
                                              ? "${val.name} (غير متاح)"
                                              : val.price > 0
                                              ? "${val.name} (${val.price} ج.م)"
                                              : val.name,
                                          style: getMediumStyle(
                                            fontSize: 13,
                                            color: isSelected
                                                ? Colors.white
                                                : ColorManager.gradientDark,
                                          ),
                                        ),
                                        selected: isSelected,
                                        selectedColor:
                                            ColorManager.gradientDark,
                                        backgroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10.r,
                                          ),
                                          side: BorderSide(
                                            color: isSelected
                                                ? ColorManager.gradientDark
                                                : Colors.grey.withValues(
                                                    alpha: 0.3,
                                                  ),
                                          ),
                                        ),
                                        // القيم غير المتاحة تكون معطّلة ولا يمكن اختيارها
                                        onSelected: val.isAvailable
                                            ? (_) {
                                                cubit.toggleOption(
                                                  groupId: group.id,
                                                  optionId: val.id,
                                                  isMultiple: isMultiple,
                                                );
                                              }
                                            : null,
                                      );
                                    }).toList(),
                                  ),
                                  SizedBox(height: 20.h),
                                ],
                              );
                            }),

                            Text(
                              "ملاحظات",
                              style: getBoldStyle(
                                fontSize: 16,
                                color: ColorManager.gradientDark,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            TextField(
                              onChanged: cubit.updateNotes,
                              maxLines: 3,
                              decoration: InputDecoration(
                                hintText: "اضف ملاحظة...",
                                hintStyle: getRegularStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                                filled: true,
                                fillColor: Colors.grey[100],
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            SizedBox(height: 30.h),
                          ],
                        ),
                      ),

                      // زر الإضافة للسلة مع السعر الإجمالي
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, -5),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove,
                                      color: ColorManager.gradientDark,
                                    ),
                                    onPressed: cubit.decrementQuantity,
                                  ),
                                  Text(
                                    "$currentQty",
                                    style: getBoldStyle(
                                      fontSize: 16,
                                      color: ColorManager.gradientDark,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.add,
                                      color: ColorManager.gradientDark,
                                    ),
                                    onPressed: cubit.incrementQuantity,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorManager.gradientDark,
                                  padding: EdgeInsets.symmetric(vertical: 14.h),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                // product_details_screen.dart

// ... (الإضافات السابقة كما هي)

                                onPressed: () async {
                                  final cartPayload = cubit.getCartPayload();
                                  final cartCubit = context.read<CartCubit>();
                                  final messenger = ScaffoldMessenger.of(
                                      context);
                                  final navigator = Navigator.of(context);

                                  try {
                                    // 1. استدعاء دالة addToCart الجديدة في الكيوبيت
                                    // تحويل الـ id إلى int لأن الكيوبيت يتوقعه هكذا
                                    await cartCubit.addToCart(
                                      productId: int.parse(product.id),
                                      quantity: currentQty,
                                      notes: cartPayload['notes'],
                                      // تحويل الخيارات لشكل List<Map<String, dynamic>>
                                      options: (cartPayload['options_json'] as List?)
                                          ?.map((e) =>
                                      e as Map<String,
                                          dynamic>)
                                          .toList(),
                                    );

                                    // 2. التحقق من نجاح العملية (إذا لم يرمِ خطأ)
                                    messenger.showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            "تم إضافة المنتج إلى السلة بنجاح"),
                                        backgroundColor: ColorManager
                                            .primaryGreen,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );

                                    // العودة للخلف بعد النجاح
                                    navigator.pop();
                                  } catch (e) {
                                    // 3. معالجة الخطأ في حالة فشل الطلب
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                            "تعذر إضافة المنتج إلى السلة، يرجى المحاولة لاحقاً"),
                                        backgroundColor: ColorManager.error,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "اضافة الى السلة",
                                      style: getBoldStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      "${totalPrice.toStringAsFixed(1)} ج.م",
                                      style: getBoldStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
// ... (باقي الملف كما هو)
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
