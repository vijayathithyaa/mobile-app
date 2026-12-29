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

/// Workplace etiquette categories used for filtering on the dashboard.
enum EtiquetteCategory {
  all('All'),
  meetings('Meetings'),
  messaging('Messaging'),
  email('Email'),
  feedback('Feedback');

  const EtiquetteCategory(this.label);

  final String label;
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
