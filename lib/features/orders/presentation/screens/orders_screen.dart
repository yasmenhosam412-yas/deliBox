import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../service/pending_rating_service.dart';
import '../../logic/orders_cubit.dart';
import '../../models/order_model.dart';
import '../../models/order_status.dart';
import '../widgets/order_card.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool _customTab = false;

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
              final orders = _customTab ? state.customOrders : state.orders;
              final hasMore = _customTab ? state.customHasMore : state.hasMore;
              if (orders.isEmpty && hasMore && !state.isLoadingMore) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!context.mounted) return;
                  cubit.loadMore(custom: _customTab);
                });
              }

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
                    child: _OrdersTabs(
                      customSelected: _customTab,
                      onChanged: (custom) => setState(() => _customTab = custom),
                    ),
                  ),
                  Expanded(
                    child: orders.isEmpty && !hasMore
                        ? _EmptyOrders(custom: _customTab)
                        : NotificationListener<ScrollNotification>(
                            onNotification: (notification) {
                              if (notification.metrics.pixels >=
                                  notification.metrics.maxScrollExtent - 200) {
                                cubit.loadMore(custom: _customTab);
                              }
                              return false;
                            },
                            child: RefreshIndicator(
                              color: ColorManager.gradientDark,
                              onRefresh: () => cubit.fetchOrders(silent: true),
                              child: ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: EdgeInsets.fromLTRB(
                                  16.w,
                                  8.h,
                                  16.w,
                                  24.h,
                                ),
                                itemCount: orders.length + (hasMore ? 1 : 0),
                                separatorBuilder: (_, _) =>
                                    SizedBox(height: 12.h),
                                itemBuilder: (context, index) {
                                  if (index >= orders.length) {
                                    return const LoadMoreSkeleton();
                                  }
                                  return _OrderTile(order: orders[index]);
                                },
                              ),
                            ),
                          ),
                  ),
                ],
              );
            }

            return const InfoListSkeleton();
          },
        ),
      ),
    );
  }
}

class _OrdersTabs extends StatelessWidget {
  final bool customSelected;
  final ValueChanged<bool> onChanged;

  const _OrdersTabs({
    required this.customSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              label: 'الطلبات',
              selected: !customSelected,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _TabButton(
              label: 'طلبات هاتلي',
              selected: customSelected,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? ColorManager.gradientDark : Colors.transparent,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: getBoldStyle(
              fontSize: 14,
              color: selected ? Colors.white : ColorManager.gradientDark,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final OrderModel order;

  const _OrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<int>>(
      valueListenable: PendingRatingService.instance.ratedStores,
      builder: (context, ratedStores, _) {
        final storeId = order.storeId;
        final placeRated = storeId != null && ratedStores.contains(storeId);
        return OrderCard(
          order: order,
          onTap: () => Navigator.pushNamed(
            context,
            Routes.orderTracking,
            arguments: order,
          ),
          onRate: !order.isCustomOrder &&
                  order.status.stage == OrderStage.delivered &&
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
  }
}

class _EmptyOrders extends StatelessWidget {
  final bool custom;

  const _EmptyOrders({required this.custom});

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
            custom ? 'لا توجد طلبات هاتلي حتى الآن' : 'لا توجد طلبات حتى الآن',
            style: getBoldStyle(fontSize: 16, color: ColorManager.subtitleColor),
          ),
        ],
      ),
    );
  }
}
