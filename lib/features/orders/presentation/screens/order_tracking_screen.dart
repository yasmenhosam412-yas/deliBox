import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_handler.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../service/api/api_service.dart';
import '../../../../service/pending_rating_service.dart';
import '../../../../service/socket_service.dart';
import '../../models/order_model.dart';
import '../../models/order_status.dart';
import '../../repositories/orders_repository.dart';
import '../widgets/order_card.dart' show formatOrderDate, formatPrice;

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
  OrderStatus? _pendingStatus;
  StreamSubscription<AppNotification>? _eventsSub;
  bool _loading = false;
  String? _error;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _order = widget.initialOrder;
    _eventsSub = NotificationSocketService().events.listen(_onStatusEvent);
    if (_order == null) {
      _loading = true;
      _loadOrder();
    }
  }

  Future<void> _loadOrder() async {
    final generation = ++_loadGeneration;
    if (!_loading && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final loaded = await _repository.getOrder(widget.orderId);
      if (!mounted || generation != _loadGeneration) return;
      if (loaded == null) {
        setState(() {
          _loading = false;
          _error = 'لم يتم العثور على الطلب';
        });
        return;
      }

      final pending = _pendingStatus;
      final order = pending != null && pending.replaces(loaded.status)
          ? loaded.copyWith(status: pending)
          : loaded;
      _pendingStatus = null;
      setState(() {
        _order = order;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _loading = false;
        _error = ApiExceptionHandler.getErrorMessage(e);
      });
    }
  }

  void _onStatusEvent(AppNotification event) {
    if (event.orderId != widget.orderId || event.status == null) return;
    final next = OrderStatus.parse(event.status);
    final order = _order;
    if (order == null) {
      final pending = _pendingStatus;
      if (pending == null || next.replaces(pending)) {
        _pendingStatus = next;
      }
      return;
    }
    if (!mounted || !next.replaces(order.status)) return;
    setState(() {
      _order = order.copyWith(status: next);
    });
  }

  @override
  void dispose() {
    _eventsSub?.cancel();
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
            'تفاصيل الطلب',
            style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
          ),
        ),
        body: SafeArea(
          top: false,
          child: order == null
              ? _loading
                  ? const InfoListSkeleton()
                  : CustomErrorWidget(
                      message: _error ?? 'تعذر تحميل الطلب',
                      onRetry: _loadOrder,
                    )
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 12.h),
                        children: [
                          _StatusHeader(order: order),
                          SizedBox(height: 16.h),
                          _Timeline(status: order.status),
                          SizedBox(height: 16.h),
                          _Details(order: order),
                        ],
                      ),
                    ),
                    ValueListenableBuilder<Set<int>>(
                      valueListenable: PendingRatingService.instance.ratedStores,
                      builder: (context, ratedStores, _) {
                        final storeId = order.storeId;
                        final placeRated =
                            storeId != null && ratedStores.contains(storeId);
                        if (order.isCustomOrder ||
                            order.status.stage != OrderStage.delivered ||
                            placeRated) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                Routes.rate,
                                arguments: {
                                  'orderId': order.id,
                                  'order': order,
                                  if (order.storeName != null &&
                                      order.storeName!.isNotEmpty)
                                    'storeName': order.storeName,
                                },
                              ),
                              icon: const Icon(Icons.star_rounded),
                              label: Text(
                                'تقييم الطلب',
                                style: getBoldStyle(
                                  fontSize: 15,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ColorManager.gradientDark,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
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

String? _orderTypeLabel(String? raw) {
  switch (raw) {
    case 'delivery':
      return 'توصيل';
    case 'pickup':
      return 'استلام';
    case 'custom_order':
    case 'custom':
      return 'هاتلي';
    default:
      return (raw == null || raw.isEmpty) ? null : raw;
  }
}

String? _paymentLabel(String? raw) {
  switch (raw) {
    case 'cash_on_delivery':
      return 'الدفع عند الاستلام';
    case 'card':
    case 'online':
    case 'visa':
      return 'دفع إلكتروني';
    default:
      return (raw == null || raw.isEmpty) ? null : raw;
  }
}

String? _paymentStatusLabel(String? raw) {
  switch (raw) {
    case 'pending':
      return 'قيد الانتظار';
    case 'paid':
      return 'مدفوع';
    case 'failed':
      return 'فشل الدفع';
    default:
      return (raw == null || raw.isEmpty) ? null : raw;
  }
}

class _Details extends StatelessWidget {
  final OrderModel order;
  const _Details({required this.order});

  @override
  Widget build(BuildContext context) {
    final rows = <MapEntry<String, String>>[
      if (order.itemsSummary != null && order.itemsSummary!.isNotEmpty)
        MapEntry('المنتجات', order.itemsSummary!),
      if (order.itemsCount > 0) MapEntry('عدد المنتجات', '${order.itemsCount}'),
      if (order.storeName != null && order.storeName!.isNotEmpty)
        MapEntry('المتجر', order.storeName!),
      if (order.addressSummary != null && order.addressSummary!.isNotEmpty)
        MapEntry('العنوان', order.addressSummary!),
      if (_orderTypeLabel(order.orderType) != null)
        MapEntry('نوع الطلب', _orderTypeLabel(order.orderType)!),
      if (order.subtotal != null)
        MapEntry('المجموع', '${formatPrice(order.subtotal!)} ج.م'),
      if (order.deliveryFee != null)
        MapEntry('رسوم التوصيل', '${formatPrice(order.deliveryFee!)} ج.م'),
      if (order.total != null)
        MapEntry('الإجمالي', '${formatPrice(order.total!)} ج.م'),
      if (_paymentLabel(order.paymentMethod) != null)
        MapEntry('طريقة الدفع', _paymentLabel(order.paymentMethod)!),
      if (_paymentStatusLabel(order.paymentStatus) != null)
        MapEntry('حالة الدفع', _paymentStatusLabel(order.paymentStatus)!),
      if (order.createdAt != null)
        MapEntry('تاريخ الطلب', formatOrderDate(order.createdAt)),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rows[i].key,
                  style: getRegularStyle(
                    fontSize: 13,
                    color: ColorManager.subtitleColor,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    rows[i].value,
                    textAlign: TextAlign.end,
                    style: getBoldStyle(
                      fontSize: 14,
                      color: ColorManager.titleColor,
                    ),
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
