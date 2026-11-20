import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../logic/orders_cubit.dart';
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

              return RefreshIndicator(
                color: ColorManager.gradientDark,
                onRefresh: () => cubit.fetchOrders(silent: true),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                  itemCount: state.orders.length,
                  separatorBuilder: (_, _) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final order = state.orders[index];
                    return OrderCard(
                      order: order,
                      onTap: () => Navigator.pushNamed(
                        context,
                        Routes.orderTracking,
                        arguments: order,
                      ),
                    );
                  },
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
