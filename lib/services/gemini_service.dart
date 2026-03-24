import 'package:google_generative_ai/google_generative_ai.dart';
import '../core/config/secrets.dart';

class GeminiService {
  GeminiService() {
    _initModel('gemini-1.5-flash');
  }

  late GenerativeModel _model;
  final List<String> _models = ['gemini-1.5-flash', 'gemini-1.5-pro', 'gemini-2.0-flash-exp'];
  int _currentModelIndex = 0;

  void _initModel(String modelName) {
    const apiKeyFromEnv = String.fromEnvironment('GEMINI_API_KEY');
    final apiKey = apiKeyFromEnv.isNotEmpty ? apiKeyFromEnv : Secrets.geminiApiKey;
    
    _model = GenerativeModel(
      model: modelName,
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 1024,
      ),
    );
  }

  // ── Chat: ask anything with fallback ────────────────
  Future<String> chat(String message, {List<Map<String, String>>? history}) async {
    try {
      final chat = _model.startChat(
        history: history?.map((m) => Content(
          m['role'] == 'user' ? 'user' : 'model',
          [TextPart(m['content'] ?? '')],
        )).toList(),
      );

      final response = await chat.sendMessage(Content.text(message));
      return response.text ?? 'No response from AI.';
    } catch (e) {
      final currentModel = _models[_currentModelIndex];
      // If we hit an error, try the next model
      if (_currentModelIndex < _models.length - 1) {
        _currentModelIndex++;
        _initModel(_models[_currentModelIndex]);
        return chat(message, history: history); // Recursive retry
      }
      
      // Reset for next time
      _currentModelIndex = 0;
      _initModel(_models[0]);
      
      return 'Error ($currentModel): ${e.toString()}';
    }
  }

  // ── Expense Insights ───────────────────────────────
  Future<String> getExpenseInsights(List<Map<String, dynamic>> transactions) async {
    try {
      final prompt = 'Analyze these transactions and provide 3 key insights: $transactions';
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'No insights.';
    } catch (e) {
      if (_currentModelIndex < _models.length - 1) {
        _currentModelIndex++;
        _initModel(_models[_currentModelIndex]);
        return getExpenseInsights(transactions);
      }
      _currentModelIndex = 0;
      _initModel(_models[0]);
      return 'AI insights unavailable at the moment.';
    }
  }

  // ── Budget Advice ──────────────────────────────────
  Future<String> getBudgetAdvice({
    required double limit,
    required double spent,
    required List<Map<String, dynamic>> breakdown,
  }) async {
    try {
      final prompt = 'Budget: $limit, Spent: $spent, Breakdown: $breakdown. Advice?';
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'No advice.';
    } catch (e) {
      if (_currentModelIndex < _models.length - 1) {
        _currentModelIndex++;
        _initModel(_models[_currentModelIndex]);
        return getBudgetAdvice(limit: limit, spent: spent, breakdown: breakdown);
      }
      _currentModelIndex = 0;
      _initModel(_models[0]);
      return 'Could not generate advice.';
    }
  }

  // ── Document Understanding ─────────────────────────
  Future<String> analyzeDocument(String fileUrl, String fileType) async {
    try {
      final prompt = 'Summarize $fileType at: $fileUrl';
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'No summary.';
    } catch (e) {
      if (_currentModelIndex < _models.length - 1) {
        _currentModelIndex++;
        _initModel(_models[_currentModelIndex]);
        return analyzeDocument(fileUrl, fileType);
      }
      _currentModelIndex = 0;
      _initModel(_models[0]);
      return 'Could not analyze document.';
    }
  }
}
