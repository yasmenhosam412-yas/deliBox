import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../service/api/api_service.dart';
import '../../cart/logic/cart_cubit.dart';
import '../../product/data/models/option_value_item_model.dart';
import '../../product/data/models/product_item_model.dart';
import '../../product/data/models/product_option_group_model.dart';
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
    return BlocProvider(
      create: (context) => ProductDetailsCubit(
        apiService: ApiService(DioClient().dio),
        serviceId: serviceId,
        storeId: storeId,
        productId: productId,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
          builder: (context, state) {
            final cubit = context.read<ProductDetailsCubit>();

            if (state is ProductDetailsLoadingState ||
                state is ProductDetailsInitial) {
              return const Center(
                child: CircularProgressIndicator(
                  color: ColorManager.gradientLight,
                ),
              );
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
              return _ProductDetailsBody(
                product: state.product,
                quantity: state.quantity,
                totalPrice: state.totalPrice,
                selectedOptions: state.selectedOptions,
                cubit: cubit,
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _ProductDetailsBody extends StatelessWidget {
  final ProductItemModel product;
  final int quantity;
  final double totalPrice;
  final Map<String, List<String>> selectedOptions;
  final ProductDetailsCubit cubit;

  const _ProductDetailsBody({
    required this.product,
    required this.quantity,
    required this.totalPrice,
    required this.selectedOptions,
    required this.cubit,
  });

  String _formatPrice(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
  }

  Future<void> _addToCart(BuildContext context) async {
    final cartPayload = cubit.getCartPayload();
    final cartCubit = context.read<CartCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      await cartCubit.addToCart(
        productId: int.parse(product.id),
        quantity: quantity,
        notes: cartPayload['notes'],
        options: (cartPayload['options_json'] as List?)
            ?.map((e) => e as Map<String, dynamic>)
            .toList(),
      );

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تم إضافة المنتج إلى السلة بنجاح'),
            backgroundColor: ColorManager.primaryGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      navigator.pop();
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تعذر إضافة المنتج إلى السلة، يرجى المحاولة لاحقاً'),
            backgroundColor: ColorManager.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasDiscount =
        product.discountPrice != null && product.discountPrice! > 0;
    final displayPrice =
        hasDiscount ? product.discountPrice! : product.basePrice;

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _HeroImage(url: product.imageUrl)),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: Offset(0, -18.h),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 8.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(22.r),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: getBoldStyle(
                            fontSize: 22,
                            color: ColorManager.titleColor,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          children: [
                            Text(
                              '${_formatPrice(displayPrice)} ج.م',
                              style: getBoldStyle(
                                fontSize: 20,
                                color: ColorManager.gradientDark,
                              ),
                            ),
                            if (hasDiscount) ...[
                              SizedBox(width: 8.w),
                              Text(
                                '${_formatPrice(product.basePrice)} ج.م',
                                style: getRegularStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ).copyWith(
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                            if (!product.isAvailable) ...[
                              SizedBox(width: 10.w),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: ColorManager.error.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  'غير متاح',
                                  style: getBoldStyle(
                                    fontSize: 11,
                                    color: ColorManager.error,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (product.description.isNotEmpty) ...[
                          SizedBox(height: 12.h),
                          Text(
                            product.description,
                            style: getRegularStyle(
                              fontSize: 14,
                              color: ColorManager.subtitleColor,
                            ).copyWith(height: 1.5),
                          ),
                        ],
                        SizedBox(height: 20.h),
                        ...product.options.map(
                          (group) => _OptionGroupSection(
                            group: group,
                            selectedIds: selectedOptions[group.id] ?? const [],
                            onToggle: (valueId) {
                              cubit.toggleOption(
                                groupId: group.id,
                                optionId: valueId,
                                isMultiple: group.type == 'multiple',
                              );
                            },
                          ),
                        ),
                        Text(
                          'ملاحظات',
                          style: getBoldStyle(
                            fontSize: 16,
                            color: ColorManager.gradientDark,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        TextField(
                          onChanged: cubit.updateNotes,
                          maxLines: 3,
                          style: getRegularStyle(
                            fontSize: 14,
                            color: ColorManager.titleColor,
                          ),
                          decoration: InputDecoration(
                            hintText: 'أضف ملاحظة للتاجر أو المندوب...',
                            hintStyle: getRegularStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                            filled: true,
                            fillColor: ColorManager.gradientLight.withValues(
                              alpha: 0.08,
                            ),
                            contentPadding: EdgeInsets.all(14.w),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14.r),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14.r),
                              borderSide: BorderSide(
                                color: ColorManager.gradientLight.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14.r),
                              borderSide: const BorderSide(
                                color: ColorManager.gradientDark,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        _BottomBar(
          quantity: quantity,
          totalPrice: totalPrice,
          enabled: product.isAvailable,
          onDecrement: cubit.decrementQuantity,
          onIncrement: cubit.incrementQuantity,
          onAdd: () => _addToCart(context),
          formatPrice: _formatPrice,
        ),
      ],
    );
  }
}

class _HeroImage extends StatelessWidget {
  final String url;

  const _HeroImage({required this.url});

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    return SizedBox(
      height: 280.h + topPad,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: const Color(0xFFE8EEEE),
            child: url.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    memCacheWidth: 900,
                    fadeInDuration: const Duration(milliseconds: 200),
                    placeholder: (_, _) => const Center(
                      child: CircularProgressIndicator(
                        color: ColorManager.gradientLight,
                      ),
                    ),
                    errorWidget: (_, _, _) => Icon(
                      Icons.broken_image_rounded,
                      size: 72.sp,
                      color: Colors.grey,
                    ),
                  )
                : Icon(
                    Icons.image_outlined,
                    size: 72.sp,
                    color: Colors.grey,
                  ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 80.h,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    const Color(0xFFF8F9FA).withValues(alpha: 0.95),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: topPad + 8.h,
            right: 12.w,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              elevation: 2,
              shadowColor: Colors.black26,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.pop(context),
                child: SizedBox(
                  width: 42.w,
                  height: 42.w,
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: ColorManager.gradientDark,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionGroupSection extends StatelessWidget {
  final ProductOptionGroup group;
  final List<String> selectedIds;
  final ValueChanged<String> onToggle;

  const _OptionGroupSection({
    required this.group,
    required this.selectedIds,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Column(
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
              if (group.isRequired) ...[
                SizedBox(width: 6.w),
                Text(
                  '(إجباري)',
                  style: getRegularStyle(
                    fontSize: 12,
                    color: ColorManager.error,
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: 10.h),
          ...group.values.map((value) {
            final selected = selectedIds.contains(value.id);
            return Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: _OptionTile(
                value: value,
                selected: selected,
                isMultiple: group.type == 'multiple',
                onTap: value.isAvailable ? () => onToggle(value.id) : null,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final OptionValueItem value;
  final bool selected;
  final bool isMultiple;
  final VoidCallback? onTap;

  const _OptionTile({
    required this.value,
    required this.selected,
    required this.isMultiple,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final available = value.isAvailable;
    final borderColor = !available
        ? Colors.grey.shade300
        : selected
            ? ColorManager.gradientDark
            : const Color(0xFFE1E8E4);
    final bg = !available
        ? Colors.grey.shade100
        : selected
            ? ColorManager.gradientLight.withValues(alpha: 0.12)
            : Colors.white;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: borderColor,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isMultiple
                    ? (selected
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded)
                    : (selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded),
                color: !available
                    ? Colors.grey
                    : selected
                        ? ColorManager.gradientDark
                        : Colors.grey.shade500,
                size: 22.sp,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  !available ? '${value.name} (غير متاح)' : value.name,
                  style: getMediumStyle(
                    fontSize: 14,
                    color: !available
                        ? Colors.grey
                        : ColorManager.titleColor,
                  ),
                ),
              ),
              if (value.price > 0)
                Text(
                  '+${value.price == value.price.roundToDouble() ? value.price.toInt() : value.price.toStringAsFixed(2)} ج.م',
                  style: getBoldStyle(
                    fontSize: 13,
                    color: !available
                        ? Colors.grey
                        : ColorManager.primaryGreen,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int quantity;
  final double totalPrice;
  final bool enabled;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onAdd;
  final String Function(double) formatPrice;

  const _BottomBar({
    required this.quantity,
    required this.totalPrice,
    required this.enabled,
    required this.onDecrement,
    required this.onIncrement,
    required this.onAdd,
    required this.formatPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16.w,
        12.h,
        16.w,
        12.h + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF4F7F5),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.remove_rounded,
                    color: ColorManager.gradientDark,
                  ),
                  onPressed: enabled ? onDecrement : null,
                ),
                Text(
                  '$quantity',
                  style: getBoldStyle(
                    fontSize: 16,
                    color: ColorManager.gradientDark,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.add_rounded,
                    color: ColorManager.gradientDark,
                  ),
                  onPressed: enabled ? onIncrement : null,
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: SizedBox(
              height: 52.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.gradientDark,
                  disabledBackgroundColor:
                      ColorManager.gradientDark.withValues(alpha: 0.45),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
                onPressed: enabled ? onAdd : null,
                child: Row(
                  children: [
                    Text(
                      'اضافة الى السلة',
                      style: getBoldStyle(fontSize: 15, color: Colors.white),
                    ),
                    const Spacer(),
                    Text(
                      '${formatPrice(totalPrice)} ج.م',
                      style: getBoldStyle(fontSize: 15, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
