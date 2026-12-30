import 'package:shared_preferences/shared_preferences.dart';
class ProgressService {
  Future<void> record({required bool correct, required String topic}) async {
    final p=await SharedPreferences.getInstance();
    await p.setInt('answered', (p.getInt('answered')??0)+1);
    if(correct) await p.setInt('correct',(p.getInt('correct')??0)+1);
    await p.setInt('topic_${topic.hashCode}',(p.getInt('topic_${topic.hashCode}')??0)+(correct?1:0));
  }
  Future<Map<String,int>> stats() async { final p=await SharedPreferences.getInstance(); return {'answered':p.getInt('answered')??0,'correct':p.getInt('correct')??0}; }
}
