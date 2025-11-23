import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:page_transition/page_transition.dart';
import 'worldview_selection_screen.dart';

class ScheduleInputScreen extends StatefulWidget {
  const ScheduleInputScreen({super.key});

  @override
  State<ScheduleInputScreen> createState() => _ScheduleInputScreenState();
}

class _ScheduleInputScreenState extends State<ScheduleInputScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final Box _scheduleBox = Hive.box('schedules');
  
  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('录入行程'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Calendar
          Container(
            margin: const EdgeInsets.all(16),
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
            child: TableCalendar(
              firstDay: DateTime.now(),
              lastDay: DateTime.now().add(const Duration(days: 365)),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,
              selectedDayPredicate: (day) {
                return isSameDay(_selectedDay, day);
              },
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
                  color: Color(0xFF1A237E),
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: const Color(0xFF1A237E).withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                markerDecoration: const BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                ),
              ),
              headerStyle: const HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
                formatButtonShowsNext: false,
              ),
              eventLoader: (day) {
                return _getEventsForDay(day);
              },
            ),
          ),
          
          // Schedule list for selected day
          Expanded(
            child: _selectedDay == null
                ? const Center(child: Text('请选择日期'))
                : _buildScheduleList(),
          ),
          
          // Bottom button
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    PageTransition(
                      type: PageTransitionType.rightToLeft,
                      child: const WorldviewSelectionScreen(),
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
                  '下一步：选择世界观',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddScheduleDialog(),
        backgroundColor: const Color(0xFF1A237E),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
  
  List<Map<String, dynamic>> _getEventsForDay(DateTime day) {
    final dateKey = day.toIso8601String().split('T')[0];
    final schedules = _scheduleBox.get(dateKey, defaultValue: []);
    
    if (schedules is List) {
      return schedules.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }
  
  Widget _buildScheduleList() {
    final dateKey = _selectedDay!.toIso8601String().split('T')[0];
    final schedules = _getEventsForDay(_selectedDay!);
    
    if (schedules.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_note, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              '暂无行程',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              '点击右下角+添加行程',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: schedules.length,
      itemBuilder: (context, index) {
        final schedule = schedules[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF1A237E).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.location_on, color: Color(0xFF1A237E)),
            ),
            title: Text(
              schedule['location'] ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('时间: ${schedule['time'] ?? ''}'),
                if (schedule['accommodation'] != null && schedule['accommodation'].isNotEmpty)
                  Text('住处: ${schedule['accommodation']}'),
                if (schedule['event'] != null && schedule['event'].isNotEmpty)
                  Text('事件: ${schedule['event']}'),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _deleteSchedule(dateKey, index),
            ),
          ),
        );
      },
    );
  }
  
  void _showAddScheduleDialog() {
    if (_selectedDay == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先选择日期')),
      );
      return;
    }
    
    final locationController = TextEditingController();
    final timeController = TextEditingController();
    final accommodationController = TextEditingController();
    final eventController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('添加行程'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: '访问地点*',
                    hintText: '例如：北京故宫',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: timeController,
                  decoration: const InputDecoration(
                    labelText: '大概时间*',
                    hintText: '例如：14:00',
                    prefixIcon: Icon(Icons.access_time),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: accommodationController,
                  decoration: const InputDecoration(
                    labelText: '夜晚住处（可选）',
                    hintText: '例如：北京酒店',
                    prefixIcon: Icon(Icons.hotel),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: eventController,
                  decoration: const InputDecoration(
                    labelText: '场景/事件（可选）',
                    hintText: '例如：参观博物馆',
                    prefixIcon: Icon(Icons.event),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                if (locationController.text.isNotEmpty && timeController.text.isNotEmpty) {
                  _addSchedule(
                    locationController.text,
                    timeController.text,
                    accommodationController.text,
                    eventController.text,
                  );
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('请填写必填项')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A237E),
                foregroundColor: Colors.white,
              ),
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }
  
  void _addSchedule(String location, String time, String accommodation, String event) {
    final dateKey = _selectedDay!.toIso8601String().split('T')[0];
    final schedules = _getEventsForDay(_selectedDay!);
    
    schedules.add({
      'location': location,
      'time': time,
      'accommodation': accommodation,
      'event': event,
    });
    
    _scheduleBox.put(dateKey, schedules);
    setState(() {});
  }
  
  void _deleteSchedule(String dateKey, int index) {
    final schedules = _getEventsForDay(_selectedDay!);
    schedules.removeAt(index);
    _scheduleBox.put(dateKey, schedules);
    setState(() {});
  }
}
