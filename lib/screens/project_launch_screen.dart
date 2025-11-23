import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:page_transition/page_transition.dart';
import '../providers/app_state.dart';
import 'user_profile_screen.dart';

class ProjectLaunchScreen extends StatefulWidget {
  const ProjectLaunchScreen({super.key});

  @override
  State<ProjectLaunchScreen> createState() => _ProjectLaunchScreenState();
}

class _ProjectLaunchScreenState extends State<ProjectLaunchScreen> {
  final Box _projectBox = Hive.box('projects');
  final Box _scheduleBox = Hive.box('schedules');
  bool _isCreating = false;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('开启行程'),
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
              // Summary card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1A237E), Color(0xFF283593)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1A237E).withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '你的平行宇宙即将开启',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildInfoRow(Icons.person, '主角类型', _getCharacterTypeLabel(appState.characterType)),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.person_outline, '年龄', '${appState.age}岁'),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.wc, '性别', _getGenderLabel(appState.gender)),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.theater_comedy, '故事风格', _getStoryStyleLabel(appState.storyStyle)),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.schedule, '惊喜频率', _getFrequencyLabel(appState.surpriseFrequency)),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.public, '世界观', _getWorldviewLabel(appState.selectedWorldview)),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Schedule summary
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.event_note, color: Color(0xFF1A237E)),
                        const SizedBox(width: 8),
                        const Text(
                          '行程安排',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A237E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildScheduleSummary(),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Info card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '确认信息后，您将进入用户信息页面完成个人资料设置',
                        style: TextStyle(fontSize: 14, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Action buttons
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isCreating ? null : () => _createProject(appState),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A237E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: _isCreating
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          '确认并继续',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.white.withValues(alpha: 0.8)),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
  
  Widget _buildScheduleSummary() {
    final allSchedules = _scheduleBox.toMap();
    final scheduleCount = allSchedules.values.fold<int>(
      0,
      (sum, schedules) => sum + (schedules as List).length,
    );
    
    if (scheduleCount == 0) {
      return Text(
        '暂无行程安排',
        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
      );
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '共计 $scheduleCount 个行程',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '涉及 ${allSchedules.length} 天',
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }
  
  Future<void> _createProject(AppState appState) async {
    setState(() => _isCreating = true);
    
    try {
      // Create project
      final projectId = DateTime.now().millisecondsSinceEpoch.toString();
      final project = {
        'id': projectId,
        'character_type': appState.characterType,
        'relationship': appState.relationship,
        'age': appState.age,
        'gender': appState.gender,
        'occupation': appState.occupation,
        'story_style': appState.storyStyle,
        'plot_curve_speed': appState.plotCurveSpeed,
        'surprise_frequency': appState.surpriseFrequency,
        'worldview': appState.selectedWorldview,
        'created_at': DateTime.now().toIso8601String(),
        'status': 'pending', // pending, active, completed
      };
      
      await _projectBox.put(projectId, project);
      appState.setCurrentProjectId(projectId);
      
      // Navigate to user profile
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageTransition(
          type: PageTransitionType.rightToLeft,
          child: const UserProfileScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('创建项目失败: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isCreating = false);
      }
    }
  }
  
  String _getCharacterTypeLabel(String type) {
    switch (type) {
      case 'single': return '单人主角';
      case 'multiple': return '多人主角';
      default: return type;
    }
  }
  
  String _getGenderLabel(String gender) {
    switch (gender) {
      case 'male': return '男';
      case 'female': return '女';
      case 'other': return '其他';
      default: return gender;
    }
  }
  
  String _getStoryStyleLabel(String style) {
    switch (style) {
      case 'drama': return '戏剧';
      case 'comedy': return '喜剧';
      case 'romance': return '言情';
      case 'mystery': return '悬疑';
      case 'documentary': return '纪实';
      default: return style;
    }
  }
  
  String _getFrequencyLabel(String frequency) {
    switch (frequency) {
      case 'every_2days': return '2日1次';
      case 'daily': return '1日1次';
      case 'twice_daily': return '1日2次';
      default: return frequency;
    }
  }
  
  String _getWorldviewLabel(String worldview) {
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
