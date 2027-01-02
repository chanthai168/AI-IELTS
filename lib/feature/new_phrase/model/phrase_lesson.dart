import 'phrase_category.dart';

class PhraseLesson {
  const PhraseLesson({
    required this.category,
    required this.level,
    required this.domain,
    required this.term,
    required this.meaning,
    required this.usagePattern,
    required this.usageNote,
    required this.examples,
  });

  final PhraseCategory category;
  final String level;
  final String domain;
  final String term;
  final String meaning;
  final String usagePattern;
  final String usageNote;
  final List<PhraseExample> examples;
}

class PhraseExample {
  const PhraseExample({required this.text, required this.pattern});

  final String text;
  final String pattern;
}
