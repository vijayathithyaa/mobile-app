import 'package:flutter/material.dart';

/// Top-level navigation destinations in the FresherForge shell.
enum AppDestination {
  home(
    index: 0,
    label: 'Home',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
  ),
  guides(
    index: 1,
    label: 'Guides',
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore,
  ),
  doDont(
    index: 2,
    label: "Do/Don't",
    icon: Icons.rule_outlined,
    selectedIcon: Icons.rule,
  ),
  quizzes(
    index: 3,
    label: 'Quizzes',
    icon: Icons.quiz_outlined,
    selectedIcon: Icons.quiz,
  ),
  selfChecks(
    index: 4,
    label: 'Checks',
    icon: Icons.checklist_outlined,
    selectedIcon: Icons.checklist,
  );

  const AppDestination({
    required this.index,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final int index;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Workplace etiquette categories used across dashboard, guides, and rules.
enum EtiquetteCategory {
  all('all', 'All'),
  meetings('meetings', 'Meetings'),
  email('email', 'Email'),
  slack('slack', 'Slack'),
  feedback('feedback', 'Feedback');

  const EtiquetteCategory(this.key, this.label);

  final String key;
  final String label;

  static EtiquetteCategory fromKey(String key) {
    final normalized = key.trim().toLowerCase();
    return EtiquetteCategory.values.firstWhere(
      (c) => c.key == normalized,
      orElse: () => EtiquetteCategory.meetings,
    );
  }
}

/// Work-mode filters for freshers across different team arrangements.
enum WorkMode {
  all('all', 'All Modes', Icons.public_outlined),
  remote('remote', 'Remote', Icons.laptop_mac_outlined),
  hybrid('hybrid', 'Hybrid', Icons.swap_horiz_rounded),
  onsite('onsite', 'On-site', Icons.apartment_outlined),
  internship('internship', 'Internship', Icons.school_outlined);

  const WorkMode(this.key, this.label, this.icon);

  final String key;
  final String label;
  final IconData icon;

  static WorkMode fromKey(String key) {
    final normalized = key.trim().toLowerCase();
    return WorkMode.values.firstWhere(
      (m) => m.key == normalized,
      orElse: () => WorkMode.all,
    );
  }
}

/// Severity level framing how strongly an etiquette mistake impacts perception.
enum MistakeImpact {
  high('High impact'),
  medium('Common slip');

  const MistakeImpact(this.label);

  final String label;
}

/// Represents a common workplace etiquette mistake featured on the dashboard.
@immutable
class EtiquetteMistake {
  const EtiquetteMistake({
    required this.id,
    required this.title,
    required this.category,
    required this.impact,
    required this.mistakeSummary,
    required this.whyItMatters,
    required this.betterApproach,
  });

  final String id;
  final String title;
  final EtiquetteCategory category;
  final MistakeImpact impact;
  final String mistakeSummary;
  final String whyItMatters;
  final String betterApproach;
}

/// Metadata for the 4 quick-access feature cards on the home dashboard.
@immutable
class QuickModuleCardData {
  const QuickModuleCardData({
    required this.title,
    required this.subtitle,
    required this.countLabel,
    required this.icon,
    required this.destination,
    required this.accentColor,
  });

  final String title;
  final String subtitle;
  final String countLabel;
  final IconData icon;
  final AppDestination destination;
  final Color accentColor;
}

/// Selectable draft option for text roleplay rehearsal inside a guide.
@immutable
class RoleplayDraftOption {
  const RoleplayDraftOption({
    required this.label,
    required this.text,
    required this.isRecommended,
    required this.feedback,
  });

  final String label;
  final String text;
  final bool isRecommended;
  final String feedback;

  factory RoleplayDraftOption.fromJson(Map<String, dynamic> json) {
    return RoleplayDraftOption(
      label: json['label'] as String? ?? '',
      text: json['text'] as String? ?? '',
      isRecommended: json['isRecommended'] as bool? ?? false,
      feedback: json['feedback'] as String? ?? '',
    );
  }
}

/// Audio and text rehearsal data attached to a Situation Guide scenario.
@immutable
class RoleplayData {
  const RoleplayData({
    required this.prompt,
    required this.speakerRole,
    required this.speakerCue,
    required this.recommendedTone,
    required this.estimatedSeconds,
    required this.audioCueSteps,
    required this.sampleScript,
    required this.draftOptions,
    required this.toneKeywords,
  });

  final String prompt;
  final String speakerRole;
  final String speakerCue;
  final String recommendedTone;
  final int estimatedSeconds;
  final List<String> audioCueSteps;
  final String sampleScript;
  final List<RoleplayDraftOption> draftOptions;
  final List<String> toneKeywords;

  factory RoleplayData.fromJson(Map<String, dynamic> json) {
    final rawSteps = (json['audioCueSteps'] as List<dynamic>? ?? const []);
    final rawDrafts = (json['draftOptions'] as List<dynamic>? ?? const []);
    final rawKeywords = (json['toneKeywords'] as List<dynamic>? ?? const []);

    return RoleplayData(
      prompt: json['prompt'] as String? ?? '',
      speakerRole: json['speakerRole'] as String? ?? 'Colleague',
      speakerCue: json['speakerCue'] as String? ?? '',
      recommendedTone: json['recommendedTone'] as String? ?? 'Calm & clear',
      estimatedSeconds: json['estimatedSeconds'] as int? ?? 20,
      audioCueSteps: rawSteps.map((e) => e.toString()).toList(growable: false),
      sampleScript: json['sampleScript'] as String? ?? '',
      draftOptions: rawDrafts
          .whereType<Map<String, dynamic>>()
          .map(RoleplayDraftOption.fromJson)
          .toList(growable: false),
      toneKeywords:
          rawKeywords.map((e) => e.toString()).toList(growable: false),
    );
  }
}

/// JSON-backed workplace scenario for the Situation Guides module.
@immutable
class SituationGuide {
  const SituationGuide({
    required this.id,
    required this.title,
    required this.category,
    required this.workModes,
    required this.summary,
    required this.context,
    required this.rationale,
    required this.commonMistake,
    required this.betterResponse,
    required this.linkedChecklistId,
    required this.linkedChecklistLabel,
    required this.roleplay,
  });

  final String id;
  final String title;
  final EtiquetteCategory category;
  final List<WorkMode> workModes;
  final String summary;
  final String context;
  final String rationale;
  final String commonMistake;
  final String betterResponse;
  final String linkedChecklistId;
  final String linkedChecklistLabel;
  final RoleplayData roleplay;

  factory SituationGuide.fromJson(Map<String, dynamic> json) {
    final rawModes = (json['workModes'] as List<dynamic>? ?? const []);
    return SituationGuide(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: EtiquetteCategory.fromKey(json['category'] as String? ?? ''),
      workModes: rawModes
          .map((e) => WorkMode.fromKey(e.toString()))
          .toList(growable: false),
      summary: json['summary'] as String? ?? '',
      context: json['context'] as String? ?? '',
      rationale: json['rationale'] as String? ?? '',
      commonMistake: json['commonMistake'] as String? ?? '',
      betterResponse: json['betterResponse'] as String? ?? '',
      linkedChecklistId: json['linkedChecklistId'] as String? ?? '',
      linkedChecklistLabel: json['linkedChecklistLabel'] as String? ?? '',
      roleplay: RoleplayData.fromJson(
        (json['roleplay'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}

/// JSON-backed rule item for the Do/Don't List module.
@immutable
class DoDontRule {
  const DoDontRule({
    required this.id,
    required this.title,
    required this.category,
    required this.workModes,
    required this.isHighRisk,
    required this.doText,
    required this.dontText,
    required this.rationale,
  });

  final String id;
  final String title;
  final EtiquetteCategory category;
  final List<WorkMode> workModes;
  final bool isHighRisk;
  final String doText;
  final String dontText;
  final String rationale;

  factory DoDontRule.fromJson(Map<String, dynamic> json) {
    final rawModes = (json['workModes'] as List<dynamic>? ?? const []);
    return DoDontRule(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: EtiquetteCategory.fromKey(json['category'] as String? ?? ''),
      workModes: rawModes
          .map((e) => WorkMode.fromKey(e.toString()))
          .toList(growable: false),
      isHighRisk: json['isHighRisk'] as bool? ?? false,
      doText: json['doText'] as String? ?? '',
      dontText: json['dontText'] as String? ?? '',
      rationale: json['rationale'] as String? ?? '',
    );
  }
}
