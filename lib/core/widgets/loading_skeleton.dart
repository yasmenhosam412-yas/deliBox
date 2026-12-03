import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../resources/styles_manager.dart';

class AppSkeleton extends StatelessWidget {
  final Widget child;

  const AppSkeleton({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      ignoreContainers: true,
      effect: const ShimmerEffect(
        baseColor: Color(0xFFE4EEE8),
        highlightColor: Color(0xFFF8FBFA),
        duration: Duration(milliseconds: 1200),
      ),
      child: child,
    );
  }
}

class ProductGridSkeleton extends StatelessWidget {
  final int itemCount;

  const ProductGridSkeleton({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        itemCount: itemCount,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          childAspectRatio: 0.65,
        ),
        itemBuilder: (_, _) => const _ProductBone(),
      ),
    );
  }
}

class _ProductBone extends StatelessWidget {
  const _ProductBone();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE6EEEA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Bone(
              width: double.infinity,
              borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Bone.text(words: 2, fontSize: 14.sp),
                SizedBox(height: 8.h),
                Bone.text(words: 1, fontSize: 12.sp),
                SizedBox(height: 10.h),
                Bone(width: 72.w, height: 16.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StoreListSkeleton extends StatelessWidget {
  final int itemCount;

  const StoreListSkeleton({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
        itemCount: itemCount,
        separatorBuilder: (_, _) => SizedBox(height: 12.h),
        itemBuilder: (_, _) => const _StoreBone(),
      ),
    );
  }
}

class _StoreBone extends StatelessWidget {
  const _StoreBone();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE6EEEA)),
      ),
      child: Row(
        children: [
          Bone.square(
            size: 72.w,
            borderRadius: BorderRadius.circular(12.r),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Bone.text(words: 2, fontSize: 16.sp),
                SizedBox(height: 8.h),
                Bone.text(words: 3, fontSize: 12.sp),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ServiceCardsSkeleton extends StatelessWidget {
  const ServiceCardsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: Column(
        children: List.generate(3, (index) {
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Bone(
              width: double.infinity,
              height: 158.h,
              borderRadius: BorderRadius.circular(18.r),
            ),
          );
        }),
      ),
    );
  }
}

class InfoListSkeleton extends StatelessWidget {
  final int itemCount;

  const InfoListSkeleton({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
        itemCount: itemCount,
        separatorBuilder: (_, _) => SizedBox(height: 12.h),
        itemBuilder: (_, _) => const _InfoBone(),
      ),
    );
  }
}

class _InfoBone extends StatelessWidget {
  const _InfoBone();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE6EEEA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Bone.circle(size: 44.w),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'عنوان العنصر',
                  style: getBoldStyle(fontSize: 15, color: Colors.black),
                ),
                SizedBox(height: 6.h),
                Text(
                  'تفاصيل مختصرة تظهر أثناء التحميل',
                  style: getRegularStyle(fontSize: 13, color: Colors.black),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProductDetailsSkeleton extends StatelessWidget {
  const ProductDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: Column(
        children: [
          Bone(width: double.infinity, height: 280.h),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Bone.text(words: 3, fontSize: 24.sp),
                  SizedBox(height: 12.h),
                  Bone.text(words: 1, fontSize: 22.sp),
                  SizedBox(height: 18.h),
                  Bone.multiText(lines: 3, fontSize: 14.sp),
                  SizedBox(height: 24.h),
                  Bone.text(words: 1, fontSize: 16.sp),
                  SizedBox(height: 12.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: List.generate(
                      4,
                      (_) => Bone(
                        width: 88.w,
                        height: 36.h,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StoreScreenSkeleton extends StatelessWidget {
  const StoreScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Bone(width: double.infinity, height: 200.h),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Bone.text(words: 2, fontSize: 20.sp),
                SizedBox(height: 8.h),
                Bone.text(words: 3, fontSize: 13.sp),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              itemCount: 9,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 14.h,
                childAspectRatio: 0.82,
              ),
              itemBuilder: (_, _) => Column(
                children: [
                  Expanded(
                    child: Bone(
                      width: double.infinity,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Bone.text(words: 1, fontSize: 12.sp),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LoadMoreSkeleton extends StatelessWidget {
  const LoadMoreSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Bone(
          width: double.infinity,
          height: 72.h,
          borderRadius: BorderRadius.circular(16.r),
        ),
      ),
    );
  }
}
