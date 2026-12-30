class SourceChunk {
  final String id, sourceType, year, title, section, text;
  final int page;
  final bool ocrNeedsReview;
  const SourceChunk({required this.id, required this.sourceType, required this.year, required this.page, required this.title, required this.section, required this.text, this.ocrNeedsReview = false});
  factory SourceChunk.fromJson(Map<String, dynamic> j) => SourceChunk(
    id: j['id'] ?? '', sourceType: j['sourceType'] ?? 'textbook', year: j['year'] ?? '',
    page: (j['page'] as num?)?.toInt() ?? 0, title: j['title'] ?? '', section: j['section'] ?? '',
    text: j['text'] ?? '', ocrNeedsReview: j['ocrNeedsReview'] == true,
  );
  String get citation => sourceType == 'textbook' ? 'كتاب التربية الإسلامية، صفحة $page' : 'الامتحان التمهيدي $year';
}
