import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/source_chunk.dart';
class SourceRepository {
  List<SourceChunk>? _cache;
  Future<List<SourceChunk>> load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/data/source_chunks.json');
    final list = jsonDecode(raw) as List;
    _cache = list.map((e) => SourceChunk.fromJson(e as Map<String,dynamic>)).toList();
    return _cache!;
  }
  List<SourceChunk> retrieve(List<SourceChunk> all, String query, {int limit = 8, bool examsOnly = false}) {
    final terms = _tokens(query);
    final scored = all.where((c) => !examsOnly || c.sourceType == 'exam').map((c) {
      final hay = _tokens('${c.title} ${c.section} ${c.text}');
      final overlap = terms.where(hay.contains).length;
      final score = overlap + (c.sourceType == 'textbook' ? 1 : 0);
      return (chunk:c, score:score);
    }).where((x) => x.score > 0).toList()..sort((a,b) => b.score.compareTo(a.score));
    return scored.take(limit).map((x) => x.chunk).toList();
  }
  Set<String> _tokens(String s) => s.toLowerCase().replaceAll(RegExp(r'[إأآٱ]'), 'ا').replaceAll('ى','ي').replaceAll('ة','ه').replaceAll(RegExp(r'[^\u0600-\u06FFa-z0-9\s]'), ' ').split(RegExp(r'\s+')).where((x) => x.length > 1).toSet();
}
