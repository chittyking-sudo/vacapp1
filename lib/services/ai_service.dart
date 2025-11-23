import 'package:http/http.dart' as http;
import 'dart:convert';

class AIService {
  static const String apiKey = 'sk-20db570ea33e46238fd271ad80d4e82f';
  static const String baseUrl = 'https://api.openai.com/v1/chat/completions';
  
  // 禁止词列表 - 避开近两年中文社会新闻高频词
  static const List<String> _bannedWords = [
    '疫情', '病毒', '核酸', '隔离', '封控', '新冠', 'COVID',
    '裁员', '破产', '倒闭', '失业', '经济危机',
    '战争', '冲突', '军事', '核武器', '导弹',
    '灾难', '地震', '洪水', '火灾',
  ];
  
  // 现实不可能场景关键词
  static const List<String> _unrealisticKeywords = [
    '穿越', '时空', '魔法', '仙术', '法术', '超能力',
    '外星人', '飞碟', 'UFO', '异次元',
    '修仙', '灵气', '法宝', '神通',
  ];
  
  /// 生成世界观和剧本
  /// 
  /// 参数:
  /// - personalInfo: 用户个人信息（年龄、性别、职业等）
  /// - travelTime: 出行时间
  /// - destination: 目的地
  /// - weather: 目的地天气
  /// - storyStyle: 故事风格
  /// - worldview: 世界观类型
  static Future<Map<String, dynamic>> generateStoryAndWorldview({
    required Map<String, dynamic> personalInfo,
    required String travelTime,
    required String destination,
    required String weather,
    required String storyStyle,
    required String worldview,
  }) async {
    // 构建系统提示词
    final systemPrompt = _buildSystemPrompt();
    
    // 构建用户提示词
    final userPrompt = _buildUserPrompt(
      personalInfo: personalInfo,
      travelTime: travelTime,
      destination: destination,
      weather: weather,
      storyStyle: storyStyle,
      worldview: worldview,
    );
    
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4',
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': userPrompt},
          ],
          'temperature': 0.8,
          'max_tokens': 2000,
        }),
      ).timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          throw Exception('请求超时，请检查网络连接');
        },
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        
        // 验证响应数据结构
        if (data['choices'] == null || data['choices'].isEmpty) {
          throw Exception('AI返回数据格式错误');
        }
        
        final content = data['choices'][0]['message']['content'];
        
        // 解析返回的内容
        return _parseAIResponse(content);
      } else if (response.statusCode == 401) {
        throw Exception('API密钥无效，请联系开发者');
      } else if (response.statusCode == 429) {
        throw Exception('请求频率过高，请稍后再试');
      } else if (response.statusCode == 500 || response.statusCode == 502 || response.statusCode == 503) {
        throw Exception('OpenAI服务暂时不可用，请稍后重试');
      } else {
        // 尝试解析错误信息
        try {
          final errorData = jsonDecode(response.body);
          final errorMessage = errorData['error']?['message'] ?? '未知错误';
          throw Exception('AI服务错误: $errorMessage');
        } catch (_) {
          throw Exception('AI服务请求失败 (状态码: ${response.statusCode})');
        }
      }
    } on http.ClientException catch (e) {
      throw Exception('网络连接失败: ${e.message}');
    } catch (e) {
      // 如果是已经格式化的异常，直接抛出
      if (e.toString().startsWith('Exception: ')) {
        rethrow;
      }
      // 否则包装异常
      throw Exception('生成剧本失败: $e');
    }
  }
  
  /// 构建系统提示词
  static String _buildSystemPrompt() {
    return '''
你是一个专业的故事创作AI，专门为用户创作个性化的平行宇宙故事。

重要规则：
1. 严格避开以下词汇和主题：${_bannedWords.join('、')}
2. 故事必须基于现实可能发生的场景，避开这些元素：${_unrealisticKeywords.join('、')}
3. 所有故事情节必须符合现实物理定律和社会规律
4. 故事内容必须积极向上，充满希望和正能量
5. 严格遵循用户提供的个人信息、时间、地点、天气等设定

输出格式（JSON）：
{
  "worldview_description": "世界观的详细描述",
  "story_background": "故事背景设定",
  "main_plot": "主要剧情线",
  "surprise_events": [
    {"day": 1, "event": "惊喜事件1", "description": "详细描述"},
    {"day": 3, "event": "惊喜事件2", "description": "详细描述"}
  ],
  "character_development": "角色发展轨迹",
  "ending_direction": "故事走向提示"
}
''';
  }
  
  /// 构建用户提示词
  static String _buildUserPrompt({
    required Map<String, dynamic> personalInfo,
    required String travelTime,
    required String destination,
    required String weather,
    required String storyStyle,
    required String worldview,
  }) {
    return '''
请根据以下信息创作一个平行宇宙故事：

【用户信息】
- 年龄: ${personalInfo['age']}岁
- 性别: ${personalInfo['gender']}
- 职业: ${personalInfo['occupation'] ?? '未提供'}
- 角色类型: ${personalInfo['character_type']}
${personalInfo['relationship'] != null && personalInfo['relationship'].isNotEmpty ? '- 关系: ${personalInfo['relationship']}' : ''}

【旅程信息】
- 出行时间: $travelTime
- 目的地: $destination
- 天气情况: $weather

【故事设定】
- 故事风格: $_getStoryStyleChinese(storyStyle)
- 世界观: $_getWorldviewChinese(worldview)

请创作一个符合所有设定的精彩故事，确保：
1. 所有情节与用户的实际情况（年龄、性别、职业）相符
2. 故事发生在指定的时间和地点
3. 天气会影响故事情节发展
4. 故事风格与选择的类型一致
5. 世界观设定贯穿整个故事
6. 避开所有禁止的词汇和主题
7. 保持现实可能性

请以JSON格式返回完整的故事设定。
''';
  }
  
  /// 解析AI响应
  static Map<String, dynamic> _parseAIResponse(String content) {
    try {
      // 尝试提取JSON部分
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(content);
      if (jsonMatch != null) {
        final jsonStr = jsonMatch.group(0)!;
        final parsed = jsonDecode(jsonStr) as Map<String, dynamic>;
        
        // 验证必需字段
        if (!parsed.containsKey('worldview_description') || 
            !parsed.containsKey('story_background') ||
            !parsed.containsKey('main_plot')) {
          throw Exception('AI响应缺少必需字段');
        }
        
        return parsed;
      }
      
      // 如果没有找到JSON，返回错误
      throw Exception('无法解析AI响应格式');
    } catch (e) {
      throw Exception('解析AI响应失败: $e');
    }
  }
  
  /// 生成降级故事模板（当AI服务不可用时使用）
  static Map<String, dynamic> generateFallbackStory({
    required Map<String, dynamic> personalInfo,
    required String travelTime,
    required String destination,
    required String weather,
    required String storyStyle,
    required String worldview,
  }) {
    final age = personalInfo['age'] ?? '未知';
    final gender = personalInfo['gender'] ?? '未知';
    final occupation = personalInfo['occupation'] ?? '未知职业';
    
    return {
      'worldview_description': '''
在这个${_getWorldviewChinese(worldview)}的世界里，你作为一位$age岁的$gender$occupation，即将开启一段特殊的旅程。
这里的一切看似平凡，却暗藏着许多意想不到的可能性。每一个选择，都可能引领你走向不同的人生轨迹。
''',
      'story_background': '''
$travelTime，你决定前往$destination。当天的天气是$weather，这让整个旅程充满了独特的氛围。
作为一名$occupation，你带着特殊的视角和期待，准备在这次旅行中探索新的可能性。
这次旅程不仅仅是地理位置的改变，更是一次自我发现的机会。
''',
      'main_plot': '''
在${destination}的日子里，你将经历一系列意想不到的遇见。
${_getStoryStyleContext(storyStyle)}
每一天都会有新的发现，每一次选择都可能改变故事的走向。
你会遇到形形色色的人，经历各种各样的事情，最终发现一个全新的自己。
''',
      'surprise_events': [
        {
          'day': 1,
          'event': '意外的相遇',
          'description': '在$destination的第一天，你遇到了一个特别的人/事物，这让你开始重新思考这次旅程的意义。',
        },
        {
          'day': 3,
          'event': '重要的选择',
          'description': '一个关键时刻到来，你需要在两条不同的道路之间做出选择，这个决定将影响后续的旅程。',
        },
        {
          'day': 5,
          'event': '意外的发现',
          'description': '你发现了一些之前从未注意到的细节，这让你对自己和世界有了新的认识。',
        },
      ],
      'character_development': '从最初的迷茫到逐渐找到方向，你在这段旅程中不断成长，发现了自己未曾发现的潜力。',
      'ending_direction': '这段旅程即将结束，但新的故事才刚刚开始。你带着全新的视角和理解，准备迎接下一个挑战。',
      'is_fallback': true, // 标记这是降级生成的故事
    };
  }
  
  static String _getStoryStyleContext(String style) {
    switch (style) {
      case 'drama':
        return '在这里，你将面对内心深处的挣扎，经历情感的起伏，最终找到真正的自己。';
      case 'comedy':
        return '旅途中充满了各种有趣的巧合和温馨的时刻，让你在欢笑中收获成长。';
      case 'romance':
        return '在这段旅程中，你可能会遇到一段特别的情感经历，让心灵得到触动。';
      case 'mystery':
        return '一些看似平常的事件背后，隐藏着令人意想不到的真相等待你去发现。';
      case 'documentary':
        return '你以观察者的视角，记录下这段旅程的点点滴滴，发现生活中的真实与美好。';
      default:
        return '这段旅程将以独特的方式展开，带给你意想不到的体验和收获。';
    }
  }
  
  /// 验证内容是否包含禁止词
  static bool _containsBannedContent(String content) {
    for (final word in _bannedWords) {
      if (content.contains(word)) {
        return true;
      }
    }
    for (final word in _unrealisticKeywords) {
      if (content.contains(word)) {
        return true;
      }
    }
    return false;
  }
  
  static String _getStoryStyleChinese(String style) {
    switch (style) {
      case 'drama': return '戏剧';
      case 'comedy': return '喜剧';
      case 'romance': return '言情';
      case 'mystery': return '悬疑';
      case 'documentary': return '纪实';
      default: return style;
    }
  }
  
  static String _getWorldviewChinese(String worldview) {
    switch (worldview) {
      case 'modern_city': return '现代都市';
      case 'fantasy_magic': return '奇幻魔法';
      case 'scifi_future': return '科幻未来';
      case 'ancient_history': return '古代历史';
      case 'parallel_reality': return '平行现实';
      case 'dream_world': return '梦境世界';
      default: return worldview;
    }
  }
}
