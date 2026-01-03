import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/daily_record.dart';

class AIAdvisorService {
  // Configure your API endpoint and key here
  // Supports OpenAI, Claude, or any compatible API
  static const String _apiEndpoint = 'https://api.openai.com/v1/chat/completions';
  static const String _apiKey = 'YOUR_API_KEY_HERE'; // Replace with your API key
  static const String _model = 'gpt-4o-mini'; // or 'claude-3-haiku-20240307' for Claude

  /// Generate relationship insight from records
  Future<String> generateInsight({
    required List<DailyRecord> records,
    required bool isChinese,
  }) async {
    if (records.isEmpty) {
      return isChinese 
          ? '数据不足，无法进行深度分析。请先记录几天的情感数据。'
          : 'Insufficient data for deep analysis. Please record a few days of emotional data first.';
    }

    final prompt = _buildPrompt(records, isChinese);
    
    try {
      final response = await http.post(
        Uri.parse(_apiEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': isChinese 
                  ? '''你是一位智慧的情感顾问，像一位古老的智者或神谕者。你的语气应该温暖、富有洞察力，但也要直接和诚实。
你会分析用户的恋爱互动数据，给出深刻的见解和建议。
回复应该简洁（不超过200字），像是一段富有诗意的预言或智慧箴言。
不要使用列表或技术性语言，用一种冥想式的、富有哲理的方式表达。'''
                  : '''You are a wise emotional advisor, like an ancient sage or oracle. Your tone should be warm, insightful, but also direct and honest.
You analyze the user's romantic interaction data and provide deep insights and advice.
Your response should be concise (under 200 words), like a poetic prophecy or wisdom saying.
Don't use lists or technical language, express in a meditative, philosophical way.''',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'max_tokens': 500,
          'temperature': 0.8,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? _getFallbackResponse(records, isChinese);
      } else {
        return _getFallbackResponse(records, isChinese);
      }
    } catch (e) {
      return _getFallbackResponse(records, isChinese);
    }
  }

  String _buildPrompt(List<DailyRecord> records, bool isChinese) {
    final recentRecords = records.length > 7 ? records.sublist(records.length - 7) : records;
    
    // Calculate statistics
    int initiatedCount = 0;
    int receivedCount = 0;
    int meetCount = 0;
    int physicalCount = 0;
    double avgScore = 0;
    double totalMyEffort = 0;
    double totalHerEffort = 0;
    int replyQualitySum = 0;
    
    for (final r in recentRecords) {
      if (r.initiatedChat) initiatedCount++;
      if (r.receivedChat) receivedCount++;
      if (r.hasDate) meetCount++;
      if (r.physicalContact) physicalCount++;
      avgScore += r.calculatedScore;
      replyQualitySum += r.seriousReply;
      if (r.myEffortMoney || r.myEffortGift || r.myEffortEmotional) totalMyEffort++;
      if (r.herEffortMoney || r.herEffortGift || r.herEffortEmotional) totalHerEffort++;
    }
    avgScore /= recentRecords.length;
    double avgReplyQuality = replyQualitySum / recentRecords.length;
    
    final latestStatus = recentRecords.last.statusLabel;
    
    if (isChinese) {
      return '''
分析以下恋爱关系数据（最近${recentRecords.length}天）：

- 平均分数: ${avgScore.toStringAsFixed(1)}分
- 最新状态: $latestStatus
- 我主动联系次数: $initiatedCount 次
- 对方主动联系次数: $receivedCount 次
- 见面次数: $meetCount 次
- 亲密接触次数: $physicalCount 次
- 对方平均回复质量: ${(6 - avgReplyQuality).toStringAsFixed(1)}/5 (5最好)
- 我付出努力的天数: ${totalMyEffort.toInt()} 天
- 对方付出努力的天数: ${totalHerEffort.toInt()} 天

请给我一个关于这段关系的深刻洞察和建议。如果有问题，请诚实指出。
''';
    } else {
      return '''
Analyze the following relationship data (last ${recentRecords.length} days):

- Average score: ${avgScore.toStringAsFixed(1)}/100
- Latest status: $latestStatus
- Times I initiated contact: $initiatedCount
- Times they initiated contact: $receivedCount
- Times we met: $meetCount
- Physical contact: $physicalCount times
- Their average reply quality: ${(6 - avgReplyQuality).toStringAsFixed(1)}/5 (5 is best)
- Days I made effort: ${totalMyEffort.toInt()}
- Days they made effort: ${totalHerEffort.toInt()}

Give me a deep insight and advice about this relationship. Be honest if there are problems.
''';
    }
  }

  String _getFallbackResponse(List<DailyRecord> records, bool isChinese) {
    if (records.isEmpty) {
      return isChinese 
          ? '数据不足，无法进行深度分析。' 
          : 'Insufficient data for analysis.';
    }

    final recent = records.length > 7 ? records.sublist(records.length - 7) : records;
    double avgScore = 0;
    int initiated = 0;
    int received = 0;
    
    for (final r in recent) {
      avgScore += r.calculatedScore;
      if (r.initiatedChat) initiated++;
      if (r.receivedChat) received++;
    }
    avgScore /= recent.length;
    
    // Generate insightful fallback based on data patterns
    if (isChinese) {
      if (avgScore >= 80) {
        return '能量流动显示，这段关系正处于和谐的共振之中。双方的付出与回应形成了美妙的平衡。珍惜这份默契，但记住——爱需要持续的灌溉，不要让安逸成为懈怠的借口。继续用心经营。';
      } else if (avgScore >= 60) {
        return '我感应到了微妙的波动。关系尚在平衡点上，但需要更多的关注。审视你们的沟通模式——是否有一方在默默承担更多？真正的连接需要双向的流动。是时候进行一次真诚的对话了。';
      } else if (initiated > received * 2) {
        return '能量场显示了明显的失衡。你的付出如同倾注入无底的深渊。停下来，问问自己：这份追逐是否已经变成了习惯？有时候，后退一步，反而能看清对方是否愿意向你走来。';
      } else if (avgScore >= 40) {
        return '我看到了迷雾中的犹豫。这段关系正处于十字路口。不要害怕面对真相——无论它是继续前行还是放手。清晰的认知比虚假的希望更有价值。勇敢地面对你内心真正的感受。';
      } else {
        return '能量流动几乎停滞。这不是你的失败，而是一个信号。有时候，最大的勇气是承认一段关系已经完成了它的使命。放手不是放弃，而是为了给自己和对方更好的可能性。';
      }
    } else {
      if (avgScore >= 80) {
        return 'The energy flow reveals a relationship in harmonious resonance. The give-and-take forms a beautiful balance. Cherish this connection, but remember — love requires continuous nurturing. Don\'t let comfort become complacency.';
      } else if (avgScore >= 60) {
        return 'I sense subtle fluctuations. The relationship balances on a delicate point. Examine your communication patterns — is one side carrying more weight? True connection requires bidirectional flow. It\'s time for an honest conversation.';
      } else if (initiated > received * 2) {
        return 'The energy field shows clear imbalance. Your efforts pour into an endless void. Pause and ask yourself: has this pursuit become mere habit? Sometimes, stepping back reveals whether they\'re willing to walk toward you.';
      } else if (avgScore >= 40) {
        return 'I see hesitation in the mist. This relationship stands at a crossroads. Don\'t fear facing the truth — whether it leads forward or to letting go. Clear understanding holds more value than false hope.';
      } else {
        return 'The energy flow has nearly ceased. This isn\'t your failure, but a signal. Sometimes the greatest courage is acknowledging that a relationship has completed its purpose. Letting go isn\'t giving up — it\'s creating space for better possibilities.';
      }
    }
  }
}

