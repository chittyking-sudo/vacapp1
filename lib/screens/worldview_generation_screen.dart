import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:page_transition/page_transition.dart';
import '../providers/app_state.dart';
import '../services/ai_service.dart';
import '../widgets/side_menu.dart';
import 'payment_screen_v2.dart';

class WorldviewGenerationScreen extends StatefulWidget {
  const WorldviewGenerationScreen({super.key});

  @override
  State<WorldviewGenerationScreen> createState() => _WorldviewGenerationScreenState();
}

class _WorldviewGenerationScreenState extends State<WorldviewGenerationScreen> {
  bool _isGenerating = false;
  bool _generationComplete = false;
  Map<String, dynamic>? _generatedStory;
  String? _errorMessage;
  final Box _scheduleBox = Hive.box('schedules');
  final Box _userBox = Hive.box('user_data');

  @override
  void initState() {
    super.initState();
    // 自动开始生成
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startGeneration();
    });
  }

  Future<void> _startGeneration() async {
    setState(() {
      _isGenerating = true;
      _errorMessage = null;
    });

    try {
      final appState = Provider.of<AppState>(context, listen: false);
      
      // 获取行程信息
      final schedules = _scheduleBox.toMap();
      
      // 获取第一个行程的目的地信息
      String destination = '未指定';
      String travelTime = '未指定';
      
      if (schedules.isNotEmpty) {
        final firstScheduleKey = schedules.keys.first;
        final firstSchedule = schedules[firstScheduleKey];
        if (firstSchedule is List && firstSchedule.isNotEmpty) {
          final firstItem = firstSchedule[0];
          if (firstItem is Map) {
            destination = firstItem['location'] ?? '未指定';
            travelTime = firstItem['date_range'] ?? firstScheduleKey;
          }
        }
      }
      
      // 模拟天气数据（实际应用中应该调用天气API）
      final weather = _getRandomWeather();
      
      final personalInfo = {
        'age': appState.age,
        'gender': appState.gender,
        'occupation': appState.occupation,
        'character_type': appState.characterType,
        'relationship': appState.relationship,
      };
      
      Map<String, dynamic> result;
      
      try {
        // 尝试调用AI生成服务
        result = await AIService.generateStoryAndWorldview(
          personalInfo: personalInfo,
          travelTime: travelTime,
          destination: destination,
          weather: weather,
          storyStyle: appState.storyStyle,
          worldview: appState.selectedWorldview,
        );
      } catch (aiError) {
        if (kDebugMode) {
          debugPrint('AI生成失败，使用降级方案: $aiError');
        }
        
        // 使用降级故事模板
        result = AIService.generateFallbackStory(
          personalInfo: personalInfo,
          travelTime: travelTime,
          destination: destination,
          weather: weather,
          storyStyle: appState.storyStyle,
          worldview: appState.selectedWorldview,
        );
        
        // 如果是降级生成,显示提示信息
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('AI服务暂时不可用，已为您生成基础故事模板'),
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
      
      setState(() {
        _generatedStory = result;
        _isGenerating = false;
        _generationComplete = true;
      });
      
      // 保存生成的故事到本地
      _userBox.put('generated_story', result);
      
    } catch (e) {
      if (kDebugMode) {
        debugPrint('故事生成完全失败: $e');
      }
      setState(() {
        _isGenerating = false;
        _errorMessage = '生成失败: $e\n\n请检查网络连接后重试';
      });
    }
  }

  String _getRandomWeather() {
    final weathers = ['晴朗', '多云', '小雨', '阴天', '微风'];
    return weathers[DateTime.now().millisecond % weathers.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: _buildMainContent(),
          ),
          const SideMenu(),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('生成你的专属故事'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isGenerating) _buildGeneratingView(),
              if (_errorMessage != null) _buildErrorView(),
              if (_generationComplete && _generatedStory != null) _buildStoryView(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGeneratingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 60),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF667eea).withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'AI正在为你创作专属故事...',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A237E),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '基于你的个人信息和行程安排',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),
          _buildGeneratingSteps(),
        ],
      ),
    );
  }

  Widget _buildGeneratingSteps() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepItem('✓ 分析个人信息', true),
          const SizedBox(height: 12),
          _buildStepItem('✓ 匹配行程数据', true),
          const SizedBox(height: 12),
          _buildStepItem('⏳ 构建世界观', _isGenerating),
          const SizedBox(height: 12),
          _buildStepItem('⏳ 生成故事情节', _isGenerating),
          const SizedBox(height: 12),
          _buildStepItem('⏳ 设计惊喜事件', _isGenerating),
        ],
      ),
    );
  }

  Widget _buildStepItem(String text, bool isActive) {
    return Row(
      children: [
        Icon(
          isActive ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 20,
          color: isActive ? Colors.green : Colors.grey[400],
        ),
        const SizedBox(width: 12),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: isActive ? Colors.black87 : Colors.grey[600],
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 60),
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            '生成失败',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? '未知错误',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _startGeneration,
            icon: const Icon(Icons.refresh),
            label: const Text('重新生成'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A237E),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryView() {
    final story = _generatedStory!;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Success icon
        Center(
          child: Column(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF11998e).withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                '故事生成成功！',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'AI已为你创作了专属的平行宇宙故事',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 32),
        
        // Worldview description
        _buildStoryCard(
          title: '世界观设定',
          icon: Icons.public,
          gradient: [const Color(0xFF667eea), const Color(0xFF764ba2)],
          content: story['worldview_description'] ?? '神秘的平行世界...',
        ),
        
        const SizedBox(height: 16),
        
        // Story background
        _buildStoryCard(
          title: '故事背景',
          icon: Icons.auto_stories,
          gradient: [const Color(0xFF4facfe), const Color(0xFF00f2fe)],
          content: story['story_background'] ?? '一段奇妙的旅程即将开始...',
        ),
        
        const SizedBox(height: 16),
        
        // Main plot
        _buildStoryCard(
          title: '主要剧情',
          icon: Icons.movie_filter,
          gradient: [const Color(0xFFfa709a), const Color(0xFFfee140)],
          content: story['main_plot'] ?? '扣人心弦的故事情节...',
        ),
        
        const SizedBox(height: 16),
        
        // Surprise events
        if (story['surprise_events'] != null && story['surprise_events'] is List)
          _buildSurpriseEventsCard(story['surprise_events']),
        
        const SizedBox(height: 32),
        
        // Action buttons
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                PageTransition(
                  type: PageTransitionType.rightToLeft,
                  child: const PaymentScreenV2(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A237E),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            child: const Text(
              '继续：查看计费方案',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton.icon(
            onPressed: _startGeneration,
            icon: const Icon(Icons.refresh),
            label: const Text('重新生成故事'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF1A237E),
              side: const BorderSide(color: Color(0xFF1A237E), width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStoryCard({
    required String title,
    required IconData icon,
    required List<Color> gradient,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            gradient[0].withValues(alpha: 0.1),
            gradient[1].withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: gradient[0].withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: gradient,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: gradient[0],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            content,
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSurpriseEventsCard(List events) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFf093fb).withValues(alpha: 0.1),
            const Color(0xFFF5576c).withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFf093fb).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFf093fb), Color(0xFFF5576c)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.stars, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              const Text(
                '惊喜事件',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFf093fb),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...events.asMap().entries.map((entry) {
            final index = entry.key;
            final event = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: index < events.length - 1 ? 12 : 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: Color(0xFFf093fb),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        'Day ${event['day'] ?? index + 1}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event['event'] ?? '神秘事件',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          event['description'] ?? '精彩的故事即将发生...',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
