import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:upgrader/upgrader.dart';

import '../resources/color_manager.dart';
import '../resources/styles_manager.dart';
import '../routes/app_navigator.dart';

/// Store-update prompt styled like the rest of Delibox.
class DeliboxUpgradeAlert extends UpgradeAlert {
  DeliboxUpgradeAlert({
    super.key,
    super.upgrader,
    super.navigatorKey,
    super.showIgnore = true,
    super.showLater = true,
    super.showReleaseNotes = true,
    super.child,
  });

  @override
  UpgradeAlertState createState() => _DeliboxUpgradeAlertState();
}

class _DeliboxUpgradeAlertState extends UpgradeAlertState {
  @override
  void onUserLater(BuildContext context, bool shouldPop) {
    // "Later" dismisses this store version, same as ignore, so the prompt
    // does not return on the next build, resume, or launch.
    widget.upgrader.saveIgnored();
    super.onUserLater(context, shouldPop);
    displayed = true;
  }

  @override
  void onUserIgnored(BuildContext context, bool shouldPop) {
    super.onUserIgnored(context, shouldPop);
    displayed = true;
  }

  @override
  void showTheDialog({
    Key? key,
    required BuildContext context,
    required String? title,
    required String message,
    required String? releaseNotes,
    required bool barrierDismissible,
    required UpgraderMessages messages,
  }) {
    final navContext = widget.navigatorKey?.currentContext;
    final dialogContext =
        (navContext != null && navContext.mounted) ? navContext : context;

    if (!dialogContext.mounted || AppNavigator.state == null) {
      // Don't leave [displayed] stuck true — retry when the navigator is ready.
      displayed = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || displayed) return;
        final retryContext = widget.navigatorKey?.currentContext;
        if (retryContext == null || !retryContext.mounted) return;
        checkVersion(context: retryContext);
      });
      return;
    }

    super.showTheDialog(
      key: key,
      context: dialogContext,
      title: title,
      message: message,
      releaseNotes: releaseNotes,
      barrierDismissible: barrierDismissible,
      messages: messages,
    );
  }

  @override
  Widget alertDialog(
    Key? key,
    String title,
    String message,
    String? releaseNotes,
    BuildContext context,
    bool cupertino,
    UpgraderMessages messages,
  ) {
    final blocked = widget.upgrader.blocked();
    final showLater = !blocked && widget.showLater;
    final showIgnore = !blocked && widget.showIgnore;
    final installed = widget.upgrader.currentInstalledVersion;
    final store = widget.upgrader.currentAppStoreVersion;
    final notes = (releaseNotes ?? '').trim();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        key: key,
        backgroundColor: Colors.white,
        insetPadding: EdgeInsets.symmetric(horizontal: 28.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 14.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64.w,
                height: 64.w,
                decoration: BoxDecoration(
                  color: ColorManager.gradientLight.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.system_update_rounded,
                  color: ColorManager.gradientDark,
                  size: 32.sp,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                title,
                key: const Key('upgrader.dialog.title'),
                textAlign: TextAlign.center,
                style: getBoldStyle(
                  fontSize: 18,
                  color: ColorManager.gradientDark,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                message,
                textAlign: TextAlign.center,
                style: getRegularStyle(
                  fontSize: 14,
                  color: ColorManager.subtitleColor,
                ),
              ),
              if (installed != null &&
                  store != null &&
                  installed.isNotEmpty &&
                  store.isNotEmpty) ...[
                SizedBox(height: 14.h),
                _VersionChange(from: installed, to: store),
              ],
              if (notes.isNotEmpty) ...[
                SizedBox(height: 14.h),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    messages.message(UpgraderMessage.releaseNotes) ?? '',
                    style: getBoldStyle(
                      fontSize: 13,
                      color: ColorManager.titleColor,
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: 96.h),
                  child: SingleChildScrollView(
                    child: Text(
                      notes,
                      textAlign: TextAlign.start,
                      style: getRegularStyle(
                        fontSize: 13,
                        color: ColorManager.subtitleColor,
                      ),
                    ),
                  ),
                ),
              ],
              SizedBox(height: 18.h),
              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: ColorManager.gradientDark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  onPressed: () =>
                      onUserUpdated(context, !widget.upgrader.blocked()),
                  child: Text(
                    messages.message(UpgraderMessage.buttonTitleUpdate) ??
                        'حدّث الآن',
                    style: getBoldStyle(fontSize: 15, color: Colors.white),
                  ),
                ),
              ),
              if (showLater)
                TextButton(
                  onPressed: () => onUserLater(context, true),
                  child: Text(
                    messages.message(UpgraderMessage.buttonTitleLater) ??
                        'لاحقاً',
                    style: getBoldStyle(
                      fontSize: 14,
                      color: ColorManager.gradientDark,
                    ),
                  ),
                ),
              if (showIgnore)
                TextButton(
                  onPressed: () => onUserIgnored(context, true),
                  child: Text(
                    messages.message(UpgraderMessage.buttonTitleIgnore) ??
                        'تجاهل',
                    style: getRegularStyle(fontSize: 13, color: Colors.grey),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VersionChange extends StatelessWidget {
  final String from;
  final String to;

  const _VersionChange({required this.from, required this.to});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7F5),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _VersionChip(label: from, highlighted: false),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Icon(
              Icons.arrow_forward_rounded,
              size: 18.sp,
              color: ColorManager.gradientLight,
            ),
          ),
          _VersionChip(label: to, highlighted: true),
        ],
      ),
    );
  }
}

class _VersionChip extends StatelessWidget {
  final String label;
  final bool highlighted;

  const _VersionChip({required this.label, required this.highlighted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: highlighted ? ColorManager.gradientDark : Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: highlighted ? null : Border.all(color: const Color(0xFFE1E8E4)),
      ),
      child: Text(
        label,
        style: getBoldStyle(
          fontSize: 13,
          color: highlighted ? Colors.white : ColorManager.titleColor,
        ),
      ),
    );
  }
}
