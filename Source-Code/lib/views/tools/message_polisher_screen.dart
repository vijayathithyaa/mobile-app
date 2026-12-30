import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/etiquette_models.dart';
import '../../services/message_polisher_service.dart';
import '../../theme/app_theme.dart';
import '../../viewmodels/do_dont_viewmodel.dart';
import '../../viewmodels/navigation_viewmodel.dart';

/// Interactive Email & Chat Polisher with tone presets, red-flag highlights,
/// and direct links back to matching Do/Don't rules.
class MessagePolisherScreen extends ConsumerStatefulWidget {
  const MessagePolisherScreen({super.key});

  @override
  ConsumerState<MessagePolisherScreen> createState() =>
      _MessagePolisherScreenState();
}

class _MessagePolisherScreenState extends ConsumerState<MessagePolisherScreen> {
  final TextEditingController _inputController = TextEditingController();
  PolisherTonePreset _preset = PolisherTonePreset.followUp;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = MessagePolisherService.analyze(
      input: _inputController.text,
      preset: _preset,
    );
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Email & Chat Polisher')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Tone preset',
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final preset in PolisherTonePreset.values)
                ChoiceChip(
                  label: Text(preset.label),
                  selected: _preset == preset,
                  onSelected: (_) => setState(() => _preset = preset),
                ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _inputController,
            maxLines: 4,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Paste or draft your message',
              hintText:
                  'Try: "Sorry to bother, just checking ASAP if you got a minute?"',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (result.flags.isNotEmpty) ...[
            Text(
              'Red flags detected (${result.flags.length})',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.accentWarm,
              ),
            ),
            const SizedBox(height: 8),
            for (final flag in result.flags) ...[
              Card(
                color: AppTheme.accentWarm.withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.flag_outlined,
                              color: AppTheme.accentWarm, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            '“${flag.phrase}”',
                            style: textTheme.titleSmall?.copyWith(
                              color: AppTheme.accentWarm,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(flag.reason, style: textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(
                        'Try: ${flag.suggestion}',
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () {
                          ref
                              .read(doDontViewModelProvider.notifier)
                              .focusFromSituation(
                                ruleId: flag.linkedRuleId,
                                situationTitle:
                                    'Polisher: “${flag.phrase}”',
                              );
                          ref
                              .read(navigationViewModelProvider.notifier)
                              .selectDestination(AppDestination.doDont);
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.rule_rounded, size: 16),
                        label: Text('Open rule: ${flag.linkedRuleLabel}'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ] else if (_inputController.text.trim().isNotEmpty) ...[
            Card(
              color: AppTheme.accentTeal.withValues(alpha: 0.1),
              child: const ListTile(
                leading: Icon(Icons.check_circle_outline_rounded,
                    color: AppTheme.accentTeal),
                title: Text('No red-flag phrasing detected'),
                subtitle: Text('Review the polished version below for tone.'),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Card(
            color: colorScheme.primaryContainer.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome_outlined,
                          color: colorScheme.primary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Polished Suggestion (${_preset.label})',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    result.polishedText,
                    style: textTheme.bodyMedium?.copyWith(height: 1.45),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(
                          ClipboardData(text: result.polishedText));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Polished message copied.'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copy rewrite'),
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
