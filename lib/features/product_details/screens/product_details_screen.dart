import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../product/data/models/product_item_model.dart';
import '../logic/product_details_cubit.dart';
import '../logic/product_details_state.dart';

class ProductDetailsScreen extends StatelessWidget {
  final ProductItemModel product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocProvider(
        create: (context) => ProductDetailsCubit(product: product),
        child: Scaffold(
          backgroundColor: const Color(0xFFFDFDFD),
          body: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
            builder: (context, state) {
              final cubit = context.read<ProductDetailsCubit>();
              int currentQty = 1;
              double totalPrice = product.discountPrice ?? product.basePrice;
              Map<String, List<String>> selectedOptions = {};

              if (state is ProductDetailsUpdatedState) {
                currentQty = state.quantity;
                totalPrice = state.totalPrice;
                selectedOptions = state.selectedOptions;
              }

              return SafeArea(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          height: 250.h,
                          width: double.infinity,
                          color: Colors.grey[200],
                          child: product.imageUrl.isNotEmpty
                              ? Image.network(product.imageUrl, fit: BoxFit.cover)
                              : const Icon(Icons.image, size: 80, color: Colors.grey),
                        ),
                        Positioned(
                          top: 16.h,
                          right: 16.w,
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: IconButton(
                              icon: const Icon(Icons.arrow_forward_rounded, color: ColorManager.gradientDark),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                        ),
                      ],
                    ),


                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.all(16.w),
                        physics: const BouncingScrollPhysics(),
                        children: [
                          Text(
                            product.name,
                            style: getBoldStyle(fontSize: 22, color: ColorManager.gradientDark),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            product.description,
                            style: getRegularStyle(fontSize: 14, color: Colors.grey),
                          ),
                          SizedBox(height: 20.h),

                          ...product.options.map((group) {
                            bool isMultiple = group.type == 'multiple';
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  group.title,
                                  style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark),
                                ),
                                SizedBox(height: 10.h),
                                Wrap(
                                  spacing: 8.w,
                                  runSpacing: 8.h,
                                  children: group.values.map((val) {
                                    final isSelected = selectedOptions[group.id]?.contains(val.id) ?? false;
                                    return ChoiceChip(
                                      label: Text(
                                        val.price > 0 ? "${val.name} (${val.price} ج.م)" : val.name,
                                        style: getMediumStyle(
                                          fontSize: 13,
                                          color: isSelected ? Colors.white : ColorManager.gradientDark,
                                        ),
                                      ),
                                      selected: isSelected,
                                      selectedColor: ColorManager.gradientDark,
                                      backgroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10.r),
                                        side: BorderSide(
                                          color: isSelected ? ColorManager.gradientDark : Colors.grey.withValues(alpha: 0.3),
                                        ),
                                      ),
                                      onSelected: (_) {
                                        cubit.toggleOption(
                                          groupId: group.id,
                                          optionId: val.id,
                                          isMultiple: isMultiple,
                                          optionPrice: val.price,
                                        );
                                      },
                                    );
                                  }).toList(),
                                ),
                                SizedBox(height: 20.h),
                              ],
                            );
                          }),

                          Text(
                            "ملاحظات",
                            style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark),
                          ),
                          SizedBox(height: 10.h),
                          TextField(
                            onChanged: cubit.updateNotes,
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: "اضف ملاحظة...",
                              hintStyle: getRegularStyle(fontSize: 14, color: Colors.grey),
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
                          // العداد (+ و -)
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove, color: ColorManager.gradientDark),
                                  onPressed: cubit.decrementQuantity,
                                ),
                                Text(
                                  "$currentQty",
                                  style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add, color: ColorManager.gradientDark),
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
                              onPressed: () {

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("تم إضافة المنتج إلى السلة بنجاح")),
                                );
                                Navigator.pop(context);
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "اضافة الى السلة",
                                    style: getBoldStyle(fontSize: 16, color: Colors.white),
                                  ),
                                  const Spacer(),
                                  Text(
                                    "${totalPrice.toStringAsFixed(1)} ج.م",
                                    style: getBoldStyle(fontSize: 16, color: Colors.white),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}