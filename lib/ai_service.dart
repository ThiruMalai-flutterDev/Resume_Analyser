// lib/ai_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'result_model.dart';

class AIService {
  // ─── Configuration ────────────────────────────────────────────────────────
  // Replace with your actual Anthropic API key.
  // For production, load from --dart-define or a secrets manager.
  static const String _apiKey =
      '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';
  // In Flutter Web, browsers block direct API calls (CORS).
  // The proxy_server.js relays requests to api.anthropic.com.
  // For production, replace with your own deployed backend URL.
  static const String _baseUrl = 'http://localhost:3000';
  static const String _model = 'claude-sonnet-4-5-20251001';

  // ─── System Prompt ────────────────────────────────────────────────────────
  static const String _systemPrompt = '''
You are an expert technical recruiter with 15+ years of experience.
Carefully analyze the provided resume and job description.
Return ONLY a valid JSON object with NO additional text, markdown, or explanation.

The JSON must follow this exact structure:
{
  "match_score": <integer 0-100>,
  "strengths": [<string>, ...],
  "missing_skills": [<string>, ...],
  "suggestions": [<string>, ...]
}

Scoring guide:
- 80–100: Strong match, candidate is highly qualified
- 60–79:  Good match, candidate meets most requirements
- 40–59:  Partial match, some key skills missing
- 0–39:   Weak match, significant skill gaps

Be specific, actionable, and concise in all lists (3–6 items each).
''';

  // ─── Main Analysis Method ─────────────────────────────────────────────────
  static Future<AnalysisResult> analyzeResume({
    required String resume,
    required String jobDescription,
  }) async {
    if (_apiKey == 'YOUR_ANTHROPIC_API_KEY') {
      throw const AIServiceException(
        'API key not configured. Please add your Anthropic API key in ai_service.dart.',
      );
    }

    final userMessage = '''
RESUME:
${resume.trim()}

JOB DESCRIPTION:
${jobDescription.trim()}
''';

    final requestBody = jsonEncode({
      'model': _model,
      'max_tokens': 1024,
      'system': _systemPrompt,
      'messages': [
        {'role': 'user', 'content': userMessage},
      ],
    });

    late http.Response response;

    try {
      response = await http
          .post(
            Uri.parse('$_baseUrl/v1/messages'),
            headers: {
              'Content-Type': 'application/json',
              'x-api-key': _apiKey,
              'anthropic-version': '2023-06-01',
            },
            body: requestBody,
          )
          .timeout(const Duration(seconds: 60));
    } catch (e) {
      throw AIServiceException('Network error: ${e.toString()}');
    }

    if (response.statusCode == 401) {
      throw const AIServiceException(
          'Invalid API key. Check your Anthropic API key.');
    }
    if (response.statusCode == 429) {
      throw const AIServiceException(
          'Rate limit exceeded. Please wait a moment and try again.');
    }
    if (response.statusCode != 200) {
      throw AIServiceException(
        'API error ${response.statusCode}: ${response.reasonPhrase}',
      );
    }

    // ── Parse Anthropic response ─────────────────────────────────────────
    late Map<String, dynamic> responseJson;
    try {
      responseJson = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw const AIServiceException('Failed to decode API response.');
    }

    final content = responseJson['content'] as List?;
    if (content == null || content.isEmpty) {
      throw const AIServiceException('Empty response from AI.');
    }

    final rawText =
        (content.first as Map<String, dynamic>)['text'] as String? ?? '';
    return _parseAnalysisResult(rawText);
  }

  // ─── JSON Extraction ──────────────────────────────────────────────────────
  static AnalysisResult _parseAnalysisResult(String rawText) {
    // Strip markdown fences if present
    String clean = rawText.trim();
    final fenceRegex = RegExp(r'```(?:json)?([\s\S]*?)```');
    final fenceMatch = fenceRegex.firstMatch(clean);
    if (fenceMatch != null) {
      clean = fenceMatch.group(1)!.trim();
    }

    // Find the outermost JSON object
    final start = clean.indexOf('{');
    final end = clean.lastIndexOf('}');
    if (start == -1 || end == -1 || end <= start) {
      throw AIServiceException('Could not locate JSON in response:\n$rawText');
    }
    clean = clean.substring(start, end + 1);

    late Map<String, dynamic> parsed;
    try {
      parsed = jsonDecode(clean) as Map<String, dynamic>;
    } catch (e) {
      throw AIServiceException(
          'JSON parse error: ${e.toString()}\nRaw: $rawText');
    }

    return AnalysisResult.fromJson(parsed);
  }
}

// ─── Custom Exception ─────────────────────────────────────────────────────────
class AIServiceException implements Exception {
  final String message;
  const AIServiceException(this.message);

  @override
  String toString() => message;
}
