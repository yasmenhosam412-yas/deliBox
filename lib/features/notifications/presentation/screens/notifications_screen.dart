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
import '../../../../service/socket_service.dart';
import '../../../../service/unread_notifications_service.dart';
import '../../../orders/models/order_status.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ApiService _api = ApiService(DioClient().dio);
  final UnreadNotificationsService _unread =
      UnreadNotificationsService.instance;

  bool _loading = true;
  bool _loadingMore = false;
  bool _markingAll = false;
  String? _error;
  List<_NotificationItem> _items = const [];
  int _currentPage = 1;
  int _lastPage = 1;
  StreamSubscription<AppNotification>? _liveSub;

  bool get _hasMore => _currentPage < _lastPage;
  bool get _hasUnread => _items.any((item) => !item.isRead);

  @override
  void initState() {
    super.initState();
    NotificationSocketService().initNotificationSocket();
    _liveSub = NotificationSocketService().events.listen(_onLiveEvent);
    _load();
  }

  @override
  void dispose() {
    _liveSub?.cancel();
    super.dispose();
  }

  void _onLiveEvent(AppNotification event) {
    if (!mounted) return;
    setState(() {
      _items = [
        _NotificationItem(
          id: event.id,
          title: event.title,
          body: event.body,
          isRead: false,
          createdAt: DateTime.now(),
          orderId: event.orderId,
          status: event.status,
        ),
        ..._items.where((item) => item.id != event.id),
      ];
      _loading = false;
      _error = null;
    });
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final response = await _api.getNotifications(page: 1);
      final items = [
        for (final item in response.notifications)
          _NotificationItem(
            id: item.id,
            title: item.title,
            body: item.body,
            isRead: item.isRead,
            createdAt: item.createdAt,
            orderId: item.orderId,
            status: item.status,
          ),
      ];

      _unread.setCount(response.unreadCount);

      if (!mounted) return;
      setState(() {
        _items = items;
        _currentPage = response.currentPage;
        _lastPage = response.lastPage;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = ApiExceptionHandler.getErrorMessage(e);
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore) return;

    setState(() => _loadingMore = true);

    try {
      final nextPage = _currentPage + 1;
      final response = await _api.getNotifications(page: nextPage);
      final more = [
        for (final item in response.notifications)
          _NotificationItem(
            id: item.id,
            title: item.title,
            body: item.body,
            isRead: item.isRead,
            createdAt: item.createdAt,
            orderId: item.orderId,
            status: item.status,
          ),
      ];

      _unread.setCount(response.unreadCount);

      if (!mounted) return;
      setState(() {
        final seen = _items.map((item) => item.id).toSet();
        _items = [
          ..._items,
          ...more.where((item) => seen.add(item.id)),
        ];
        _currentPage = response.currentPage;
        _lastPage = response.lastPage;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  Future<void> _markAsRead(_NotificationItem item) async {
    if (item.isRead) return;

    setState(() {
      _items = [
        for (final entry in _items)
          if (entry.id == item.id) entry.copyWith(isRead: true) else entry,
      ];
    });

    final ok = await _unread.markAsRead(item.id);
    if (!ok && mounted) {
      setState(() {
        _items = [
          for (final entry in _items)
            if (entry.id == item.id) entry.copyWith(isRead: false) else entry,
        ];
      });
      await _unread.refresh();
    }
  }

  Future<void> _markAllAsRead() async {
    final unreadIds = [
      for (final item in _items)
        if (!item.isRead) item.id,
    ];
    if (unreadIds.isEmpty || _markingAll) return;

    setState(() {
      _markingAll = true;
      _items = [for (final item in _items) item.copyWith(isRead: true)];
    });

    await _unread.markAllAsRead(unreadIds);

    if (!mounted) return;
    setState(() => _markingAll = false);
    await _load(silent: true);
  }

  Future<void> _openOrder(_NotificationItem item) async {
    await _markAsRead(item);
    if (!mounted) return;

    final orderId = item.orderId;
    if (orderId == null) return;

    await Navigator.pushNamed(
      context,
      Routes.orderTracking,
      arguments: orderId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F4),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: ColorManager.gradientDark),
        title: Text(
          'الإشعارات',
          style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE5ECE8)),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const InfoListSkeleton();
    }

    if (_error != null) {
      return CustomErrorWidget(message: _error!, onRetry: _load);
    }

    if (_items.isEmpty) {
      return _EmptyNotifications(onRefresh: () => _load(silent: true));
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 200) {
          _loadMore();
        }
        return false;
      },
      child: RefreshIndicator(
        color: ColorManager.gradientDark,
        onRefresh: () => _load(silent: true),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16.w,
                4.h,
                16.w,
                28.h + MediaQuery.paddingOf(context).bottom + 80.h,
              ),
              sliver: SliverList.separated(
                itemCount: _items.length + (_hasMore || _loadingMore ? 1 : 0),
                separatorBuilder: (_, _) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  if (index >= _items.length) {
                    return const LoadMoreSkeleton();
                  }
                  return _NotificationCard(
                    item: _items[index],
                    onMarkRead: () => _markAsRead(_items[index]),
                    onView: _items[index].orderId == null
                        ? null
                        : () => _openOrder(_items[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return ValueListenableBuilder<int>(
      valueListenable: _unread.count,
      builder: (context, unread, _) {
        return Padding(
          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 10.h),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  ColorManager.gradientDark,
                  ColorManager.gradientDark.withValues(alpha: 0.88),
                  ColorManager.primaryGreen.withValues(alpha: 0.95),
                ],
              ),
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Row(
              children: [
                Container(
                  width: 42.w,
                  height: 42.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.notifications_active_rounded,
                    color: ColorManager.limeGreen,
                    size: 22.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        unread > 0
                            ? 'لديك $unread إشعار غير مقروء'
                            : 'لا توجد إشعارات جديدة',
                        style: getBoldStyle(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        unread > 0
                            ? 'اطّلع على تحديثات طلباتك'
                            : 'كل الإشعارات تمت قراءتها',
                        style: getRegularStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_hasUnread)
                  TextButton(
                    onPressed: _markingAll ? null : _markAllAsRead,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: _markingAll
                        ? SizedBox(
                            width: 16.w,
                            height: 16.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'قراءة الكل',
                            style: getBoldStyle(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final _NotificationItem item;
  final VoidCallback onMarkRead;
  final VoidCallback? onView;

  const _NotificationCard({
    required this.item,
    required this.onMarkRead,
    this.onView,
  });

  @override
  Widget build(BuildContext context) {
    final status = item.status == null || item.status!.isEmpty
        ? null
        : OrderStatus.parse(item.status);
    final accent = status?.color ?? ColorManager.gradientLight;
    final icon = status?.icon ?? Icons.notifications_rounded;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onMarkRead,
        borderRadius: BorderRadius.circular(18.r),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: item.isRead ? 0.03 : 0.06),
                blurRadius: item.isRead ? 8 : 14,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: item.isRead
                  ? const Color(0xFFE8EEEE)
                  : accent.withValues(alpha: 0.35),
            ),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 5.w,
                  decoration: BoxDecoration(
                    color: item.isRead
                        ? const Color(0xFFDDE5E1)
                        : accent,
                    borderRadius: BorderRadiusDirectional.only(
                      topStart: Radius.circular(18.r),
                      bottomStart: Radius.circular(18.r),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(12.w, 14.h, 12.w, 14.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 44.w,
                              height: 44.w,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              child: Icon(icon, color: accent, size: 22.sp),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          style: getBoldStyle(
                                            fontSize: 14,
                                            color: ColorManager.titleColor,
                                          ),
                                        ),
                                      ),
                                      if (!item.isRead)
                                        Container(
                                          width: 8.w,
                                          height: 8.w,
                                          margin: EdgeInsetsDirectional.only(
                                            start: 6.w,
                                          ),
                                          decoration: BoxDecoration(
                                            color: accent,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (item.body.isNotEmpty) ...[
                                    SizedBox(height: 4.h),
                                    Text(
                                      item.body,
                                      style: getRegularStyle(
                                        fontSize: 13,
                                        color: ColorManager.subtitleColor,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 14.sp,
                              color: Colors.grey.shade500,
                            ),
                            SizedBox(width: 4.w),
                            Expanded(
                              child: Text(
                                item.createdAt == null
                                    ? ''
                                    : _relativeTime(item.createdAt!),
                                style: getRegularStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                            if (status != null)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Text(
                                  status.label,
                                  style: getBoldStyle(
                                    fontSize: 10,
                                    color: accent,
                                  ),
                                ),
                              ),
                            if (onView != null) ...[
                              SizedBox(width: 8.w),
                              Material(
                                color: ColorManager.gradientDark,
                                borderRadius: BorderRadius.circular(10.r),
                                child: InkWell(
                                  onTap: onView,
                                  borderRadius: BorderRadius.circular(10.r),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 7.h,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.visibility_rounded,
                                          size: 15.sp,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 4.w),
                                        Text(
                                          'عرض',
                                          style: getBoldStyle(
                                            fontSize: 11,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _relativeTime(DateTime date) {
    final local = date.toLocal();
    final diff = DateTime.now().difference(local);

    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} د';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} س';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} يوم';

    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}/${two(local.month)}/${two(local.day)}  ${two(local.hour)}:${two(local.minute)}';
  }
}

class _EmptyNotifications extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const _EmptyNotifications({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: ColorManager.gradientDark,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 120.h),
          Center(
            child: Column(
              children: [
                Container(
                  width: 88.w,
                  height: 88.w,
                  decoration: BoxDecoration(
                    color: ColorManager.gradientDark.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_none_rounded,
                    size: 42.sp,
                    color: ColorManager.gradientDark.withValues(alpha: 0.55),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'لا توجد إشعارات حالياً',
                  style: getBoldStyle(
                    fontSize: 16,
                    color: ColorManager.titleColor,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'ستظهر هنا تحديثات الطلبات فور وصولها',
                  style: getRegularStyle(
                    fontSize: 13,
                    color: ColorManager.subtitleColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationItem {
  final String id;
  final String title;
  final String body;
  final bool isRead;
  final DateTime? createdAt;
  final int? orderId;
  final String? status;

  const _NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    this.createdAt,
    this.orderId,
    this.status,
  });

  _NotificationItem copyWith({bool? isRead}) {
    return _NotificationItem(
      id: id,
      title: title,
      body: body,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      orderId: orderId,
      status: status,
    );
  }
}
