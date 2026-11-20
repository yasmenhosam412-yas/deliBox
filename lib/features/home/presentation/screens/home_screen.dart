import 'package:delibox/core/widgets/error_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';

import '../../../address/logic/address_cubit.dart';
import '../../../address/logic/address_state.dart';
import '../../data/models/service_model.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import '../../widgets/home_promo_banner.dart';
import '../../widgets/service_card_item.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Services are loaded once when the home route creates the HomeCubit.
    // (Fetching here would re-request them on every rebuild.)
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(height: 10.h),

              BlocBuilder<AddressCubit, AddressState>(
                builder: (context, state) {
                  final addressCubit = context.read<AddressCubit>();

                  if (addressCubit.selectedAddress == null &&
                      addressCubit.savedAddresses.isNotEmpty) {
                    addressCubit.selectedAddress =
                        addressCubit.savedAddresses.first;
                  }

                  final activeAddress = addressCubit.selectedAddress;

                  final displayText = activeAddress != null
                      ? "${activeAddress.addressLabel}: ${activeAddress.streetDetails}"
                      : "جاري تحميل العنوان...";

                  return GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, Routes.address);
                    },
                    child: Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: Colors.redAccent,
                          size: 22,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          "توصيل إلى: ",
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
                              color: Colors.black54,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.rtl,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_back_ios_rounded,
                          size: 14,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  );
                },
              ),

              SizedBox(height: 16.h),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                textDirection: TextDirection.rtl,
                children: [
                  Row(
                    children: [
                      Text(
                        "الخدمات المتاحة",
                        style: getBoldStyle(
                          fontSize: 18,
                          color: ColorManager.gradientDark,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Container(
                        width: 5.w,
                        height: 18.h,
                        decoration: BoxDecoration(
                          color: ColorManager.primaryGreen,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "اختر الخدمة للطلب",
                    style: getRegularStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              SizedBox(height: 14.h),

              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  // Leave room for the floating bottom nav bar so the last
                  // service card isn't hidden behind it.
                  padding: EdgeInsets.only(
                    bottom: 110.h + MediaQuery.of(context).padding.bottom,
                  ),
                  children: [
                    HomePromoBanner(
                      onOrderTap: () =>
                          Navigator.pushNamed(context, Routes.customOrder),
                    ),
                    SizedBox(height: 20.h),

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
                            onRetry: () =>
                                context.read<HomeCubit>().getServices(),
                          );
                        }

                        if (state is HomeServicesSuccess) {
                          final List<ServiceModel> services = state.services;

                          if (services.isEmpty) {
                            return SizedBox(
                              height: 200.h,
                              child: Center(
                                child: Text(
                                  "لا توجد خدمات متاحة حالياً",
                                  style: getRegularStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            );
                          }

                          return Column(
                            children: services
                                .map(
                                  (service) => ServiceCardItem(
                                    title: service.title,
                                    description: service.description,
                                    imagePath: service.imagePath,
                                    badgeText: service.badgeText,
                                    tagText: service.tagText,
                                    onTap: () {
                                      Navigator.pushNamed(
                                        context,
                                        Routes.restaurantDetails,
                                        arguments: {
                                          'categoryTitle': service.title,
                                          'serviceId': service.id,
                                        },
                                      );
                                    },
                                  ),
                                )
                                .toList(),
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
