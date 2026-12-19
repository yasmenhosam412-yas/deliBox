import 'package:delibox/core/widgets/error_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../service/unread_notifications_service.dart';
import '../../../address/data/models/address_model.dart';
import '../../../address/logic/address_cubit.dart';
import '../../../address/logic/address_state.dart';
import '../../../address/presentation/widgets/no_address_prompt.dart';
import '../../data/models/service_model.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import '../../widgets/home_promo_banner.dart';
import '../../widgets/service_card_item.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  AddressModel? _displayAddress(AddressCubit cubit) {
    if (cubit.selectedAddress != null) return cubit.selectedAddress;
    if (cubit.savedAddresses.isEmpty) return null;
    return cubit.savedAddresses.firstWhere(
      (a) => a.isDefault,
      orElse: () => cubit.savedAddresses.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: BlocBuilder<HomeCubit, HomeState>(
          buildWhen: (previous, current) =>
              current is HomeServicesLoading ||
              current is HomeServicesSuccess ||
              current is HomeServicesError,
          builder: (context, state) {
            final services = state is HomeServicesSuccess
                ? state.services
                : const <ServiceModel>[];
            final showStatus =
                state is! HomeServicesSuccess || services.isEmpty;

            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                16.w,
                12.h,
                16.w,
                MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: 1 + (showStatus ? 1 : services.length),
              itemBuilder: (context, index) {
                if (index == 0) return _homeHeader(context);
                if (showStatus) return _servicesStatus(context, state);
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _serviceTile(context, services[index - 1]),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _homeHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: BlocBuilder<AddressCubit, AddressState>(
                builder: (context, state) {
                  final cubit = context.read<AddressCubit>();
                  final active = _displayAddress(cubit);
                  if (active == null && state is AddressesLoadedState) {
                    return NoAddressPrompt(
                      compact: true,
                      onAddAddress: () => _openAddresses(context),
                    );
                  }

                  final displayText = active != null
                      ? '${active.addressLabel}: ${active.streetDetails}'
                      : state is AddressLoadingState ||
                            state is AddressInitialState
                      ? 'جاري تحميل العنوان...'
                      : 'اختر عنوان التوصيل';

                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14.r),
                    child: InkWell(
                      onTap: () => _openAddresses(context),
                      borderRadius: BorderRadius.circular(14.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(color: const Color(0xFFE8EEEE)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              color: Colors.redAccent,
                              size: 22,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'توصيل إلى: ',
                              style: getBoldStyle(
                                fontSize: 13,
                                color: ColorManager.gradientDark,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                displayText,
                                style: getRegularStyle(
                                  fontSize: 12,
                                  color: ColorManager.subtitleColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            _directionalIcon(
                              context,
                              Icons.chevron_left_rounded,
                              size: 22.sp,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(width: 10.w),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              child: InkWell(
                onTap: () async {
                  await Navigator.pushNamed(context, Routes.notifications);
                  UnreadNotificationsService.instance.refresh();
                },
                borderRadius: BorderRadius.circular(14.r),
                child: Container(
                  width: 48.w,
                  height: 48.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: const Color(0xFFE8EEEE)),
                  ),
                  child: ValueListenableBuilder<int>(
                    valueListenable: UnreadNotificationsService.instance.count,
                    builder: (context, unread, _) {
                      return Badge(
                        isLabelVisible: unread > 0,
                        backgroundColor: Colors.redAccent,
                        label: Text(
                          unread > 99 ? '99+' : '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: Icon(
                          Icons.notifications_none_rounded,
                          color: ColorManager.gradientDark,
                          size: 24.sp,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        const HomePromoBanner(),
        SizedBox(height: 16.h),
        _budgetFinderCard(context),
        SizedBox(height: 22.h),
        Text(
          'الخدمات',
          style: getBoldStyle(fontSize: 18, color: ColorManager.gradientDark),
        ),
        SizedBox(height: 4.h),
        Text(
          'اختر الخدمة للطلب',
          style: getRegularStyle(
            fontSize: 13,
            color: ColorManager.subtitleColor,
          ),
        ),
        SizedBox(height: 14.h),
      ],
    );
  }

  Widget _budgetFinderCard(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, Routes.budgetFinder),
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFE8EEEE)),
          ),
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ColorManager.gradientLight.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  color: ColorManager.gradientDark,
                  size: 22.sp,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'حسب ميزانيتك',
                      style: getBoldStyle(
                        fontSize: 14,
                        color: ColorManager.gradientDark,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'وجبة، مشروب أو غيرها مع المبلغ الذي يناسبك',
                      style: getRegularStyle(
                        fontSize: 12,
                        color: ColorManager.subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
              _directionalIcon(
                context,
                Icons.chevron_left_rounded,
                size: 22.sp,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openAddresses(BuildContext context) async {
    await Navigator.pushNamed(context, Routes.address);
    if (!context.mounted) return;
    context.read<AddressCubit>().fetchAddresses();
  }

  Widget _servicesStatus(BuildContext context, HomeState state) {
    if (state is HomeServicesError) {
      return CustomErrorWidget(
        message: state.errorMessage,
        onRetry: () => context.read<HomeCubit>().getServices(),
      );
    }

    if (state is HomeServicesSuccess) {
      return SizedBox(
        height: 160.h,
        child: Center(
          child: Text(
            'لا توجد خدمات متاحة حالياً',
            style: getRegularStyle(fontSize: 14, color: Colors.grey),
          ),
        ),
      );
    }

    return const ServiceCardsSkeleton();
  }

  Widget _serviceTile(BuildContext context, ServiceModel service) {
    return ServiceCardItem(
      title: service.title,
      description: service.description,
      imagePath: service.imagePath,
      badgeText: service.badgeText,
      tagText: service.tagText,
      onTap: () {
        if (_isHatlyService(service)) {
          Navigator.pushNamed(context, Routes.hatlyServices);
          return;
        }

        Navigator.pushNamed(
          context,
          Routes.restaurantDetails,
          arguments: {
            'categoryTitle': service.title,
            'serviceId': service.id.toString(),
          },
        );
      },
    );
  }

  Widget _directionalIcon(
    BuildContext context,
    IconData icon, {
    required double size,
    required Color color,
  }) {
    final glyph = Icon(icon, size: size, color: color);
    if (Directionality.of(context) != TextDirection.rtl) return glyph;
    return Transform.flip(flipX: true, child: glyph);
  }

  bool _isHatlyService(ServiceModel service) {
    final type = service.categoryType.trim().toLowerCase();
    final title = service.title.trim().toLowerCase();
    return type.contains('hatly') ||
        type.contains('hatley') ||
        type.contains('custom_order') ||
        type.contains('custom') ||
        title.contains('هاتلي') ||
        title.contains('hatly') ||
        title.contains('custom_order') ||
        title.contains('hatley');
  }
}
