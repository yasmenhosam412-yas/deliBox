import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../service/pending_rating_service.dart';
import '../../logic/orders_cubit.dart';
import '../../models/order_status.dart';
import '../widgets/order_card.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: ColorManager.gradientDark),
          title: Text(
            'طلباتي',
            style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
          ),
        ),
        body: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) {
            final cubit = context.read<OrdersCubit>();

            if (state is OrdersError) {
              return CustomErrorWidget(
                message: state.message,
                onRetry: cubit.fetchOrders,
              );
            }

            if (state is OrdersLoaded) {
              if (state.orders.isEmpty) return const _EmptyOrders();

              return NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification.metrics.pixels >=
                      notification.metrics.maxScrollExtent - 200) {
                    cubit.loadMore();
                  }
                  return false;
                },
                child: RefreshIndicator(
                  color: ColorManager.gradientDark,
                  onRefresh: () => cubit.fetchOrders(silent: true),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                    itemCount:
                        state.orders.length + (state.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => SizedBox(height: 12.h),
                    itemBuilder: (context, index) {
                      if (index >= state.orders.length) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: ColorManager.gradientDark,
                            ),
                          ),
                        );
                      }
                      final order = state.orders[index];
                      return ValueListenableBuilder<Set<int>>(
                        valueListenable:
                            PendingRatingService.instance.ratedStores,
                        builder: (context, ratedStores, _) {
                          final storeId = order.storeId;
                          final placeRated =
                              storeId != null && ratedStores.contains(storeId);
                          return OrderCard(
                            order: order,
                            onTap: () => Navigator.pushNamed(
                              context,
                              Routes.orderTracking,
                              arguments: order,
                            ),
                            onRate: order.status.stage ==
                                        OrderStage.delivered &&
                                    !placeRated
                                ? () => Navigator.pushNamed(
                                      context,
                                      Routes.rate,
                                      arguments: {
                                        'orderId': order.id,
                                        'order': order,
                                        if (order.storeName != null &&
                                            order.storeName!.isNotEmpty)
                                          'storeName': order.storeName,
                                      },
                                    )
                                : null,
                          );
                        },
                      );
                    },
                  ),
                ),
              );
            }

            return const Center(
              child: CircularProgressIndicator(color: ColorManager.gradientDark),
            );
          },
        ),
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 70.sp,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: 12.h),
          Text(
            'لا توجد طلبات حتى الآن',
            style: getBoldStyle(fontSize: 16, color: ColorManager.subtitleColor),
          ),
        ],
      ),
    );
  }
}
