import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class HomeAdBanner {
  final String title;
  final String subtitle;
  final String? imageUrl;
  final String ctaLabel;
  final VoidCallback? onTap;

  const HomeAdBanner({
    required this.title,
    required this.subtitle,
    this.imageUrl,
    this.ctaLabel = 'اطلب الآن',
    this.onTap,
  });
}

/// البانر الترويجي في الصفحة الرئيسية الذي يدعم التشغيل التلقائي.
class HomePromoBanner extends StatefulWidget {
  final VoidCallback onOrderTap;
  final List<HomeAdBanner>? ads;

  /// المدة الزمنية بين كل إعلان والآخر.
  final Duration autoPlayInterval;

  const HomePromoBanner({
    super.key,
    required this.onOrderTap,
    this.ads,
    this.autoPlayInterval = const Duration(seconds: 4),
  });

  @override
  State<HomePromoBanner> createState() => _HomePromoBannerState();
}

class _HomePromoBannerState extends State<HomePromoBanner> {
  late final PageController _pageController;
  Timer? _timer;
  int _index = 0;

  List<HomeAdBanner> get _ads {
    final custom = widget.ads;
    if (custom != null && custom.isNotEmpty) return custom;
    return [
      // تم ربط هذا الإعلان بـ Custom Order (هاتلي)
      HomeAdBanner(
        title: 'أي حاجة في بالك؟ صورها وجيبهالك',
        subtitle: 'مشوار مستعجل أو طلب من أي مكان — مناديبنا جاهزون.',
        ctaLabel: 'اطلب الآن',
        onTap: widget.onOrderTap, // الربط المباشر مع صفحة الطلب الخاص
      ),
      const HomeAdBanner(
        title: 'توصيل سريع لباب بيتك',
        subtitle: 'اطلب من مطاعمك ومتاجرك المفضلة في دقائق.',
        ctaLabel: 'اطلب الآن',
      ),
      const HomeAdBanner(
        title: 'عروض يومية على طلبك',
        subtitle: 'تابع الخصومات الحصرية داخل التطبيق.',
        ctaLabel: 'اطلب الآن',
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoPlay();
  }

  @override
  void didUpdateWidget(covariant HomePromoBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ads != widget.ads ||
        oldWidget.autoPlayInterval != widget.autoPlayInterval) {
      _startAutoPlay();
    }
  }

  void _startAutoPlay() {
    _timer?.cancel();
    if (_ads.length < 2) return;
    _timer = Timer.periodic(widget.autoPlayInterval, (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_index + 1) % _ads.length;
      try {
        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      } catch (_) {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ads = _ads;

    return Column(
      children: [
        SizedBox(
          height: 168.h,
          width: double.infinity,
          child: PageView.builder(
            controller: _pageController,
            itemCount: ads.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) =>
                _AdSlide(
                  ad: ads[i],
                  fallbackTap: widget.onOrderTap,
                ),
          ),
        ),
        if (ads.length > 1) ...[
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(ads.length, (i) {
              final active = i == _index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                width: active ? 18.w : 7.w,
                height: 7.h,
                decoration: BoxDecoration(
                  color: active
                      ? ColorManager.gradientDark
                      : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(8.r),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _AdSlide extends StatelessWidget {
  final HomeAdBanner ad;
  final VoidCallback fallbackTap;

  const _AdSlide({required this.ad, required this.fallbackTap});

  @override
  Widget build(BuildContext context) {
    final hasImage = ad.imageUrl != null && ad.imageUrl!.trim().isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: ad.onTap ?? fallbackTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            gradient: hasImage
                ? null
                : const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                ColorManager.gradientDark,
                ColorManager.primaryGreen,
                ColorManager.gradientLight,
              ],
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (hasImage)
                  CachedNetworkImage(
                    imageUrl: ad.imageUrl!,
                    fit: BoxFit.cover,
                    memCacheWidth: 900,
                    placeholder: (_, _) =>
                        Container(
                          color: ColorManager.gradientDark,
                          alignment: Alignment.center,
                          child: const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    errorWidget: (_, _, _) =>
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [
                                ColorManager.gradientDark,
                                ColorManager.primaryGreen,
                              ],
                            ),
                          ),
                        ),
                  ),
                if (hasImage)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          Colors.black.withOpacity(0.65),
                          Colors.black.withOpacity(0.15),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DeliBox',
                        style: getBoldStyle(fontSize: 14, color: Colors.white),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        ad.title,
                        style: getBoldStyle(fontSize: 17, color: Colors.white),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        ad.subtitle,
                        style: getRegularStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.9),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          ad.ctaLabel,
                          style: getBoldStyle(
                            fontSize: 13,
                            color: ColorManager.gradientDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}