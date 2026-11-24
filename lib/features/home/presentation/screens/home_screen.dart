import 'package:delibox/core/widgets/error_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../address/data/models/address_model.dart';
import '../../../address/logic/address_cubit.dart';
import '../../../address/logic/address_state.dart';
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
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            16.w,
            12.h,
            16.w,
            110.h + MediaQuery.of(context).padding.bottom,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: BlocBuilder<AddressCubit, AddressState>(
                    builder: (context, state) {
                      final cubit = context.read<AddressCubit>();
                      final active = _displayAddress(cubit);
                      final displayText = active != null
                          ? '${active.addressLabel}: ${active.streetDetails}'
                          : 'اختر عنوان التوصيل';

                      return Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14.r),
                        child: InkWell(
                          onTap: () =>
                              Navigator.pushNamed(context, Routes.address),
                          borderRadius: BorderRadius.circular(14.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 12.h,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14.r),
                              border: Border.all(
                                color: const Color(0xFFE8EEEE),
                              ),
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
                                Icon(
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
                // Physical top-left in RTL (row end).
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  child: InkWell(
                    onTap: () =>
                        Navigator.pushNamed(context, Routes.notifications),
                    borderRadius: BorderRadius.circular(14.r),
                    child: Container(
                      width: 48.w,
                      height: 48.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(color: const Color(0xFFE8EEEE)),
                      ),
                      child: Icon(
                        Icons.notifications_none_rounded,
                        color: ColorManager.gradientDark,
                        size: 24.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            HomePromoBanner(
              onOrderTap: () =>
                  Navigator.pushNamed(context, Routes.customOrder),
            ),
            SizedBox(height: 22.h),
            Text(
              'الخدمات',
              style: getBoldStyle(
                fontSize: 18,
                color: ColorManager.gradientDark,
              ),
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
            BlocBuilder<HomeCubit, HomeState>(
              buildWhen: (previous, current) =>
                  current is HomeServicesLoading ||
                  current is HomeServicesSuccess ||
                  current is HomeServicesError,
              builder: (context, state) {
                if (state is HomeServicesLoading) {
                  return SizedBox(
                    height: 200.h,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: ColorManager.primaryGreen,
                      ),
                    ),
                  );
                }

                if (state is HomeServicesError) {
                  return CustomErrorWidget(
                    message: state.errorMessage,
                    onRetry: () => context.read<HomeCubit>().getServices(),
                  );
                }

                if (state is HomeServicesSuccess) {
                  final List<ServiceModel> services = state.services;

                  if (services.isEmpty) {
                    return SizedBox(
                      height: 160.h,
                      child: Center(
                        child: Text(
                          'لا توجد خدمات متاحة حالياً',
                          style: getRegularStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: [
                      for (var i = 0; i < services.length; i++) ...[
                        if (i > 0) SizedBox(height: 12.h),
                        ServiceCardItem(
                          title: services[i].title,
                          description: services[i].description,
                          imagePath: services[i].imagePath,
                          badgeText: services[i].badgeText,
                          tagText: services[i].tagText,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              Routes.restaurantDetails,
                              arguments: {
                                'categoryTitle': services[i].title,
                                'serviceId': services[i].id,
                              },
                            );
                          },
                        ),
                      ],
                    ],
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}
