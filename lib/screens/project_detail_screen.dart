import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:page_transition/page_transition.dart';
import '../providers/app_state.dart';
import 'project_review_screen.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  final Box _projectBox = Hive.box('projects');
  final Box _scheduleBox = Hive.box('schedules');

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    
    if (appState.currentProjectId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('项目详情')),
        body: const Center(child: Text('未找到项目信息')),
      );
    }
    
    final project = _projectBox.get(appState.currentProjectId);
    if (project == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('项目详情')),
        body: const Center(child: Text('项目不存在')),
      );
    }
    
    final projectData = Map<String, dynamic>.from(project as Map);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('项目情况'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                PageTransition(
                  type: PageTransitionType.rightToLeft,
                  child: ProjectReviewScreen(projectId: appState.currentProjectId!),
                ),
              );
            },
            tooltip: '查看回顾',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: _getStatusGradient(projectData['status']),
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _getStatusGradient(projectData['status'])[0].withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(
                      _getStatusIcon(projectData['status']),
                      size: 64,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _getStatusLabel(projectData['status']),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getStatusDescription(projectData['status']),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Project info
              _buildSectionTitle('项目信息'),
              const SizedBox(height: 16),
              _buildInfoCard([
                _buildInfoRow(Icons.calendar_today, '创建时间', _formatDate(projectData['created_at'])),
                if (projectData['paid_at'] != null)
                  _buildInfoRow(Icons.payment, '支付时间', _formatDate(projectData['paid_at'])),
                _buildInfoRow(Icons.attach_money, '支付金额', '¥${projectData['amount'] ?? 299.00}'),
                _buildInfoRow(Icons.account_balance_wallet, '支付方式', _getPaymentMethodLabel(projectData['payment_method'])),
              ]),
              
              const SizedBox(height: 24),
              
              // Story config
              _buildSectionTitle('故事配置'),
              const SizedBox(height: 16),
              _buildInfoCard([
                _buildInfoRow(Icons.theater_comedy, '故事风格', _getStoryStyleLabel(projectData['story_style'])),
                _buildInfoRow(Icons.public, '世界观', _getWorldviewLabel(projectData['worldview'])),
                _buildInfoRow(Icons.notifications_active, '惊喜频率', _getFrequencyLabel(projectData['surprise_frequency'])),
                _buildInfoRow(Icons.speed, '剧情速度', _getSpeedLabel(projectData['plot_curve_speed'])),
              ]),
              
              const SizedBox(height: 24),
              
              // Character info
              _buildSectionTitle('角色信息'),
              const SizedBox(height: 16),
              _buildInfoCard([
                _buildInfoRow(Icons.person, '主角类型', _getCharacterTypeLabel(projectData['character_type'])),
                _buildInfoRow(Icons.cake, '年龄', '${projectData['age']}岁'),
                _buildInfoRow(Icons.wc, '性别', _getGenderLabel(projectData['gender'])),
                if (projectData['occupation'] != null && projectData['occupation'].isNotEmpty)
                  _buildInfoRow(Icons.work, '职业', projectData['occupation']),
                if (projectData['relationship'] != null && projectData['relationship'].isNotEmpty)
                  _buildInfoRow(Icons.people, '关系', projectData['relationship']),
              ]),
              
              const SizedBox(height: 24),
              
              // Schedule summary
              _buildSectionTitle('行程概览'),
              const SizedBox(height: 16),
              _buildScheduleSummary(),
              
              const SizedBox(height: 32),
              
              // Action buttons
              if (projectData['status'] == 'paid')
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Activate project
                          _activateProject(appState.currentProjectId!);
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text(
                          '开始项目',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            PageTransition(
                              type: PageTransitionType.rightToLeft,
                              child: ProjectReviewScreen(projectId: appState.currentProjectId!),
                            ),
                          );
                        },
                        icon: const Icon(Icons.history),
                        label: const Text(
                          '查看回顾',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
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
                ),
              
              if (projectData['status'] == 'active')
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        PageTransition(
                          type: PageTransitionType.rightToLeft,
                          child: ProjectReviewScreen(projectId: appState.currentProjectId!),
                        ),
                      );
                    },
                    icon: const Icon(Icons.visibility),
                    label: const Text(
                      '查看项目进展',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A237E),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1A237E),
      ),
    );
  }
  
  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(
          children.length * 2 - 1,
          (index) {
            if (index.isOdd) {
              return const Divider(height: 24);
            }
            return children[index ~/ 2];
          },
        ),
      ),
    );
  }
  
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF1A237E)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A237E),
            ),
            textAlign: TextAlign.right,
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
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.event_note, color: Colors.orange, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '行程安排',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$scheduleCount 个行程 · ${allSchedules.length} 天',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  void _activateProject(String projectId) {
    final project = _projectBox.get(projectId);
    if (project != null && project is Map) {
      final updatedProject = Map<String, dynamic>.from(project);
      updatedProject['status'] = 'active';
      updatedProject['activated_at'] = DateTime.now().toIso8601String();
      _projectBox.put(projectId, updatedProject);
      setState(() {});
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('项目已激活！您的平行宇宙之旅开始了'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
  
  String _formatDate(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('yyyy-MM-dd HH:mm').format(date);
    } catch (e) {
      return dateStr;
    }
  }
  
  List<Color> _getStatusGradient(String? status) {
    switch (status) {
      case 'paid':
        return [const Color(0xFF667eea), const Color(0xFF764ba2)];
      case 'active':
        return [const Color(0xFF11998e), const Color(0xFF38ef7d)];
      case 'completed':
        return [const Color(0xFF4facfe), const Color(0xFF00f2fe)];
      default:
        return [const Color(0xFF1A237E), const Color(0xFF283593)];
    }
  }
  
  IconData _getStatusIcon(String? status) {
    switch (status) {
      case 'paid': return Icons.check_circle;
      case 'active': return Icons.play_circle;
      case 'completed': return Icons.emoji_events;
      default: return Icons.pending;
    }
  }
  
  String _getStatusLabel(String? status) {
    switch (status) {
      case 'paid': return '已支付';
      case 'active': return '进行中';
      case 'completed': return '已完成';
      default: return '待支付';
    }
  }
  
  String _getStatusDescription(String? status) {
    switch (status) {
      case 'paid': return '项目准备就绪，随时可以开始';
      case 'active': return '您的平行宇宙正在展开';
      case 'completed': return '感谢您的参与，期待下次相遇';
      default: return '请完成支付以继续';
    }
  }
  
  String _getPaymentMethodLabel(String? method) {
    switch (method) {
      case 'wechat': return '微信支付';
      case 'alipay': return '支付宝';
      case 'bank': return '银行卡';
      default: return '-';
    }
  }
  
  String _getStoryStyleLabel(String? style) {
    switch (style) {
      case 'drama': return '戏剧';
      case 'comedy': return '喜剧';
      case 'romance': return '言情';
      case 'mystery': return '悬疑';
      case 'documentary': return '纪实';
      default: return style ?? '-';
    }
  }
  
  String _getWorldviewLabel(String? worldview) {
    switch (worldview) {
      case 'modern_city': return '现代都市';
      case 'fantasy_magic': return '奇幻魔法';
      case 'scifi_future': return '科幻未来';
      case 'ancient_history': return '古代历史';
      case 'parallel_reality': return '平行现实';
      case 'dream_world': return '梦境世界';
      default: return worldview ?? '-';
    }
  }
  
  String _getFrequencyLabel(String? frequency) {
    switch (frequency) {
      case 'every_2days': return '2日1次';
      case 'daily': return '1日1次';
      case 'twice_daily': return '1日2次';
      default: return frequency ?? '-';
    }
  }
  
  String _getSpeedLabel(double? speed) {
    if (speed == null) return '-';
    if (speed < 0.33) return '慢速';
    if (speed < 0.67) return '中速';
    return '快速';
  }
  
  String _getCharacterTypeLabel(String? type) {
    switch (type) {
      case 'single': return '单人主角';
      case 'multiple': return '多人主角';
      default: return type ?? '-';
    }
  }
  
  String _getGenderLabel(String? gender) {
    switch (gender) {
      case 'male': return '男';
      case 'female': return '女';
      case 'other': return '其他';
      default: return gender ?? '-';
    }
  }
}
