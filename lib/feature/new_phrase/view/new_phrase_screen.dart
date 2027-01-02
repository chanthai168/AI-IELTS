import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_category.dart';
import 'package:myfirstapp/feature/new_phrase/service/phrase_content_service.dart';

class NewPhraseScreen extends StatefulWidget {
  const NewPhraseScreen({super.key});

  @override
  State<NewPhraseScreen> createState() => _NewPhraseScreenState();
}

class _NewPhraseScreenState extends State<NewPhraseScreen> {
  String _level = 'B1';
  String _domain = PhraseContentService.defaultDomain;

  static const _categories = <(PhraseCategory, IconData, String)>[
    (
      PhraseCategory.vocabulary,
      Icons.menu_book_outlined,
      'Build your vocabulary with useful words and natural examples.',
    ),
    (
      PhraseCategory.phrasalVerb,
      Icons.link_rounded,
      'Learn how common verb combinations are used in context.',
    ),
    (
      PhraseCategory.idiom,
      Icons.lightbulb_outline_rounded,
      'Understand expressions and when they sound natural.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('New Phrase')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Text(
              'Choose your level',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Lessons are tailored to your CEFR level.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              children: PhraseContentService.supportedLevels
                  .map(
                    (level) => ChoiceChip(
                      selectedColor: Colors.amber,
                      backgroundColor: colors.primary.withValues(alpha: 0.15),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 12,
                      ),
                      label: Text(level),
                      selected: _level == level,
                      onSelected: (_) => setState(() => _level = level),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 28),
            Text(
              'What would you like to learn?',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            for (final (category, icon, description) in _categories) ...[
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.pushNamed(
                    'new-phrase-lesson',
                    queryParameters: {
                      'category': category.storageKey,
                      'level': _level,
                      'domain': _domain,
                    },
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: colors.primaryContainer,
                          foregroundColor: colors.onPrimaryContainer,
                          child: Icon(icon),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                category.label,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                description,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 12),
            _DomainSelector(
              selectedDomain: _domain,
              onSelected: (domain) => setState(() => _domain = domain),
            ),
          ],
        ),
      ),
    );
  }
}

class _DomainSelector extends StatelessWidget {
  const _DomainSelector({
    required this.selectedDomain,
    required this.onSelected,
  });

  final String selectedDomain;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Practice domain',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: PhraseContentService.availableDomains.map((domain) {
                return ChoiceChip(
                  key: ValueKey('phrase-domain-$domain'),
                  selectedColor: colors.primary.withValues(alpha: 0.8),
                  backgroundColor: colors.primary.withValues(alpha: 0.15),
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 12,
                  ),
                  label: Text(domain),
                  selected: selectedDomain == domain,
                  onSelected: (_) => onSelected(domain),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
