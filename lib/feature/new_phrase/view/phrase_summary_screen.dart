import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_category.dart';
import 'package:myfirstapp/feature/new_phrase/service/phrase_content_service.dart';
import 'package:myfirstapp/feature/new_phrase/storage/phrase_learning_repository.dart';

class PhraseSummaryScreen extends StatefulWidget {
  const PhraseSummaryScreen({required this.repository, super.key});

  final PhraseLearningRepository repository;

  @override
  State<PhraseSummaryScreen> createState() => _PhraseSummaryScreenState();
}

class _PhraseSummaryScreenState extends State<PhraseSummaryScreen> {
  late Future<PhraseLearningSummary> _summaryFuture;

  @override
  void initState() {
    super.initState();
    _summaryFuture = widget.repository.summary();
  }

  void _reloadSummary() {
    setState(() {
      _summaryFuture = widget.repository.summary();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('New Phrase')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text(
              'Your learning journey',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'See what you have explored across phrase types, levels, and topics.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FutureBuilder<PhraseLearningSummary>(
              future: _summaryFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _SummaryError(
                    message: snapshot.error.toString(),
                    onRetry: _reloadSummary,
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                return _SummaryContent(summary: snapshot.requireData);
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const ValueKey('phrase-summary-start-learning'),
              onPressed: () async {
                await context.pushNamed('new-phrase-start');
                if (mounted) _reloadSummary();
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start learning'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryContent extends StatelessWidget {
  const _SummaryContent({required this.summary});

  final PhraseLearningSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final knownDomains = PhraseContentService.availableDomains.toSet();
    final extraDomains =
        summary.domainCounts.keys
            .where((domain) => !knownDomains.contains(domain))
            .toList()
          ..sort();
    final domains = [...PhraseContentService.availableDomains, ...extraDomains];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: colors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(
                  Icons.auto_stories_rounded,
                  size: 34,
                  color: colors.onPrimaryContainer,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${summary.totalCount}',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'unique items in your learning history',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        _SectionTitle(title: 'By phrase type'),
        const SizedBox(height: 8),
        for (final category in PhraseCategory.values)
          Card(
            child: ListTile(
              leading: Icon(_categoryIcon(category)),
              title: Text(category.label),
              trailing: Text(
                '${summary.categoryCounts[category] ?? 0}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        const SizedBox(height: 16),
        _SectionTitle(title: 'By English level'),
        const SizedBox(height: 8),
        _CountWrap(
          labels: PhraseContentService.supportedLevels
              .map((level) => '$level · ${summary.levelCounts[level] ?? 0}')
              .toList(),
        ),
        const SizedBox(height: 16),
        _SectionTitle(title: 'By domain'),
        const SizedBox(height: 8),
        _CountWrap(
          labels: domains
              .map((domain) => '$domain · ${summary.domainCounts[domain] ?? 0}')
              .toList(),
        ),
        if ((summary.domainCounts['Unassigned'] ?? 0) > 0) ...[
          const SizedBox(height: 8),
          Text(
            'Older saved items without a recorded domain are listed as Unassigned.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  IconData _categoryIcon(PhraseCategory category) => switch (category) {
    PhraseCategory.vocabulary => Icons.menu_book_outlined,
    PhraseCategory.phrasalVerb => Icons.link_rounded,
    PhraseCategory.idiom => Icons.lightbulb_outline_rounded,
  };
}

class _CountWrap extends StatelessWidget {
  const _CountWrap({required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 8,
          runSpacing: 4,
          children: labels.map((label) => Chip(label: Text(label))).toList(),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.w700),
  );
}

class _SummaryError extends StatelessWidget {
  const _SummaryError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Could not load your learning summary.'),
          const SizedBox(height: 8),
          Text(message),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}
