import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_handler.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../service/api/api_service.dart';
import '../../../../service/socket_service.dart';
import '../../models/order_model.dart';
import '../../models/order_status.dart';
import '../../repositories/orders_repository.dart';
import '../widgets/order_card.dart' show formatOrderDate, formatPrice;

/// Live status of a single order. Updates itself the moment a push event for
/// the order arrives, and polls as a safety net.
class OrderTrackingScreen extends StatefulWidget {
  final int orderId;
  final OrderModel? initialOrder;

  const OrderTrackingScreen({
    super.key,
    required this.orderId,
    this.initialOrder,
  });

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final OrdersRepository _repository = OrdersRepository(
    ApiService(DioClient().dio),
  );

  OrderModel? _order;
  String? _error;
  bool _loading = false;
  StreamSubscription<AppNotification>? _eventsSub;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _order = widget.initialOrder;

    _eventsSub = NotificationSocketService().events.listen((event) {
      if (event.orderId != widget.orderId) return;
      // Show the new status immediately, then confirm with the server.
      if (event.status != null && _order != null && mounted) {
        setState(() {
          _order = _order!.copyWith(status: OrderStatus.parse(event.status));
        });
      }
      _load(silent: true);
    });
    _pollTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _load(silent: true),
    );

    _load(silent: _order != null);
  }

  Future<void> _load({bool silent = false}) async {
    if (_loading) return;
    _loading = true;
    if (!silent && mounted) setState(() => _error = null);

    try {
      final order = await _repository.getOrder(widget.orderId);
      if (!mounted) return;
      setState(() {
        if (order != null) _order = order;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      if (!silent || _order == null) {
        setState(() => _error = ApiExceptionHandler.getErrorMessage(e));
      }
    } finally {
      _loading = false;
    }
  }

  @override
  void dispose() {
    _eventsSub?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;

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
            'تتبع الطلب',
            style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
          ),
        ),
        body: order == null
            ? (_error != null
                ? CustomErrorWidget(message: _error!, onRetry: _load)
                : const Center(
                    child: CircularProgressIndicator(
                      color: ColorManager.gradientDark,
                    ),
                  ))
            : RefreshIndicator(
                color: ColorManager.gradientDark,
                onRefresh: () => _load(silent: true),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(16.w),
                  children: [
                    _StatusHeader(order: order),
                    SizedBox(height: 16.h),
                    _Timeline(status: order.status),
                    SizedBox(height: 16.h),
                    _Details(order: order),
                  ],
                ),
              ),
      ),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  final OrderModel order;
  const _StatusHeader({required this.order});

  @override
  Widget build(BuildContext context) {
    final status = order.status;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: status.color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            width: 70.w,
            height: 70.w,
            decoration: BoxDecoration(color: status.color, shape: BoxShape.circle),
            child: Icon(status.icon, color: Colors.white, size: 36.sp),
          ),
          SizedBox(height: 14.h),
          Text(
            status.label,
            style: getBoldStyle(fontSize: 20, color: status.color),
          ),
          SizedBox(height: 4.h),
          Text(
            'طلب #${order.displayNumber}',
            style: getRegularStyle(
              fontSize: 14,
              color: ColorManager.subtitleColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final OrderStatus status;
  const _Timeline({required this.status});

  @override
  Widget build(BuildContext context) {
    final flow = OrderStatus.flow;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          for (var i = 0; i < flow.length; i++)
            _TimelineStep(
              stage: flow[i],
              done: !status.isCancelled && i <= status.step,
              current: !status.isCancelled && i == status.step,
              isLast: i == flow.length - 1 && !status.isCancelled,
              color: status.color,
            ),
          if (status.isCancelled)
            _TimelineStep(
              stage: OrderStage.cancelled,
              done: true,
              current: true,
              isLast: true,
              color: status.color,
            ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final OrderStage stage;
  final bool done;
  final bool current;
  final bool isLast;
  final Color color;

  const _TimelineStep({
    required this.stage,
    required this.done,
    required this.current,
    required this.isLast,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = stage == OrderStage.cancelled ? ColorManager.error : color;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 32.w,
                height: 32.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? activeColor : Colors.grey.shade200,
                  boxShadow: current
                      ? [
                          BoxShadow(
                            color: activeColor.withValues(alpha: 0.35),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  OrderStatus.iconOf(stage),
                  size: 17.sp,
                  color: done ? Colors.white : Colors.grey.shade500,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2.w,
                    color: done && !current ? activeColor : Colors.grey.shade300,
                  ),
                ),
            ],
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 6.h, bottom: isLast ? 0 : 22.h),
              child: Text(
                OrderStatus.labelOf(stage),
                style: current
                    ? getBoldStyle(fontSize: 15, color: activeColor)
                    : getRegularStyle(
                        fontSize: 14,
                        color: done
                            ? ColorManager.titleColor
                            : ColorManager.subtitleColor,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  final OrderModel order;
  const _Details({required this.order});

  @override
  Widget build(BuildContext context) {
    final rows = <MapEntry<String, String>>[
      if (order.storeName != null && order.storeName!.isNotEmpty)
        MapEntry('المتجر', order.storeName!),
      if (order.itemsCount > 0) MapEntry('عدد المنتجات', '${order.itemsCount}'),
      if (order.createdAt != null)
        MapEntry('تاريخ الطلب', formatOrderDate(order.createdAt)),
      if (order.total != null)
        MapEntry('الإجمالي', '${formatPrice(order.total!)} ج.م'),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 20.h, color: Colors.grey.shade200),
            Row(
              children: [
                Text(
                  rows[i].key,
                  style: getRegularStyle(
                    fontSize: 13,
                    color: ColorManager.subtitleColor,
                  ),
                ),
                const Spacer(),
                Text(
                  rows[i].value,
                  style: getBoldStyle(
                    fontSize: 14,
                    color: ColorManager.titleColor,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
