import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../data/budget_catalog.dart';

class BudgetFinderScreen extends StatefulWidget {
  const BudgetFinderScreen({super.key});

  @override
  State<BudgetFinderScreen> createState() => _BudgetFinderScreenState();
}

class _BudgetFinderScreenState extends State<BudgetFinderScreen> {
  final _budgetController = TextEditingController();
  BudgetService _service = BudgetService.meal;
  List<BudgetPick>? _results;
  double? _budget;

  static const _quickBudgets = <int>[50, 100, 150, 250];

  /// Clears the floating bar, then leaves a gap under the last item.
  double _bottomSpace(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    final nav = inset >= 90 ? inset : inset + 120.h;
    return nav + 28.h;
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  void _search() {
    final budget = _readBudget(_budgetController.text);
    if (budget == null || budget <= 0) {
      UiUtils.showSnackBarWarning(context, 'أدخل ميزانية أكبر من صفر');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _budget = budget;
      _results = picksFor(service: _service, budget: budget);
    });
  }

  double? _readBudget(String raw) {
    final normalized = _westernDigits(raw).replaceAll(',', '.').trim();
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  String _westernDigits(String raw) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    final buffer = StringBuffer();
    for (final char in raw.split('')) {
      final arabicIndex = arabic.indexOf(char);
      if (arabicIndex >= 0) {
        buffer.write(arabicIndex);
        continue;
      }
      final persianIndex = persian.indexOf(char);
      if (persianIndex >= 0) {
        buffer.write(persianIndex);
        continue;
      }
      buffer.write(char);
    }
    return buffer.toString();
  }

  void _openPick(BudgetPick pick) {
    final budget = _budget;
    if (budget == null) return;
    final left = budget - pick.price;

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            12.h,
            20.w,
            _bottomSpace(sheetContext),
          ),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  pick.name,
                  style: getBoldStyle(
                    fontSize: 18,
                    color: ColorManager.gradientDark,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  pick.place,
                  style: getRegularStyle(
                    fontSize: 13,
                    color: ColorManager.subtitleColor,
                  ),
                ),
                SizedBox(height: 14.h),
                Text(
                  formatMoney(pick.price),
                  style: getBoldStyle(
                    fontSize: 22,
                    color: ColorManager.primaryGreen,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'يتبقى من ميزانيتك ${formatMoney(left)}',
                  style: getMediumStyle(
                    fontSize: 14,
                    color: ColorManager.gradientDark,
                  ),
                ),
                SizedBox(height: 18.h),
                CustomButton(
                  text: 'حسناً',
                  backgroundColor: ColorManager.gradientDark,
                  textColor: Colors.white,
                  onPressed: () => Navigator.pop(sheetContext),
                ),
              ],
            ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final budget = _budget;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: ColorManager.gradientDark),
        title: Text(
          'حسب ميزانيتك',
          style: getBoldStyle(fontSize: 18, color: ColorManager.gradientDark),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, _bottomSpace(context)),
        children: [
          Text(
            'اختر الخدمة وأدخل المبلغ، ونعرض لك ما يناسبه.',
            style: getRegularStyle(
              fontSize: 13,
              color: ColorManager.subtitleColor,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            'الخدمة',
            style: getBoldStyle(fontSize: 14, color: ColorManager.gradientDark),
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final service in BudgetService.values)
                ChoiceChip(
                  label: Text(service.label),
                  avatar: Icon(
                    service.icon,
                    size: 18.sp,
                    color: _service == service
                        ? Colors.white
                        : ColorManager.gradientDark,
                  ),
                  selected: _service == service,
                  showCheckmark: false,
                  labelStyle: getBoldStyle(
                    fontSize: 13,
                    color: _service == service
                        ? Colors.white
                        : ColorManager.gradientDark,
                  ),
                  selectedColor: ColorManager.gradientDark,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: _service == service
                        ? ColorManager.gradientDark
                        : const Color(0xFFE8EEEE),
                  ),
                  onSelected: (_) => setState(() => _service = service),
                ),
            ],
          ),
          SizedBox(height: 18.h),
          Text(
            'الميزانية',
            style: getBoldStyle(fontSize: 14, color: ColorManager.gradientDark),
          ),
          SizedBox(height: 10.h),
          TextField(
            controller: _budgetController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹.,]')),
            ],
            style: getMediumStyle(fontSize: 16, color: ColorManager.titleColor),
            decoration: InputDecoration(
              hintText: 'مثال: 100',
              hintStyle: getRegularStyle(
                fontSize: 14,
                color: ColorManager.subtitleColor,
              ),
              suffixText: 'ج.م',
              suffixStyle: getBoldStyle(
                fontSize: 14,
                color: ColorManager.gradientDark,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 14.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: Color(0xFFE8EEEE)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: Color(0xFFE8EEEE)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: ColorManager.gradientDark),
              ),
            ),
            onSubmitted: (_) => _search(),
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 8.w,
            children: [
              for (final amount in _quickBudgets)
                ActionChip(
                  label: Text(formatMoney(amount)),
                  labelStyle: getMediumStyle(
                    fontSize: 12,
                    color: ColorManager.gradientDark,
                  ),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFE8EEEE)),
                  onPressed: () {
                    _budgetController.text = amount.toString();
                    _search();
                  },
                ),
            ],
          ),
          SizedBox(height: 18.h),
          CustomButton(
            text: 'اعرض المناسب',
            backgroundColor: ColorManager.gradientDark,
            textColor: Colors.white,
            onPressed: _search,
          ),
          if (results != null && budget != null) ...[
            SizedBox(height: 22.h),
            _ResultsHeader(
              service: _service,
              budget: budget,
              count: results.length,
            ),
            SizedBox(height: 12.h),
            if (results.isEmpty)
              _EmptyResults(service: _service)
            else
              for (var i = 0; i < results.length; i++) ...[
                _PickCard(
                  pick: results[i],
                  closest: i == 0,
                  onTap: () => _openPick(results[i]),
                ),
                SizedBox(height: 10.h),
              ],
          ],
        ],
      ),
    );
  }
}

class _ResultsHeader extends StatelessWidget {
  final BudgetService service;
  final double budget;
  final int count;

  const _ResultsHeader({
    required this.service,
    required this.budget,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final title = count == 0
        ? 'لا توجد نتائج'
        : '$count ${count == 1 ? 'خيار' : 'خيارات'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark),
        ),
        SizedBox(height: 2.h),
        Text(
          '${service.label} ضمن ${formatMoney(budget)}',
          style: getRegularStyle(
            fontSize: 13,
            color: ColorManager.subtitleColor,
          ),
        ),
      ],
    );
  }
}

class _EmptyResults extends StatelessWidget {
  final BudgetService service;

  const _EmptyResults({required this.service});

  @override
  Widget build(BuildContext context) {
    final lowest = cheapestPrice(service);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 22.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFE8EEEE)),
      ),
      child: Column(
        children: [
          Icon(
            service.icon,
            color: ColorManager.gradientDark,
            size: 32.sp,
          ),
          SizedBox(height: 10.h),
          Text(
            'لا يوجد شيء ضمن هذه الميزانية',
            textAlign: TextAlign.center,
            style: getBoldStyle(fontSize: 14, color: ColorManager.gradientDark),
          ),
          if (lowest != null) ...[
            SizedBox(height: 6.h),
            Text(
              'أقل ${service.label} يبدأ من ${formatMoney(lowest)}',
              textAlign: TextAlign.center,
              style: getRegularStyle(
                fontSize: 13,
                color: ColorManager.subtitleColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PickCard extends StatelessWidget {
  final BudgetPick pick;
  final bool closest;
  final VoidCallback onTap;

  const _PickCard({
    required this.pick,
    required this.closest,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: closest
                  ? ColorManager.primaryGreen
                  : const Color(0xFFE8EEEE),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ColorManager.gradientLight.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  pick.service.icon,
                  color: ColorManager.gradientDark,
                  size: 22.sp,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pick.name,
                      style: getBoldStyle(
                        fontSize: 14,
                        color: ColorManager.gradientDark,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      pick.place,
                      style: getRegularStyle(
                        fontSize: 12,
                        color: ColorManager.subtitleColor,
                      ),
                    ),
                    if (closest) ...[
                      SizedBox(height: 4.h),
                      Text(
                        'الأقرب لميزانيتك',
                        style: getMediumStyle(
                          fontSize: 11,
                          color: ColorManager.primaryGreen,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Text(
                formatMoney(pick.price),
                style: getBoldStyle(
                  fontSize: 14,
                  color: ColorManager.gradientDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
