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
        backgroundColor: const Color(0xFFF3F7F4),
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
                showOptionErrors: state.showOptionErrors,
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
  final bool showOptionErrors;
  final ProductDetailsCubit cubit;

  const _ProductDetailsBody({
    required this.product,
    required this.quantity,
    required this.totalPrice,
    required this.selectedOptions,
    required this.showOptionErrors,
    required this.cubit,
  });

  String _formatPrice(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
  }

  String _plainText(String raw) {
    return raw
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  double _selectedOptionsPrice() {
    var total = 0.0;
    for (final group in product.options) {
      final ids = selectedOptions[group.id] ?? const <String>[];
      for (final value in group.values) {
        if (ids.contains(value.id)) total += value.price;
      }
    }
    return total;
  }

  double _startingOptionPrice() {
    final prices = product.options
        .expand((group) => group.values)
        .where((value) => value.isAvailable && value.price > 0)
        .map((value) => value.price);
    if (prices.isEmpty) return 0;
    return prices.reduce((a, b) => a < b ? a : b);
  }

  Future<void> _addToCart(BuildContext context) async {
    final missing = cubit.missingRequiredGroups();
    if (missing.isNotEmpty) {
      cubit.revealOptionErrors();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('يرجى اختيار ${missing.first.title}'),
            backgroundColor: ColorManager.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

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
    final base = hasDiscount ? product.discountPrice! : product.basePrice;
    final selectedExtra = _selectedOptionsPrice();
    final hasSelection = product.options.any(
      (group) => (selectedOptions[group.id] ?? const <String>[]).isNotEmpty,
    );
    final displayPrice = hasSelection || base > 0
        ? base + selectedExtra
        : _startingOptionPrice();
    final showStartsFrom = !hasSelection && base <= 0 && displayPrice > 0;
    final description = _plainText(product.description);
    final discountPercent = hasDiscount && product.basePrice > 0
        ? (((product.basePrice - product.discountPrice!) / product.basePrice) *
                  100)
              .round()
        : 0;

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _HeroImage(
                  url: product.imageUrl,
                  isBestSeller: product.isBestSeller,
                  discountPercent: discountPercent,
                ),
              ),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: Offset(0, -28.h),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFDFEFD), Color(0xFFF3F7F4)],
                      ),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28.r),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: ColorManager.gradientDark.withValues(
                            alpha: 0.06,
                          ),
                          blurRadius: 18,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 12.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Drag hint
                          Center(
                            child: Container(
                              width: 40.w,
                              height: 4.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFFD7E2DB),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                          SizedBox(height: 18.h),

                          if (product.categoryName != null &&
                              product.categoryName!.trim().isNotEmpty) ...[
                            Text(
                              product.categoryName!,
                              style: getMediumStyle(
                                fontSize: 12,
                                color: ColorManager.gradientLight,
                              ),
                            ),
                            SizedBox(height: 6.h),
                          ],

                          Text(
                            product.name,
                            style: getBoldStyle(
                              fontSize: 24,
                              color: ColorManager.titleColor,
                            ).copyWith(height: 1.25),
                          ),
                          SizedBox(height: 12.h),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                showStartsFrom
                                    ? 'يبدأ من ${_formatPrice(displayPrice)}'
                                    : _formatPrice(displayPrice),
                                style: getBoldStyle(
                                  fontSize: showStartsFrom ? 20 : 26,
                                  color: ColorManager.gradientDark,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Padding(
                                padding: EdgeInsets.only(bottom: 3.h),
                                child: Text(
                                  'ج.م',
                                  style: getSemiBoldStyle(
                                    fontSize: 14,
                                    color: ColorManager.gradientDark,
                                  ),
                                ),
                              ),
                              if (hasDiscount) ...[
                                SizedBox(width: 10.w),
                                Padding(
                                  padding: EdgeInsets.only(bottom: 4.h),
                                  child: Text(
                                    '${_formatPrice(product.basePrice)} ج.م',
                                    style:
                                        getRegularStyle(
                                          fontSize: 13,
                                          color: ColorManager.subtitleColor,
                                        ).copyWith(
                                          decoration:
                                              TextDecoration.lineThrough,
                                        ),
                                  ),
                                ),
                              ],
                              const Spacer(),
                              if (!product.isAvailable)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ColorManager.error.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(10.r),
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
                          ),

                          if (description.isNotEmpty) ...[
                            SizedBox(height: 16.h),
                            Text(
                              description,
                              style: getRegularStyle(
                                fontSize: 14,
                                color: ColorManager.subtitleColor,
                              ).copyWith(height: 1.65),
                            ),
                          ],

                          if (product.options.isNotEmpty) ...[
                            SizedBox(height: 28.h),
                            Text(
                              'التخصيص',
                              style: getBoldStyle(
                                fontSize: 17,
                                color: ColorManager.titleColor,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'اختر الإضافات المناسبة لك',
                              style: getRegularStyle(
                                fontSize: 12,
                                color: ColorManager.subtitleColor,
                              ),
                            ),
                            SizedBox(height: 14.h),
                            ...product.options.map(
                              (group) {
                                final selectedIds =
                                    selectedOptions[group.id] ?? const [];
                                return _OptionGroupSection(
                                  group: group,
                                  selectedIds: selectedIds,
                                  invalid: showOptionErrors &&
                                      selectedIds.length < group.effectiveMin,
                                  onToggle: (valueId) {
                                    cubit.toggleOption(
                                      groupId: group.id,
                                      optionId: valueId,
                                    );
                                  },
                                );
                              },
                            ),
                          ],

                          SizedBox(height: 8.h),
                          Text(
                            'ملاحظات',
                            style: getBoldStyle(
                              fontSize: 16,
                              color: ColorManager.titleColor,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'اختياري — أي تفاصيل للتاجر أو المندوب',
                            style: getRegularStyle(
                              fontSize: 12,
                              color: ColorManager.subtitleColor,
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
                              hintText: 'مثال: بدون بصل، توصيل سريع...',
                              hintStyle: getRegularStyle(
                                fontSize: 13,
                                color: const Color(0xFF9AABA2),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: EdgeInsets.all(14.w),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16.r),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE1EBE4),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16.r),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE1EBE4),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16.r),
                                borderSide: const BorderSide(
                                  color: ColorManager.gradientLight,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 28.h),
                        ],
                      ),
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
  final bool isBestSeller;
  final int discountPercent;

  const _HeroImage({
    required this.url,
    required this.isBestSeller,
    required this.discountPercent,
  });

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    return SizedBox(
      height: 320.h + topPad,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: const Color(0xFFDCE8E0),
            child: url.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    memCacheWidth: 1000,
                    fadeInDuration: const Duration(milliseconds: 280),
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
                : Icon(Icons.image_outlined, size: 72.sp, color: Colors.grey),
          ),

          // Soft overlays for depth
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: topPad + 90.h,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 110.h,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xE6F3F7F4)],
                ),
              ),
            ),
          ),

          PositionedDirectional(
            top: topPad + 10.h,
            start: 14.w,
            child: _CircleAction(
              icon: Icons.arrow_forward_rounded,
              mirrorInRtl: true,
              onTap: () => Navigator.pop(context),
            ),
          ),

          if (isBestSeller || discountPercent > 0)
            Positioned(
              top: topPad + 14.h,
              left: 14.w,
              child: Row(
                children: [
                  if (discountPercent > 0)
                    _HeroBadge(
                      label: '-$discountPercent%',
                      background: ColorManager.accentOrange,
                      foreground: Colors.white,
                    ),
                  if (discountPercent > 0 && isBestSeller) SizedBox(width: 8.w),
                  if (isBestSeller)
                    const _HeroBadge(
                      label: 'الأكثر مبيعاً',
                      background: Color(0xFFFFEBE3),
                      foreground: Color(0xFFE65100),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool mirrorInRtl;

  const _CircleAction({
    required this.icon,
    required this.onTap,
    this.mirrorInRtl = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget glyph = Icon(icon, color: ColorManager.gradientDark, size: 22.sp);
    if (mirrorInRtl && Directionality.of(context) == TextDirection.rtl) {
      glyph = Transform.flip(flipX: true, child: glyph);
    }

    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 44.w, height: 44.w, child: glyph),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _HeroBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(label, style: getBoldStyle(fontSize: 11, color: foreground)),
    );
  }
}

class _OptionGroupSection extends StatelessWidget {
  final ProductOptionGroup group;
  final List<String> selectedIds;
  final bool invalid;
  final ValueChanged<String> onToggle;

  const _OptionGroupSection({
    required this.group,
    required this.selectedIds,
    required this.invalid,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final requiredGroup = group.effectiveMin > 0;
    final atMax = group.effectiveMax > 1 &&
        selectedIds.length >= group.effectiveMax;

    return Padding(
      padding: EdgeInsets.only(bottom: 22.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  group.title,
                  style: getSemiBoldStyle(
                    fontSize: 15,
                    color: invalid
                        ? ColorManager.error
                        : ColorManager.gradientDark,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: requiredGroup
                      ? ColorManager.error.withValues(alpha: 0.1)
                      : ColorManager.gradientLight.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  requiredGroup ? 'إجباري' : 'اختياري',
                  style: getBoldStyle(
                    fontSize: 10,
                    color: requiredGroup
                        ? ColorManager.error
                        : ColorManager.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            invalid ? 'هذا الاختيار مطلوب' : group.selectionHint,
            style: getRegularStyle(
              fontSize: 12,
              color: invalid ? ColorManager.error : ColorManager.subtitleColor,
            ),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: group.values.map((value) {
              final selected = selectedIds.contains(value.id);
              final canTap = value.isAvailable && (selected || !atMax);
              return _OptionChip(
                value: value,
                selected: selected,
                multiple: group.allowsMultiple,
                onTap: canTap ? () => onToggle(value.id) : null,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  final OptionValueItem value;
  final bool selected;
  final bool multiple;
  final VoidCallback? onTap;

  const _OptionChip({
    required this.value,
    required this.selected,
    required this.multiple,
    required this.onTap,
  });

  String _priceLabel() {
    if (value.price <= 0) return '';
    final price = value.price == value.price.roundToDouble()
        ? value.price.toInt().toString()
        : value.price.toStringAsFixed(2);
    return ' +$price ج.م';
  }

  @override
  Widget build(BuildContext context) {
    final available = value.isAvailable;
    final locked = available && !selected && onTap == null;
    final label = '${value.name}${_priceLabel()}';

    return AnimatedScale(
      scale: selected ? 1.02 : 1,
      duration: const Duration(milliseconds: 160),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: !available || locked
                  ? const Color(0xFFF2F4F3)
                  : selected
                  ? ColorManager.gradientDark
                  : Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: !available
                    ? const Color(0xFFE4E9E6)
                    : selected
                    ? ColorManager.gradientDark
                    : const Color(0xFFE1EBE4),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (available) ...[
                  Icon(
                    selected
                        ? (multiple
                            ? Icons.check_box_rounded
                            : Icons.radio_button_checked_rounded)
                        : (multiple
                            ? Icons.check_box_outline_blank_rounded
                            : Icons.radio_button_off_rounded),
                    size: 16.sp,
                    color: !available || locked
                        ? Colors.grey
                        : selected
                        ? Colors.white
                        : ColorManager.subtitleColor,
                  ),
                  SizedBox(width: 6.w),
                ],
                Text(
                  !available ? '${value.name} (غير متاح)' : label,
                  style: getMediumStyle(
                    fontSize: 13,
                    color: !available || locked
                        ? Colors.grey
                        : selected
                        ? Colors.white
                        : ColorManager.titleColor,
                  ),
                ),
              ],
            ),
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
        14.h,
        16.w,
        // Floating nav overlays this screen; keep the button above it.
        12.h + 110.h + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFE8EEEE))),
        boxShadow: [
          BoxShadow(
            color: ColorManager.gradientDark.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF3F7F4),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFFE1EBE4)),
            ),
            child: Row(
              children: [
                _QtyButton(
                  icon: Icons.remove_rounded,
                  onTap: enabled ? onDecrement : null,
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: SizedBox(
                    key: ValueKey(quantity),
                    width: 28.w,
                    child: Text(
                      '$quantity',
                      textAlign: TextAlign.center,
                      style: getBoldStyle(
                        fontSize: 16,
                        color: ColorManager.gradientDark,
                      ),
                    ),
                  ),
                ),
                _QtyButton(
                  icon: Icons.add_rounded,
                  onTap: enabled ? onIncrement : null,
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: SizedBox(
              height: 54.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.gradientDark,
                  disabledBackgroundColor: ColorManager.gradientDark.withValues(
                    alpha: 0.4,
                  ),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                onPressed: enabled ? onAdd : null,
                child: Row(
                  children: [
                    Text(
                      'أضف إلى السلة',
                      style: getBoldStyle(fontSize: 14, color: Colors.white),
                    ),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: Text(
                        key: ValueKey(totalPrice),
                        '${formatPrice(totalPrice)} ج.م',
                        style: getBoldStyle(fontSize: 15, color: Colors.white),
                      ),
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

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: SizedBox(
          width: 40.w,
          height: 44.h,
          child: Icon(
            icon,
            size: 20.sp,
            color: onTap == null ? Colors.grey : ColorManager.gradientDark,
          ),
        ),
      ),
    );
  }
}
