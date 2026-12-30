import 'package:flutter/foundation.dart';

enum PolisherTonePreset {
  followUp('Follow-up'),
  politeDecline('Polite decline'),
  clarityRequest('Clarity request');

  const PolisherTonePreset(this.label);
  final String label;
}

@immutable
class RedFlagMatch {
  const RedFlagMatch({
    required this.phrase,
    required this.reason,
    required this.suggestion,
    required this.linkedRuleId,
    required this.linkedRuleLabel,
  });

  final String phrase;
  final String reason;
  final String suggestion;
  final String linkedRuleId;
  final String linkedRuleLabel;
}

@immutable
class PolisherResult {
  const PolisherResult({
    required this.flags,
    required this.polishedText,
  });

  final List<RedFlagMatch> flags;
  final String polishedText;
}

/// Offline rule-based Email & Chat Polisher mapping red-flag phrasing directly
/// back to FresherForge Do/Don't rules.
abstract final class MessagePolisherService {
  static const List<_FlagRule> _rules = [
    _FlagRule(
      pattern: 'just checking',
      reason: 'Can sound passive or vague about what you actually need.',
      suggestion: 'State the deliverable and the target date clearly.',
      linkedRuleId: 'dd_email_ownership',
      linkedRuleLabel: 'Email Tone & Proactive Updates',
    ),
    _FlagRule(
      pattern: 'sorry to bother',
      reason: 'Over-apologizing undermines confidence for normal team questions.',
      suggestion: 'Lead with a quick greeting and appreciation instead.',
      linkedRuleId: 'dd_slack_async',
      linkedRuleLabel: 'Async Messaging & No-Hello',
    ),
    _FlagRule(
      pattern: 'got a minute',
      reason: 'Creates a double interruption without explaining urgency.',
      suggestion: 'Put your context and exact ask in one message.',
      linkedRuleId: 'dd_slack_async',
      linkedRuleLabel: 'Async Messaging & No-Hello',
    ),
    _FlagRule(
      pattern: 'you forgot',
      reason: 'Sounds accusatory and triggers defensiveness.',
      suggestion: 'Focus on the missing item and the shared goal.',
      linkedRuleId: 'dd_meeting_disagree',
      linkedRuleLabel: 'Constructive Meeting Voice',
    ),
    _FlagRule(
      pattern: 'asap',
      reason: 'Creates stress without specifying a real deadline.',
      suggestion: 'Give a concrete time window (e.g., "by 4 PM Tuesday").',
      linkedRuleId: 'dd_slack_boundaries',
      linkedRuleLabel: 'Channel Etiquette & Boundaries',
    ),
    _FlagRule(
      pattern: 'reply all',
      reason: 'Reminds recipients to trim wide email threads when personal.',
      suggestion: 'Switch to Reply (sender only) for 1:1 confirmations.',
      linkedRuleId: 'dd_email_recipients',
      linkedRuleLabel: 'Email Recipients & Subject Clarity',
    ),
    _FlagRule(
      pattern: "i can't",
      reason: 'A blunt refusal closes the conversation without offering options.',
      suggestion: 'Share your current priority and suggest an alternative time.',
      linkedRuleId: 'dd_email_ownership',
      linkedRuleLabel: 'Email Tone & Proactive Updates',
    ),
  ];

  static PolisherResult analyze({
    required String input,
    required PolisherTonePreset preset,
  }) {
    final trimmed = input.trim();
    final lower = trimmed.toLowerCase();
    final flags = <RedFlagMatch>[];

    if (trimmed.isNotEmpty) {
      if (lower == 'hi' || lower == 'hey' || lower == 'hello') {
        flags.add(const RedFlagMatch(
          phrase: 'Bare greeting',
          reason: 'Forces the teammate to reply just to learn what you need.',
          suggestion: 'Bundle greeting, context, and question into one ping.',
          linkedRuleId: 'dd_slack_async',
          linkedRuleLabel: 'Async Messaging & No-Hello',
        ));
      } else if (lower == 'ok' || lower == 'okay' || lower == 'k') {
        flags.add(const RedFlagMatch(
          phrase: 'Bare "ok"',
          reason: 'Can feel dismissive after detailed feedback or instructions.',
          suggestion: 'Acknowledge briefly and confirm your next step.',
          linkedRuleId: 'dd_feedback_coachable',
          linkedRuleLabel: 'Receiving Feedback Gracefully',
        ));
      }

      for (final rule in _rules) {
        if (lower.contains(rule.pattern)) {
          flags.add(RedFlagMatch(
            phrase: rule.pattern,
            reason: rule.reason,
            suggestion: rule.suggestion,
            linkedRuleId: rule.linkedRuleId,
            linkedRuleLabel: rule.linkedRuleLabel,
          ));
        }
      }
    }

    final polished = switch (preset) {
      PolisherTonePreset.followUp => trimmed.isEmpty
          ? 'Hi [Name], following up on [topic] so we stay on track for [date]. No rush tonight — let me know if anything is blocked on my side.'
          : 'Hi [Name], following up on: "$trimmed" — could you share a quick update or confirm the target time so I can plan my next step?',
      PolisherTonePreset.politeDecline => trimmed.isEmpty
          ? 'Thanks for thinking of me! I am currently focused on [priority] through [day]. Would [alternative day] work, or should I loop in a teammate?'
          : 'Thanks for asking! I am at capacity on current commitments today, so I cannot take on "$trimmed" right now. Would tomorrow work, or would you like to reprioritize?',
      PolisherTonePreset.clarityRequest => trimmed.isEmpty
          ? 'Hi [Name], to make sure I deliver the right thing: is the priority [option A] or [option B]? I have already checked [source] and appreciate a quick pointer.'
          : 'Hi [Name], quick clarity check on: "$trimmed" — could you confirm the expected format and deadline? Happy to share a draft once aligned.',
    };

    return PolisherResult(flags: flags, polishedText: polished);
  }
}

class _FlagRule {
  const _FlagRule({
    required this.pattern,
    required this.reason,
    required this.suggestion,
    required this.linkedRuleId,
    required this.linkedRuleLabel,
  });

  final String pattern;
  final String reason;
  final String suggestion;
  final String linkedRuleId;
  final String linkedRuleLabel;
}
