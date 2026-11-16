import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../service/api/api_service.dart';
import '../../data/repositories/sub_category_repository.dart';
import '../../manager/sub_category_cubit.dart';
import '../../manager/sub_category_state.dart';
import '../../widgets/store_card.dart';

class SubCategoryScreen extends StatelessWidget {
  final String categoryTitle;
  final String serviceId;

  const SubCategoryScreen({
    super.key,
    required this.categoryTitle,
    required this.serviceId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SubCategoryCubit(
        SubCategoryRepository(ApiService(DioClient().dio)),
      )..fetchStores(serviceId),
      child: Scaffold(
        backgroundColor: const Color(0xFFFDFDFD),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: ColorManager.gradientDark),
          title: Text(
            categoryTitle,
            style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
          ),
        ),
        body: SafeArea(
          child: BlocBuilder<SubCategoryCubit, SubCategoryState>(
            builder: (context, state) {
              if (state is SubCategoryLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: ColorManager.gradientLight),
                );
              } else if (state is SubCategoryError) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Text(
                      state.message,
                      style: getMediumStyle(fontSize: 14, color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              } else if (state is SubCategorySuccess) {
                final stores = state.stores;

                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    children: [
                      SizedBox(height: 12.h),
                      Text(
                        "المتاجر المتاحة",
                        style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark),
                      ),
                      SizedBox(height: 12.h),

                      stores.isEmpty
                          ? Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40.h),
                          child: Text(
                            "لا توجد متاجر متاحة حالياً",
                            style: getMediumStyle(fontSize: 14, color: Colors.grey),
                          ),
                        ),
                      )
                          : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: stores.length,
                        separatorBuilder: (_, __) => SizedBox(height: 12.h),
                        itemBuilder: (context, i) {
                          final store = stores[i];
                          return StoreCard(
                            name: store.name,
                            imagePath: store.imagePath,
                            rating: store.rating,
                            deliveryTime: store.deliveryTime,
                            deliveryPrice: store.deliveryPrice,
                            hasOffers: store.hasOffers,
                            exceptionalTag: store.tag,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                Routes.store,
                                arguments: {
                                  'serviceId': serviceId.toString(),
                                  'storeId': store.id.toString(),
                                  'storeName': store.name,
                                },
                              );
                            },
                          );
                        },
                      ),
                      SizedBox(height: 20.h),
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