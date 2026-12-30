import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/source_chunk.dart';
class GeminiService {
  static const _base = 'https://generativelanguage.googleapis.com/v1beta/models/';
  Future<String> _call({required String apiKey, required String model, required String prompt}) async {
    if(apiKey.trim().isEmpty) throw Exception('أدخل مفتاح Gemini API من الإعدادات أولاً.');
    final uri=Uri.parse('$_base$model:generateContent?key=${Uri.encodeQueryComponent(apiKey.trim())}');
    final res=await http.post(uri,headers:{'Content-Type':'application/json'},body:jsonEncode({'contents':[{'role':'user','parts':[{'text':prompt}]}],'generationConfig':{'maxOutputTokens':1600}})).timeout(const Duration(seconds:60));
    if(res.statusCode!=200){String detail='';try{detail=jsonDecode(res.body)['error']?['message']?.toString()??'';}catch(_){}throw Exception('Gemini (${res.statusCode}): ${detail.isEmpty?'تحقق من المفتاح أو النموذج والإنترنت.':detail}');}
    final data=jsonDecode(res.body) as Map<String,dynamic>;final candidates=data['candidates'] as List?;
    if(candidates==null||candidates.isEmpty)throw Exception('لم يرجع Gemini إجابة.');
    final parts=candidates.first['content']?['parts'] as List? ?? [];
    return parts.map((p)=>p['text']??'').join('\n').trim();
  }
  String _sources(List<SourceChunk> chunks)=>chunks.map((s)=>'[المصدر: ${s.citation} | ${s.title} | ${s.ocrNeedsReview?'OCR يحتاج مراجعة':'نص الكتاب'}]\n${s.text}').join('\n\n');
  Future<bool> validateKey(String key,{String model='gemini-3.8-flash'}) async {try{return (await _call(apiKey:key,model:model,prompt:'اكتب كلمة تم')).isNotEmpty;}catch(_){return false;}}
  Future<String> nextQuestion({required String apiKey,required String model,required List<SourceChunk> sources,required bool examMode}) async {
    if(sources.isEmpty)return 'لم أعثر على نص مناسب في المصادر المحفوظة.';
    final style=examMode?'استخرج سؤالاً واحداً كما ورد في ورقة الامتحان قدر الإمكان، ولا تعِد صياغته ولا تخلط بين فروع مختلفة':'أنشئ سؤال تدريب واضحاً مستنداً إلى محتوى الكتاب';
    final prompt='أنت مدرس التربية الإسلامية للسادس الابتدائي في العراق. $style. اعتمد حصراً على المصادر المرفقة. لا تخترع معلومات أو سؤالاً غير موجود أو غير مدعوم. لا تعرض الإجابة. اكتب السؤال فقط ثم المصدر. تجاهل الكلمات المشوشة في OCR ولا تكمل النص الناقص بالتخمين.\nالمصادر:\n${_sources(sources)}';
    return _call(apiKey:apiKey,model:model,prompt:prompt);
  }
  Future<String> evaluate({required String apiKey,required String model,required String question,required String answer,required List<SourceChunk> sources}) async {
    final prompt='صحح إجابة طالب للسادس الابتدائي بالعراق. التزم بالمصادر فقط. قيّم المعنى لا التطابق الحرفي؛ فالكتاب يسمح بشرح الآيات بأسلوب الطالب مع حفظ المعنى. أجب بالترتيب: الحكم (صحيحة/ناقصة/غير صحيحة)، الدرجة التقديرية من 10، سبب الحكم، ما ينقصها، الجواب النموذجي، المصدر والصفحة أو السنة. إذا لم تكف المصادر قل ذلك ولا تخمّن.\nالسؤال: $question\nإجابة الطالب: $answer\nالمصادر:\n${_sources(sources)}';
    return _call(apiKey:apiKey,model:model,prompt:prompt);
  }
  Future<String> explain({required String apiKey,required String model,required String question,required List<SourceChunk> sources,bool solutionOnly=false}) async {
    final task=solutionOnly?'اعرض الحل النموذجي فقط مع مصدره':'اشرح السؤال والفكرة والجواب بلغة سهلة لطالب السادس';
    return _call(apiKey:apiKey,model:model,prompt='أنت مدرس للمادة. $task. استخدم المصادر حصراً، واذكر مصدر المعلومة. إذا لم تجد جواباً صريحاً فقل إن المصدر غير كافٍ.\nالسؤال: $question\nالمصادر:\n${_sources(sources)}');
  }
}
