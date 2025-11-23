import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:page_transition/page_transition.dart';
import '../providers/app_state.dart';
import '../widgets/side_menu.dart';
import 'project_detail_screen.dart';

class PaymentScreenV2 extends StatefulWidget {
  const PaymentScreenV2({super.key});

  @override
  State<PaymentScreenV2> createState() => _PaymentScreenV2State();
}

class _PaymentScreenV2State extends State<PaymentScreenV2> {
  String _selectedPaymentMethod = 'wechat';
  bool _isProcessing = false;
  final Box _projectBox = Hive.box('projects');
  final Box _scheduleBox = Hive.box('schedules');
  final Box _userBox = Hive.box('user_data');
  
  int _freeUsageCount = 0;
  bool _canUseFree = false;
  
  @override
  void initState() {
    super.initState();
    _checkFreeUsage();
  }
  
  void _checkFreeUsage() {
    final usageData = _userBox.get('usage_count', defaultValue: {'count': 0});
    if (usageData is Map) {
      _freeUsageCount = usageData['count'] ?? 0;
      _canUseFree = _freeUsageCount < 1; // 1次免费
    }
    setState(() {});
  }
  
  Map<String, dynamic> _calculatePrice() {
    final appState = Provider.of<AppState>(context, listen: false);
    final schedules = _scheduleBox.toMap();
    final dayCount = schedules.length;
    
    // 基础价格逻辑
    double basePrice = 0;
    String planName = '';
    String planDescription = '';
    
    if (dayCount >= 3 && dayCount <= 5) {
      // 3-5天行程
      switch (appState.surpriseFrequency) {
        case 'every_2days':
          basePrice = 99;
          planName = '基础故事流';
          planDescription = '2天1次惊喜事件';
          break;
        case 'daily':
          basePrice = 199;
          planName = '标准故事流';
          planDescription = '1天1次惊喜事件';
          break;
        case 'twice_daily':
          basePrice = 299;
          planName = '豪华故事流';
          planDescription = '1天2次惊喜事件';
          break;
        default:
          basePrice = 99;
          planName = '基础故事流';
          planDescription = '2天1次惊喜事件';
      }
    } else if (dayCount < 3) {
      // 少于3天的行程（基础价格）
      basePrice = 99;
      planName = '短途故事';
      planDescription = '精简版故事体验';
    } else {
      // 超过5天的行程（按比例增加）
      final extraDays = dayCount - 5;
      switch (appState.surpriseFrequency) {
        case 'every_2days':
          basePrice = 99 + (extraDays * 15);
          planName = '基础故事流（长途）';
          planDescription = '2天1次惊喜事件';
          break;
        case 'daily':
          basePrice = 199 + (extraDays * 30);
          planName = '标准故事流（长途）';
          planDescription = '1天1次惊喜事件';
          break;
        case 'twice_daily':
          basePrice = 299 + (extraDays * 45);
          planName = '豪华故事流（长途）';
          planDescription = '1天2次惊喜事件';
          break;
        default:
          basePrice = 99 + (extraDays * 15);
          planName = '基础故事流（长途）';
          planDescription = '2天1次惊喜事件';
      }
    }
    
    return {
      'price': basePrice,
      'planName': planName,
      'planDescription': planDescription,
      'dayCount': dayCount,
    };
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final priceInfo = _calculatePrice();
    final price = priceInfo['price'] as double;
    
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: _buildMainContent(appState, priceInfo, price),
          ),
          const SideMenu(),
        ],
      ),
    );
  }
  
  Widget _buildMainContent(AppState appState, Map<String, dynamic> priceInfo, double price) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('确认支付'),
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
              // Free usage banner
              if (_canUseFree)
                Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF11998e).withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.card_giftcard,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '🎉 首次免费体验',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '本次可免费使用，无需支付',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Order summary card
              Container(
                padding: const EdgeInsets.all(20),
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
                    const Row(
                      children: [
                        Icon(Icons.receipt_long, color: Colors.white),
                        SizedBox(width: 12),
                        Text(
                          '订单详情',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildOrderRow('项目名称', '平行宇宙的你 - 个性化故事体验'),
                    const Divider(color: Colors.white24, height: 24),
                    _buildOrderRow('套餐方案', priceInfo['planName']),
                    const Divider(color: Colors.white24, height: 24),
                    _buildOrderRow('惊喜频率', priceInfo['planDescription']),
                    const Divider(color: Colors.white24, height: 24),
                    _buildOrderRow('行程天数', '${priceInfo['dayCount']}天'),
                    const Divider(color: Colors.white24, height: 24),
                    _buildOrderRow('故事风格', _getStoryStyleLabel(appState.storyStyle)),
                    const Divider(color: Colors.white24, height: 24),
                    _buildOrderRow('世界观', _getWorldviewLabel(appState.selectedWorldview)),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _canUseFree ? '原价' : '订单总额',
                                style: TextStyle(
                                  fontSize: _canUseFree ? 14 : 18,
                                  color: Colors.white,
                                  decoration: _canUseFree ? TextDecoration.lineThrough : null,
                                ),
                              ),
                              if (_canUseFree)
                                const Text(
                                  '免费体验',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            _canUseFree ? '¥0.00' : '¥${price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Pricing explanation
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Text(
                          '计费说明',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '• 首次使用免费体验1次\n'
                      '• 3-5天行程标准价格：\n'
                      '  - 2天1次惊喜：¥99\n'
                      '  - 1天1次惊喜：¥199\n'
                      '  - 1天2次惊喜：¥299\n'
                      '• 超过5天行程按比例增加',
                      style: TextStyle(fontSize: 13, color: Colors.grey[700], height: 1.6),
                    ),
                  ],
                ),
              ),
              
              if (!_canUseFree) ...[
                const SizedBox(height: 32),
                
                // Payment method selection
                const Text(
                  '选择支付方式',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
                const SizedBox(height: 16),
                
                _buildPaymentOption('wechat', '微信支付', Icons.chat, Colors.green),
                const SizedBox(height: 12),
                _buildPaymentOption('alipay', '支付宝', Icons.account_balance_wallet, Colors.blue),
                const SizedBox(height: 12),
                _buildPaymentOption('bank', '银行卡', Icons.credit_card, Colors.orange),
              ],
              
              const SizedBox(height: 32),
              
              // Terms
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline, size: 20, color: Color(0xFF1A237E)),
                        SizedBox(width: 8),
                        Text(
                          '服务说明',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A237E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '• ${_canUseFree ? "免费体验" : "支付成功"}后，项目将在24小时内启动\n'
                      '• 我们将根据您的行程安排提供个性化体验\n'
                      '• 如有任何问题，请联系客服\n'
                      '• ${_canUseFree ? "确认使用" : "支付"}即表示同意《服务条款》和《隐私政策》',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.6),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Action button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : () => _processPayment(price),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A237E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: _isProcessing
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.lock_outline),
                            const SizedBox(width: 8),
                            Text(
                              _canUseFree ? '确认使用（免费）' : '确认支付 ¥${price.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildOrderRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
  
  Widget _buildPaymentOption(String value, String label, IconData icon, Color color) {
    final isSelected = _selectedPaymentMethod == value;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF1A237E) : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF1A237E).withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? const Color(0xFF1A237E) : Colors.grey[800],
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF1A237E),
              ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _processPayment(double amount) async {
    setState(() => _isProcessing = true);
    
    try {
      final appState = Provider.of<AppState>(context, listen: false);
      
      // Simulate payment processing
      await Future.delayed(const Duration(seconds: 2));
      
      // Update usage count
      if (_canUseFree) {
        _userBox.put('usage_count', {'count': _freeUsageCount + 1});
      }
      
      // Update project status
      if (appState.currentProjectId != null) {
        final project = _projectBox.get(appState.currentProjectId);
        if (project != null && project is Map) {
          final updatedProject = Map<String, dynamic>.from(project);
          updatedProject['status'] = _canUseFree ? 'free_used' : 'paid';
          updatedProject['paid_at'] = DateTime.now().toIso8601String();
          updatedProject['amount'] = _canUseFree ? 0.0 : amount;
          updatedProject['payment_method'] = _canUseFree ? 'free' : _selectedPaymentMethod;
          updatedProject['is_free'] = _canUseFree;
          await _projectBox.put(appState.currentProjectId, updatedProject);
        }
      }
      
      // Show success dialog
      if (!mounted) return;
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 60,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _canUseFree ? '免费体验开启！' : '支付成功！',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '您的平行宇宙之旅即将开启',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    PageTransition(
                      type: PageTransitionType.rightToLeft,
                      child: const ProjectDetailScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A237E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('查看项目', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('处理失败: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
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
