import 'package:flutter/painting.dart';

import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/lead.dart';

/// Presentation mapping for a [LeadStage]: label, chip and avatar colors.
extension LeadStageStyle on LeadStage {
  String get label => switch (this) {
    LeadStage.contacted => AppStrings.stageContacted,
    LeadStage.newLead => AppStrings.stageNew,
    LeadStage.viewing => AppStrings.stageViewing,
    LeadStage.negotiating => AppStrings.stageNegotiating,
  };

  Color get chipBackground => switch (this) {
    LeadStage.contacted => AppColors.mintChip,
    LeadStage.newLead => AppColors.sandChip,
    LeadStage.viewing => AppColors.blueTint,
    LeadStage.negotiating => AppColors.mintChip,
  };

  Color get chipForeground => switch (this) {
    LeadStage.contacted => AppColors.secondary,
    LeadStage.newLead => AppColors.sandText,
    LeadStage.viewing => AppColors.blueText,
    LeadStage.negotiating => AppColors.secondary,
  };

  Color get avatarBackground => switch (this) {
    LeadStage.contacted => AppColors.mintChip,
    LeadStage.newLead => AppColors.sandTint,
    LeadStage.viewing => AppColors.blueTint,
    LeadStage.negotiating => AppColors.purpleTint,
  };

  Color get avatarForeground => switch (this) {
    LeadStage.contacted => AppColors.secondary,
    LeadStage.newLead => AppColors.sandText,
    LeadStage.viewing => AppColors.blueText,
    LeadStage.negotiating => AppColors.purpleText,
  };
}
