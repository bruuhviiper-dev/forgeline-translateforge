class TranslationRecord {
  final int? id;
  final String sourceText;
  final String resultText;
  final String sourceLang;
  final String targetLang;
  final DateTime createdAt;
  final bool isFavorite;

  const TranslationRecord({
    this.id,
    required this.sourceText,
    required this.resultText,
    required this.sourceLang,
    required this.targetLang,
    required this.createdAt,
    this.isFavorite = false,
  });

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'source_text':  sourceText,
    'result_text':  resultText,
    'source_lang':  sourceLang,
    'target_lang':  targetLang,
    'created_at':   createdAt.millisecondsSinceEpoch,
    'is_favorite':  isFavorite ? 1 : 0,
  };

  factory TranslationRecord.fromMap(Map<String, dynamic> m) => TranslationRecord(
    id:          m['id'] as int,
    sourceText:  m['source_text'] as String,
    resultText:  m['result_text'] as String,
    sourceLang:  m['source_lang'] as String,
    targetLang:  m['target_lang'] as String,
    createdAt:   DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
    isFavorite:  (m['is_favorite'] as int) == 1,
  );

  TranslationRecord copyWith({bool? isFavorite}) => TranslationRecord(
    id:          id,
    sourceText:  sourceText,
    resultText:  resultText,
    sourceLang:  sourceLang,
    targetLang:  targetLang,
    createdAt:   createdAt,
    isFavorite:  isFavorite ?? this.isFavorite,
  );
}
