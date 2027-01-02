enum PhraseCategory {
  vocabulary('Vocabulary'),
  phrasalVerb('Phrasal verb'),
  idiom('Idiom');

  const PhraseCategory(this.label);

  final String label;

  String get storageKey => switch (this) {
    PhraseCategory.vocabulary => 'vocabulary',
    PhraseCategory.phrasalVerb => 'phrasal_verb',
    PhraseCategory.idiom => 'idiom',
  };
}
