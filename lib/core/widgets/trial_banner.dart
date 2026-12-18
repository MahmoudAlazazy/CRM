import 'package:material_ui/material_ui.dart';

import '../di/app_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../../features/settings/domain/billing_overview.dart';
import '../../features/settings/domain/usecases/get_billing_overview.dart';

/// The line a company sees everywhere once its trial is over: what still works,
/// and the one button that fixes it.
class TrialBanner extends StatefulWidget {
  const TrialBanner({this.onSubscribe, super.key});

  /// Opens the subscription screen; the header passes it down.
  final VoidCallback? onSubscribe;

  @override
  State<TrialBanner> createState() => _TrialBannerState();
}

class _TrialBannerState extends State<TrialBanner> {
  bool _ended = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  Future<void> _load() async {
    final AppDependencies? scope = AppScope.maybeOf(context);
    final GetBillingOverview? getBilling = scope?.getBillingOverview;
    if (getBilling == null) return;
    try {
      final BillingOverview overview = await getBilling();
      if (!mounted) return;
      setState(() {
        _ended = overview.isTrial && (overview.daysLeft ?? 1) <= 0;
      });
    } catch (_) {
      // No banner when the state cannot be read.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ended) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        0,
        AppSpacing.page,
        AppSpacing.xs,
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.sandTint,
        borderRadius: AppRadius.fieldBorder,
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.info_outline_rounded, size: 16, color: AppColors.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'التجربة خلصت. البيانات كلها موجودة وبتتقرأ عادي، بس الإضافة والتعديل بيتفتحوا بعد الاشتراك.',
              style: AppTypography.caption.copyWith(fontSize: 10.5),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: widget.onSubscribe,
            child: const Text('اشترك دلوقتي'),
          ),
        ],
      ),
    );
  }
}
