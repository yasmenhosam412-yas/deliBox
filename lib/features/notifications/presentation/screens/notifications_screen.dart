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

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ApiService _api = ApiService(DioClient().dio);

  bool _loading = true;
  String? _error;
  List<_NotificationItem> _items = const [];
  StreamSubscription<AppNotification>? _liveSub;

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
        ),
        ..._items.where((item) => item.id != event.id),
      ];
      _loading = false;
      _error = null;
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await _api.getNotifications();
      var data = response;
      for (var i = 0; i < 3 && data is Map; i++) {
        data = data['data'] ?? data['notifications'] ?? data;
        if (data is List) break;
      }

      final items = <_NotificationItem>[];
      if (data is List) {
        for (final raw in data.whereType<Map>()) {
          final map = Map<String, dynamic>.from(raw);
          final parsed = AppNotification.fromPayload(map);
          if (parsed == null) continue;
          items.add(
            _NotificationItem(
              id: parsed.id,
              title: parsed.title,
              body: parsed.body,
              isRead: map['read_at'] != null || map['is_read'] == true,
              createdAt: DateTime.tryParse(
                (map['created_at'] ?? map['createdAt'] ?? '').toString(),
              ),
            ),
          );
        }
      }

      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = ApiExceptionHandler.getErrorMessage(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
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
          child: Container(height: 1, color: const Color(0xFFE8EEEE)),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: ColorManager.gradientLight),
      );
    }

    if (_error != null) {
      return CustomErrorWidget(message: _error!, onRetry: _load);
    }

    if (_items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 64.sp,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 12.h),
            Text(
              'لا توجد إشعارات حالياً',
              style: getMediumStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: ColorManager.gradientDark,
      onRefresh: _load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
        itemCount: _items.length,
        separatorBuilder: (_, _) => SizedBox(height: 10.h),
        itemBuilder: (context, index) {
          final item = _items[index];
          return Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: item.isRead
                  ? Colors.white
                  : ColorManager.gradientLight.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: item.isRead
                    ? const Color(0xFFE8EEEE)
                    : ColorManager.gradientLight.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18.r,
                  backgroundColor: ColorManager.gradientDark.withValues(
                    alpha: 0.1,
                  ),
                  child: Icon(
                    Icons.notifications_rounded,
                    color: ColorManager.gradientDark,
                    size: 18.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: getBoldStyle(
                          fontSize: 14,
                          color: ColorManager.titleColor,
                        ),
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
                      if (item.createdAt != null) ...[
                        SizedBox(height: 6.h),
                        Text(
                          _formatDate(item.createdAt!),
                          style: getRegularStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}/${two(local.month)}/${two(local.day)}  ${two(local.hour)}:${two(local.minute)}';
  }
}

class _NotificationItem {
  final String id;
  final String title;
  final String body;
  final bool isRead;
  final DateTime? createdAt;

  const _NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    this.createdAt,
  });
}
