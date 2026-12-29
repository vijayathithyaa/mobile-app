import 'dart:async';

import 'package:flutter/material.dart';

import '../models/etiquette_models.dart';
import '../theme/app_theme.dart';

enum _RehearsalMode { text, audio }

/// Interactive offline Text & Audio Roleplay Rehearsal panel inside a
/// Situation Guide detail page so freshers can practice tone before real calls.
class RoleplayRehearsalPanel extends StatefulWidget {
  const RoleplayRehearsalPanel({
    super.key,
    required this.roleplay,
  });

  final RoleplayData roleplay;

  @override
  State<RoleplayRehearsalPanel> createState() => _RoleplayRehearsalPanelState();
}

class _RoleplayRehearsalPanelState extends State<RoleplayRehearsalPanel> {
  _RehearsalMode _mode = _RehearsalMode.text;
  int? _selectedDraftIndex;
  final TextEditingController _replyController = TextEditingController();
  _ToneCheckResult? _toneResult;

  // Audio rehearsal timer state (offline pacing coach)
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isPlaying = false;
  final Set<int> _checkedAudioSelfChecks = <int>{};

  static const List<String> _audioSelfChecks = [
    'Paced calmly without rushing',
    'Kept the opening brief and direct',
    'Sounded collaborative, not defensive',
  ];

  @override
  void dispose() {
    _timer?.cancel();
    _replyController.dispose();
    super.dispose();
  }

  void _toggleAudioPlayback() {
    if (_isPlaying) {
      _timer?.cancel();
      setState(() => _isPlaying = false);
      return;
    }

    if (_elapsedSeconds >= widget.roleplay.estimatedSeconds) {
      _elapsedSeconds = 0;
    }

    setState(() => _isPlaying = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_elapsedSeconds + 1 >= widget.roleplay.estimatedSeconds) {
        timer.cancel();
        setState(() {
          _elapsedSeconds = widget.roleplay.estimatedSeconds;
          _isPlaying = false;
        });
      } else {
        setState(() => _elapsedSeconds += 1);
      }
    });
  }

  void _resetAudioPlayback() {
    _timer?.cancel();
    setState(() {
      _elapsedSeconds = 0;
      _isPlaying = false;
    });
  }

  void _evaluateTone() {
    final text = _replyController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _toneResult = const _ToneCheckResult(
          headline: 'Write a quick draft first',
          detail:
              'Type 1–2 sentences you might actually send or say, then check the tone.',
          isStrong: false,
        );
      });
      return;
    }

    final lower = text.toLowerCase();
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

    const defensivePhrases = [
      'nobody told me',
      'not my fault',
      'bad idea',
      'won\'t work',
      'whatever',
      'fine like this',
    ];
    final hasDefensive = defensivePhrases.any(lower.contains);

    final matchedKeywords = widget.roleplay.toneKeywords
        .where((kw) => lower.contains(kw.toLowerCase()))
        .toList();

    if (hasDefensive) {
      setState(() {
        _toneResult = const _ToneCheckResult(
          headline: 'Sounds slightly defensive',
          detail:
              'Try leading with acknowledgment or a shared goal before sharing your reason or pushback.',
          isStrong: false,
        );
      });
      return;
    }

    if (words < 5) {
      setState(() {
        _toneResult = const _ToneCheckResult(
          headline: 'Too brief — add context',
          detail:
              'One-word or super short replies can feel abrupt. Add a quick takeaway, ETA, or next step.',
          isStrong: false,
        );
      });
      return;
    }

    if (matchedKeywords.isNotEmpty && words <= 55) {
      setState(() {
        _toneResult = _ToneCheckResult(
          headline: 'Strong, respectful tone',
          detail:
              'Clear length ($words words) and hits helpful cues (${matchedKeywords.take(3).join(', ')}). Ready to rehearse out loud or send.',
          isStrong: true,
        );
      });
      return;
    }

    setState(() {
      _toneResult = _ToneCheckResult(
        headline: 'Solid start — tighten clarity',
        detail:
            'Your draft is $words words. Consider adding a clear next step or one cue like "${widget.roleplay.toneKeywords.take(2).join('" / "')}".',
        isStrong: words <= 45,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final rp = widget.roleplay;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.record_voice_over_outlined,
                    color: colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Roleplay Rehearsal',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    rp.recommendedTone,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<_RehearsalMode>(
              segments: const [
                ButtonSegment(
                  value: _RehearsalMode.text,
                  icon: Icon(Icons.chat_bubble_outline_rounded, size: 16),
                  label: Text('Text Reply'),
                ),
                ButtonSegment(
                  value: _RehearsalMode.audio,
                  icon: Icon(Icons.mic_none_rounded, size: 16),
                  label: Text('Audio Script'),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (selection) {
                final next = selection.first;
                if (next != _RehearsalMode.audio && _isPlaying) {
                  _timer?.cancel();
                  _isPlaying = false;
                }
                setState(() => _mode = next);
              },
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Prompt · ${rp.speakerRole}',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(rp.prompt, style: textTheme.bodySmall?.copyWith(height: 1.4)),
                  const SizedBox(height: 6),
                  Text(
                    '“${rp.speakerCue}”',
                    style: textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (_mode == _RehearsalMode.text)
              _buildTextRehearsal(context, rp)
            else
              _buildAudioRehearsal(context, rp),
          ],
        ),
      ),
    );
  }

  Widget _buildTextRehearsal(BuildContext context, RoleplayData rp) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final selectedDraft = _selectedDraftIndex != null &&
            _selectedDraftIndex! < rp.draftOptions.length
        ? rp.draftOptions[_selectedDraftIndex!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Compare sample drafts',
          style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < rp.draftOptions.length; i++)
              ChoiceChip(
                label: Text(rp.draftOptions[i].label),
                selected: _selectedDraftIndex == i,
                onSelected: (_) {
                  setState(() {
                    _selectedDraftIndex = i;
                    _replyController.text = rp.draftOptions[i].text;
                    _toneResult = null;
                  });
                },
              ),
          ],
        ),
        if (selectedDraft != null) ...[
          const SizedBox(height: 10),
          _FeedbackBanner(
            title: selectedDraft.isRecommended
                ? 'Recommended framing'
                : 'Watch out for this tone',
            body: selectedDraft.feedback,
            color: selectedDraft.isRecommended
                ? AppTheme.accentTeal
                : AppTheme.accentWarm,
            icon: selectedDraft.isRecommended
                ? Icons.check_circle_outline_rounded
                : Icons.warning_amber_rounded,
          ),
        ],
        const SizedBox(height: 14),
        TextField(
          controller: _replyController,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Practice your reply',
            hintText: 'Write what you would actually say or send...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            FilledButton.icon(
              onPressed: _evaluateTone,
              icon: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: const Text('Check tone'),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () {
                setState(() {
                  _replyController.clear();
                  _selectedDraftIndex = null;
                  _toneResult = null;
                });
              },
              child: const Text('Reset'),
            ),
          ],
        ),
        if (_toneResult != null) ...[
          const SizedBox(height: 10),
          _FeedbackBanner(
            title: _toneResult!.headline,
            body: _toneResult!.detail,
            color: _toneResult!.isStrong
                ? AppTheme.accentTeal
                : colorScheme.primary,
            icon: _toneResult!.isStrong
                ? Icons.verified_outlined
                : Icons.lightbulb_outline_rounded,
          ),
        ],
      ],
    );
  }

  Widget _buildAudioRehearsal(BuildContext context, RoleplayData rp) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final total = rp.estimatedSeconds <= 0 ? 1 : rp.estimatedSeconds;
    final progress = (_elapsedSeconds / total).clamp(0.0, 1.0);
    final stepCount = rp.audioCueSteps.length;
    final activeStepIndex = stepCount == 0
        ? -1
        : ((_elapsedSeconds / total) * stepCount).floor().clamp(0, stepCount - 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton.filled(
                    tooltip: _isPlaying ? 'Pause timer' : 'Start paced rehearsal',
                    onPressed: _toggleAudioPlayback,
                    icon: Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Speak aloud with paced cues',
                          style: textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 7,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${_elapsedSeconds}s/${total}s',
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Offline voice-script timer (no microphone recording).',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _resetAudioPlayback,
                    child: const Text('Restart'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Step-by-step delivery cues',
          style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < rp.audioCueSteps.length; i++) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: i == activeStepIndex && _elapsedSeconds > 0
                  ? colorScheme.primaryContainer.withValues(alpha: 0.7)
                  : colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: i == activeStepIndex && _elapsedSeconds > 0
                    ? colorScheme.primary.withValues(alpha: 0.45)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${i + 1}.',
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    rp.audioCueSteps[i],
                    style: textTheme.bodySmall?.copyWith(height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.accentTeal.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sample script to read aloud',
                style: textTheme.labelMedium?.copyWith(
                  color: AppTheme.accentTeal,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '“${rp.sampleScript}”',
                style: textTheme.bodySmall?.copyWith(height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Quick tone self-check',
          style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        for (var i = 0; i < _audioSelfChecks.length; i++)
          CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _checkedAudioSelfChecks.contains(i),
            onChanged: (checked) {
              setState(() {
                if (checked == true) {
                  _checkedAudioSelfChecks.add(i);
                } else {
                  _checkedAudioSelfChecks.remove(i);
                }
              });
            },
            title: Text(
              _audioSelfChecks[i],
              style: textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

class _ToneCheckResult {
  const _ToneCheckResult({
    required this.headline,
    required this.detail,
    required this.isStrong,
  });

  final String headline;
  final String detail;
  final bool isStrong;
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({
    required this.title,
    required this.body,
    required this.color,
    required this.icon,
  });

  final String title;
  final String body;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(body, style: textTheme.bodySmall?.copyWith(height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
