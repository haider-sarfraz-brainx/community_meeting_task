import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../services/ai_assistant_service.dart';

class BriefProvider extends ChangeNotifier {
  BriefProvider({AiAssistantService? ai}) : _ai = ai ?? AiAssistantService();

  final AiAssistantService _ai;

  String? fileName;
  String? briefText;
  bool loading = false;
  String? error;
  Map<String, dynamic>? resultJson;
  String? lastResponseId;
  final Map<String, String> questionAnswers = {};

  List<String> get questions {
    final jsonObj = resultJson;
    if (jsonObj == null) return const [];
    final q = jsonObj['questions'];
    if (q is! List) return const [];
    return q.whereType<String>().toList(growable: false);
  }

  bool get hasQuestions => questions.isNotEmpty;

  String? get briefPreview {
    final text = briefText;
    if (text == null) return null;
    if (text.length <= 4000) return text;
    return '${text.substring(0, 4000)}\n\n... (truncated)';
  }

  String? get resultPrettyJson {
    final jsonObj = resultJson;
    if (jsonObj == null) return null;
    return const JsonEncoder.withIndent('  ').convert(jsonObj);
  }

  Future<void> pickBriefFile() async {
    error = null;
    resultJson = null;
    notifyListeners();

    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['txt'],
      withData: true,
    );
    if (res == null) return;

    final file = res.files.single;
    final bytes = file.bytes;
    if (bytes == null) {
      error = 'Unable to read file contents. Please try another file.';
      notifyListeners();
      return;
    }

    final text = String.fromCharCodes(bytes).trim();
    fileName = file.name;
    briefText = text;
    error = null;
    resultJson = null;
    notifyListeners();
  }

  Future<void> generate() async {
    final brief = briefText;
    if (brief == null || brief.isEmpty) {
      error = 'Please select a non-empty .txt brief first.';
      notifyListeners();
      return;
    }

    loading = true;
    error = null;
    resultJson = null;
    notifyListeners();

    try {
      final res = await _ai.transformBriefToTasks(briefText: brief);
      lastResponseId = res.responseId;
      resultJson = res.json;
      syncQuestionAnswersFromResult();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void syncQuestionAnswersFromResult() {
    for (final q in questions) {
      questionAnswers.putIfAbsent(q, () => '');
    }
    final existing = questionAnswers.keys.toList();
    for (final k in existing) {
      if (!questions.contains(k)) {
        questionAnswers.remove(k);
      }
    }
    notifyListeners();
  }

  void setAnswer(String question, String answer) {
    questionAnswers[question] = answer;
    notifyListeners();
  }

  Future<void> regenerateWithAnswers() async {
    final brief = briefText;
    if (brief == null || brief.isEmpty) {
      error = 'Missing brief. Please select a brief first.';
      notifyListeners();
      return;
    }

    final prevId = lastResponseId;
    if (prevId == null || prevId.isEmpty) {
      error = 'Missing previous AI response. Please generate first.';
      notifyListeners();
      return;
    }

    loading = true;
    error = null;
    resultJson = null;
    notifyListeners();

    final answered = <Map<String, String>>[];
    questionAnswers.forEach((q, a) {
      final trimmed = a.trim();
      if (trimmed.isNotEmpty) {
        answered.add({'q': q, 'a': trimmed});
      }
    });

    final buffer = StringBuffer()
      ..writeln('Clarifications (Q&A):');

    if (answered.isEmpty) {
      buffer.writeln('- No answers provided yet.');
    } else {
      for (final qa in answered) {
        buffer.writeln('- Q: ${qa['q']}');
        buffer.writeln('  A: ${qa['a']}');
      }
    }

    try {
      final res = await _ai.transformBriefToTasks(
        briefText: buffer.toString(),
        previousResponseId: prevId,
      );
      lastResponseId = res.responseId;
      resultJson = res.json;
      syncQuestionAnswersFromResult();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> copyResultToClipboard() async {
    final pretty = resultPrettyJson;
    if (pretty == null) return;
    await Clipboard.setData(ClipboardData(text: pretty));
  }
}

