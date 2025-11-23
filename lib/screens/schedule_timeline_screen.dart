import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:page_transition/page_transition.dart';
import '../widgets/side_menu.dart';
import 'worldview_selection_screen.dart';

class ScheduleTimelineScreen extends StatefulWidget {
  const ScheduleTimelineScreen({super.key});

  @override
  State<ScheduleTimelineScreen> createState() => _ScheduleTimelineScreenState();
}

class _ScheduleTimelineScreenState extends State<ScheduleTimelineScreen> {
  // 颜色常量
  static const Color primaryColor = Color(0xFF18206F);
  static const Color secondaryColor = Color(0xFFF59E0B);
  static const Color bgColor = Color(0xFFF9FAFB);
  
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  // final Box _scheduleBox = Hive.box('schedules'); // 保留供未来使用
  
  // 时间轴配置 (8:00 - 20:00)
  final List<int> hours = List.generate(13, (i) => i + 8);
  final double hourWidth = 70.0;
  
  // 模拟日程数据
  final Map<String, List<ScheduleEvent>> _scheduleEvents = {};
  
  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadScheduleEvents();
  }
  
  void _loadScheduleEvents() {
    // 从Hive加载或使用示例数据
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));
    final dayAfter = today.add(const Duration(days: 2));
    
    setState(() {
      _scheduleEvents[_formatDateKey(today)] = [
        ScheduleEvent(
          id: '1',
          title: '办理入住',
          startHour: 10.0,
          duration: 1.5,
          type: EventType.primary,
        ),
        ScheduleEvent(
          id: '2',
          title: '团队午餐',
          startHour: 13.0,
          duration: 1.5,
          type: EventType.secondary,
        ),
      ];
      
      _scheduleEvents[_formatDateKey(tomorrow)] = [
        ScheduleEvent(
          id: '3',
          title: '产品研讨会',
          startHour: 9.0,
          duration: 3.0,
          type: EventType.primary,
        ),
        ScheduleEvent(
          id: '4',
          title: '自由活动',
          startHour: 15.0,
          duration: 2.0,
          type: EventType.secondary,
        ),
      ];
      
      _scheduleEvents[_formatDateKey(dayAfter)] = [
        ScheduleEvent(
          id: '5',
          title: '返程',
          startHour: 11.0,
          duration: 2.0,
          type: EventType.primary,
        ),
      ];
    });
  }
  
  String _formatDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
  
  List<DaySchedule> _getThreeDaySchedule() {
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));
    final dayAfter = today.add(const Duration(days: 2));
    
    return [
      DaySchedule(
        date: today,
        dayName: '今天',
        events: _scheduleEvents[_formatDateKey(today)] ?? [],
      ),
      DaySchedule(
        date: tomorrow,
        dayName: '明天',
        events: _scheduleEvents[_formatDateKey(tomorrow)] ?? [],
      ),
      DaySchedule(
        date: dayAfter,
        dayName: '后天',
        events: _scheduleEvents[_formatDateKey(dayAfter)] ?? [],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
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
    return SafeArea(
      child: Column(
        children: [
          // Header
          _buildHeader(),
          
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    
                    // Calendar Card
                    _buildCalendarCard(),
                    
                    const SizedBox(height: 24),
                    
                    // Timeline Schedule View
                    _buildTimelineSchedule(),
                    
                    const SizedBox(height: 120), // Space for bottom button
                  ],
                ),
              ),
            ),
          ),
          
          // Bottom action button
          _buildBottomActionButton(),
        ],
      ),
    );
  }
  
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: primaryColor),
            onPressed: () => Navigator.pop(context),
          ),
          const Expanded(
            child: Text(
              '录入行程',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: primaryColor,
                letterSpacing: 1.0,
              ),
            ),
          ),
          const SizedBox(width: 48), // Balance the back button
        ],
      ),
    );
  }
  
  Widget _buildCalendarCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: TableCalendar(
        firstDay: DateTime.now(),
        lastDay: DateTime.now().add(const Duration(days: 365)),
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        calendarFormat: _calendarFormat,
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        },
        onFormatChanged: (format) {
          setState(() {
            _calendarFormat = format;
          });
        },
        calendarStyle: CalendarStyle(
          selectedDecoration: const BoxDecoration(
            color: primaryColor,
            shape: BoxShape.circle,
          ),
          todayDecoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          markerDecoration: const BoxDecoration(
            color: secondaryColor,
            shape: BoxShape.circle,
          ),
          markersMaxCount: 1,
          markerSize: 6,
        ),
        headerStyle: const HeaderStyle(
          formatButtonVisible: true,
          titleCentered: true,
          formatButtonShowsNext: false,
          formatButtonDecoration: BoxDecoration(
            border: Border.fromBorderSide(BorderSide(color: Colors.grey, width: 1)),
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          formatButtonTextStyle: TextStyle(fontSize: 12),
          formatButtonPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        ),
        eventLoader: (day) {
          final key = _formatDateKey(day);
          return _scheduleEvents[key] ?? [];
        },
      ),
    );
  }
  
  Widget _buildTimelineSchedule() {
    final threeDays = _getThreeDaySchedule();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '未来三天行程',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                '左右滑动查看',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ),
        ),
        
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[100]!),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left column: Dates (sticky)
              _buildDateColumn(threeDays),
              
              // Right column: Timeline
              Expanded(
                child: _buildTimelineColumn(threeDays),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildDateColumn(List<DaySchedule> threeDays) {
    return Container(
      width: 64,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: Colors.grey[100]!),
        ),
      ),
      child: Column(
        children: [
          // Header spacer
          Container(
            height: 40,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey[100]!),
              ),
            ),
          ),
          
          // Date rows
          ...threeDays.asMap().entries.map((entry) {
            final index = entry.key;
            final day = entry.value;
            
            return Container(
              height: 80,
              decoration: BoxDecoration(
                border: Border(
                  bottom: index < threeDays.length - 1
                      ? BorderSide(color: Colors.grey[100]!)
                      : BorderSide.none,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      day.dayName,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[400],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${day.date.day}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: index == 0 ? primaryColor : Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
  
  Widget _buildTimelineColumn(List<DaySchedule> threeDays) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: hours.length * hourWidth,
        child: Column(
          children: [
            // Time header
            _buildTimeHeader(),
            
            // Day rows
            ...threeDays.asMap().entries.map((entry) {
              final index = entry.key;
              final day = entry.value;
              return _buildDayRow(day, index, threeDays.length);
            }).toList(),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTimeHeader() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[100]!),
        ),
      ),
      child: Row(
        children: hours.map((hour) {
          return Container(
            width: hourWidth,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: 8),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: Colors.grey[100]!,
                  style: BorderStyle.solid,
                  width: 1,
                ),
              ),
            ),
            child: Text(
              '$hour:00',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[400],
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
  
  Widget _buildDayRow(DaySchedule day, int rowIndex, int totalRows) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        border: Border(
          bottom: rowIndex < totalRows - 1
              ? BorderSide(color: Colors.grey[100]!)
              : BorderSide.none,
        ),
      ),
      child: Stack(
        children: [
          // Grid lines
          Row(
            children: hours.map((hour) {
              return Container(
                width: hourWidth,
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: Colors.grey[100]!,
                      style: BorderStyle.solid,
                      width: 1,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          
          // Events
          ...day.events.map((event) {
            return _buildEventBlock(event);
          }).toList(),
        ],
      ),
    );
  }
  
  Widget _buildEventBlock(ScheduleEvent event) {
    final leftPos = (event.startHour - hours[0]) * hourWidth;
    final width = event.duration * hourWidth - 4;
    final backgroundColor = event.type == EventType.primary ? primaryColor : secondaryColor;
    
    return Positioned(
      left: leftPos + 2,
      top: 12,
      bottom: 12,
      width: width,
      child: GestureDetector(
        onTap: () {
          _showEventDetails(event);
        },
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: backgroundColor.withValues(alpha: 0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                event.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                _formatEventTime(event),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 10,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  String _formatEventTime(ScheduleEvent event) {
    final startHour = event.startHour.floor();
    final startMinute = ((event.startHour % 1) * 60).round();
    final endHour = (event.startHour + event.duration).floor();
    final endMinute = (((event.startHour + event.duration) % 1) * 60).round();
    
    return '${startHour.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')} - ${endHour.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}';
  }
  
  void _showEventDetails(ScheduleEvent event) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(event.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('时间: ${_formatEventTime(event)}'),
            const SizedBox(height: 8),
            Text('时长: ${event.duration}小时'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
          TextButton(
            onPressed: () {
              // 编辑事件
              Navigator.pop(context);
            },
            child: const Text('编辑'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildBottomActionButton() {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 32,
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            PageTransition(
              type: PageTransitionType.rightToLeft,
              child: const WorldviewSelectionScreen(),
            ),
          );
        },
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(alpha: 0.4),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 32),
                child: Text(
                  '下一步：选择世界观',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 数据模型
enum EventType { primary, secondary }

class ScheduleEvent {
  final String id;
  final String title;
  final double startHour;
  final double duration;
  final EventType type;
  
  ScheduleEvent({
    required this.id,
    required this.title,
    required this.startHour,
    required this.duration,
    required this.type,
  });
}

class DaySchedule {
  final DateTime date;
  final String dayName;
  final List<ScheduleEvent> events;
  
  DaySchedule({
    required this.date,
    required this.dayName,
    required this.events,
  });
}
