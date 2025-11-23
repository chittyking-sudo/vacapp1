import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:page_transition/page_transition.dart';
import '../providers/app_state.dart';
import '../widgets/side_menu.dart';
import 'schedule_timeline_screen.dart';

class IdentityFormScreen extends StatefulWidget {
  const IdentityFormScreen({super.key});

  @override
  State<IdentityFormScreen> createState() => _IdentityFormScreenState();
}

class _IdentityFormScreenState extends State<IdentityFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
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
        title: const Text('创建故事身份'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('1. 故事主角设置'),
                const SizedBox(height: 16),
                
                // Character type
                _buildLabel('主角类型'),
                Row(
                  children: [
                    Expanded(
                      child: _buildChoiceChip(
                        label: '单人主角',
                        selected: appState.characterType == 'single',
                        onSelected: (selected) {
                          if (selected) appState.setCharacterType('single');
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildChoiceChip(
                        label: '多人主角',
                        selected: appState.characterType == 'multiple',
                        onSelected: (selected) {
                          if (selected) appState.setCharacterType('multiple');
                        },
                      ),
                    ),
                  ],
                ),
                
                if (appState.characterType == 'multiple') ...[
                  const SizedBox(height: 16),
                  _buildLabel('与友人关系'),
                  TextFormField(
                    initialValue: appState.relationship,
                    decoration: _buildInputDecoration('例如：朋友、同事、伴侣'),
                    onChanged: (value) => appState.setRelationship(value),
                  ),
                ],
                
                const SizedBox(height: 24),
                _buildLabel('年龄'),
                TextFormField(
                  initialValue: appState.age.toString(),
                  decoration: _buildInputDecoration('请输入年龄'),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final age = int.tryParse(value);
                    if (age != null) appState.setAge(age);
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入年龄';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                _buildLabel('性别'),
                Row(
                  children: [
                    Expanded(
                      child: _buildChoiceChip(
                        label: '男',
                        selected: appState.gender == 'male',
                        onSelected: (selected) {
                          if (selected) appState.setGender('male');
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildChoiceChip(
                        label: '女',
                        selected: appState.gender == 'female',
                        onSelected: (selected) {
                          if (selected) appState.setGender('female');
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildChoiceChip(
                        label: '其他',
                        selected: appState.gender == 'other',
                        onSelected: (selected) {
                          if (selected) appState.setGender('other');
                        },
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                _buildLabel('职业（可选）'),
                TextFormField(
                  initialValue: appState.occupation,
                  decoration: _buildInputDecoration('例如：学生、程序员、医生'),
                  onChanged: (value) => appState.setOccupation(value),
                ),
                
                const SizedBox(height: 32),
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
                          '提示：信息尽量与本人保持一致，以获得更真实的体验',
                          style: TextStyle(fontSize: 14, color: Colors.blue),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                _buildSectionTitle('2. 故事风格配置'),
                const SizedBox(height: 16),
                
                _buildLabel('故事风格方向'),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _buildStoryStyleChip('drama', '戏剧', appState),
                    _buildStoryStyleChip('comedy', '喜剧', appState),
                    _buildStoryStyleChip('romance', '言情', appState),
                    _buildStoryStyleChip('mystery', '悬疑', appState),
                    _buildStoryStyleChip('documentary', '纪实', appState),
                  ],
                ),
                
                const SizedBox(height: 24),
                _buildLabel('剧情进展速度'),
                Column(
                  children: [
                    Slider(
                      value: appState.plotCurveSpeed,
                      onChanged: (value) => appState.setPlotCurveSpeed(value),
                      divisions: 10,
                      label: _getSpeedLabel(appState.plotCurveSpeed),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('慢速', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                          Text('中速', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                          Text('快速', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                _buildLabel('惊喜触发频率'),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _buildFrequencyChip('every_2days', '2日1次', appState),
                    _buildFrequencyChip('daily', '1日1次', appState),
                    _buildFrequencyChip('twice_daily', '1日2次', appState),
                  ],
                ),
                
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate() && appState.gender.isNotEmpty) {
                        Navigator.push(
                          context,
                          PageTransition(
                            type: PageTransitionType.rightToLeft,
                            child: const ScheduleTimelineScreen(),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('请完成必填项')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A237E),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: const Text(
                      '下一步：录入行程',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension _IdentityFormScreenWidgets on _IdentityFormScreenState {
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
  
  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.grey[800],
        ),
      ),
    );
  }
  
  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.grey[50],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1A237E), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
  
  Widget _buildChoiceChip({
    required String label,
    required bool selected,
    required Function(bool) onSelected,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      selectedColor: const Color(0xFF1A237E),
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.grey[800],
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: selected ? const Color(0xFF1A237E) : Colors.grey[300]!,
        ),
      ),
    );
  }
  
  Widget _buildStoryStyleChip(String value, String label, AppState appState) {
    final selected = appState.storyStyle == value;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (isSelected) {
        if (isSelected) appState.setStoryStyle(value);
      },
      selectedColor: const Color(0xFF1A237E),
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.grey[800],
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: selected ? const Color(0xFF1A237E) : Colors.grey[300]!,
        ),
      ),
    );
  }
  
  Widget _buildFrequencyChip(String value, String label, AppState appState) {
    final selected = appState.surpriseFrequency == value;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (isSelected) {
        if (isSelected) appState.setSurpriseFrequency(value);
      },
      selectedColor: const Color(0xFF1A237E),
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.grey[800],
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: selected ? const Color(0xFF1A237E) : Colors.grey[300]!,
        ),
      ),
    );
  }
  
  String _getSpeedLabel(double value) {
    if (value < 0.33) return '慢速';
    if (value < 0.67) return '中速';
    return '快速';
  }
}
