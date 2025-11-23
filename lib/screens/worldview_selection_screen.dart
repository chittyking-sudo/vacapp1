import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:page_transition/page_transition.dart';
import '../providers/app_state.dart';
import '../widgets/side_menu.dart';
import 'worldview_generation_screen.dart';

class WorldviewSelectionScreen extends StatefulWidget {
  const WorldviewSelectionScreen({super.key});

  @override
  State<WorldviewSelectionScreen> createState() => _WorldviewSelectionScreenState();
}

class _WorldviewSelectionScreenState extends State<WorldviewSelectionScreen> {
  final List<Map<String, dynamic>> _worldviews = [
    {
      'id': 'modern_city',
      'title': '现代都市',
      'description': '繁华的现代城市，充满科技与机遇',
      'icon': Icons.location_city,
      'gradient': [Color(0xFF667eea), Color(0xFF764ba2)],
    },
    {
      'id': 'fantasy_magic',
      'title': '奇幻魔法',
      'description': '魔法与奇迹的世界，充满神秘色彩',
      'icon': Icons.auto_fix_high,
      'gradient': [Color(0xFFf093fb), Color(0xFFF5576c)],
    },
    {
      'id': 'scifi_future',
      'title': '科幻未来',
      'description': '高科技未来世界，人工智能与星际探索',
      'icon': Icons.rocket_launch,
      'gradient': [Color(0xFF4facfe), Color(0xFF00f2fe)],
    },
    {
      'id': 'ancient_history',
      'title': '古代历史',
      'description': '穿越到古代，体验历史的厚重',
      'icon': Icons.temple_buddhist,
      'gradient': [Color(0xFFfa709a), Color(0xFFfee140)],
    },
    {
      'id': 'parallel_reality',
      'title': '平行现实',
      'description': '另一个版本的现实世界',
      'icon': Icons.swap_horiz,
      'gradient': [Color(0xFF30cfd0), Color(0xFF330867)],
    },
    {
      'id': 'dream_world',
      'title': '梦境世界',
      'description': '如梦似幻，超现实的体验',
      'icon': Icons.nights_stay,
      'gradient': [Color(0xFFa8edea), Color(0xFFfed6e3)],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: _buildMainContent(appState),
          ),
          const SideMenu(),
        ],
      ),
    );
  }
  
  Widget _buildMainContent(AppState appState) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('选择世界观'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text(
                  '选择一个世界观',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '这将决定你的故事背景与氛围',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.85,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _worldviews.length,
              itemBuilder: (context, index) {
                final worldview = _worldviews[index];
                final isSelected = appState.selectedWorldview == worldview['id'];
                
                return GestureDetector(
                  onTap: () {
                    appState.setWorldview(worldview['id']);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: worldview['gradient'],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: (worldview['gradient'][0] as Color).withValues(alpha: 0.3),
                          blurRadius: isSelected ? 20 : 10,
                          offset: const Offset(0, 8),
                        ),
                      ],
                      border: Border.all(
                        color: isSelected ? Colors.white : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                worldview['icon'],
                                size: 48,
                                color: Colors.white,
                              ),
                              const Spacer(),
                              Text(
                                worldview['title'],
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                worldview['description'],
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                size: 20,
                                color: Color(0xFF1A237E),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: appState.selectedWorldview.isNotEmpty
                    ? () {
                        Navigator.push(
                          context,
                          PageTransition(
                            type: PageTransitionType.rightToLeft,
                            child: const WorldviewGenerationScreen(),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A237E),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Text(
                  '下一步：开启行程',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
