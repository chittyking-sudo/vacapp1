import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:page_transition/page_transition.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../widgets/side_menu.dart';
import 'worldview_selection_screen.dart';

class ScheduleInputScreenV2 extends StatefulWidget {
  const ScheduleInputScreenV2({super.key});

  @override
  State<ScheduleInputScreenV2> createState() => _ScheduleInputScreenV2State();
}

class _ScheduleInputScreenV2State extends State<ScheduleInputScreenV2> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  final Box _scheduleBox = Hive.box('schedules');
  
  // Time slots for schedule
  final List<String> _timeSlots = [];
  final Set<String> _selectedTimeSlots = {};
  
  @override
  void initState() {
    super.initState();
    _generateTimeSlots();
  }
  
  void _generateTimeSlots() {
    for (int hour = 0; hour < 24; hour++) {
      _timeSlots.add('${hour.toString().padLeft(2, '0')}:00');
      _timeSlots.add('${hour.toString().padLeft(2, '0')}:30');
    }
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
        title: const Text('录入行程'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Calendar with range selection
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
              rangeStartDay: _rangeStart,
              rangeEndDay: _rangeEnd,
              rangeSelectionMode: RangeSelectionMode.toggledOn,
              onRangeSelected: (start, end, focusedDay) {
                setState(() {
                  _rangeStart = start;
                  _rangeEnd = end;
                  _focusedDay = focusedDay;
                });
              },
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },
              calendarStyle: CalendarStyle(
                rangeStartDecoration: const BoxDecoration(
                  color: Color(0xFF1A237E),
                  shape: BoxShape.circle,
                ),
                rangeEndDecoration: const BoxDecoration(
                  color: Color(0xFF1A237E),
                  shape: BoxShape.circle,
                ),
                rangeHighlightColor: const Color(0xFF1A237E).withValues(alpha: 0.2),
                todayDecoration: BoxDecoration(
                  color: const Color(0xFF1A237E).withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
              ),
              headerStyle: const HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
                formatButtonShowsNext: false,
              ),
            ),
          ),
          
          // Range info
          if (_rangeStart != null && _rangeEnd != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.date_range, color: Colors.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '已选择时间段: ${_formatDate(_rangeStart!)} - ${_formatDate(_rangeEnd!)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          
          const SizedBox(height: 16),
          
          // Time slots section
          Expanded(
            child: _buildTimeSlotsList(),
          ),
          
          // Bottom buttons
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _showMapPicker,
                    icon: const Icon(Icons.map),
                    label: const Text('选择地图位置'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1A237E),
                      side: const BorderSide(color: Color(0xFF1A237E), width: 2),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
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
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: const Text(
                      '下一步',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildTimeSlotsList() {
    if (_rangeStart == null || _rangeEnd == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_month, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              '请先选择日期范围',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              '在日历中连续选择2个日期',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              const Text(
                '选择时间段',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedTimeSlots.clear();
                  });
                },
                icon: const Icon(Icons.clear_all, size: 18),
                label: const Text('清除选择'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _timeSlots.length,
            itemBuilder: (context, index) {
              final timeSlot = _timeSlots[index];
              final isSelected = _selectedTimeSlots.contains(timeSlot);
              
              return CheckboxListTile(
                title: Text(
                  timeSlot,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                value: isSelected,
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      _selectedTimeSlots.add(timeSlot);
                    } else {
                      _selectedTimeSlots.remove(timeSlot);
                    }
                  });
                },
                activeColor: const Color(0xFF1A237E),
                checkboxShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  
  void _showMapPicker() {
    showDialog(
      context: context,
      builder: (context) {
        LatLng? selectedLocation;
        
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('选择目的地位置'),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: Stack(
                  children: [
                    GoogleMap(
                      initialCameraPosition: const CameraPosition(
                        target: LatLng(39.9042, 116.4074), // Beijing
                        zoom: 10,
                      ),
                      onTap: (position) {
                        setState(() {
                          selectedLocation = position;
                        });
                        // Show confirmation dialog
                        _showLocationConfirmation(position);
                      },
                      markers: selectedLocation != null
                          ? {
                              Marker(
                                markerId: const MarkerId('selected'),
                                position: selectedLocation!,
                              ),
                            }
                          : {},
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Text(
                          '点击地图选择位置',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('关闭'),
                ),
              ],
            );
          },
        );
      },
    );
  }
  
  void _showLocationConfirmation(LatLng position) {
    showDialog(
      context: context,
      builder: (context) {
        final locationController = TextEditingController();
        
        return AlertDialog(
          title: const Text('确认位置信息'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '经度: ${position.latitude.toStringAsFixed(6)}',
                style: const TextStyle(fontSize: 14),
              ),
              Text(
                '纬度: ${position.longitude.toStringAsFixed(6)}',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: '输入目的地名称',
                  hintText: '例如：北京天安门',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                if (locationController.text.isNotEmpty) {
                  _saveLocation(locationController.text, position);
                  Navigator.pop(context); // Close confirmation
                  Navigator.pop(context); // Close map
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('位置已保存')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A237E),
              ),
              child: const Text('确认'),
            ),
          ],
        );
      },
    );
  }
  
  void _saveLocation(String name, LatLng position) {
    final dateKey = _rangeStart!.toIso8601String().split('T')[0];
    final schedules = _scheduleBox.get(dateKey, defaultValue: []) as List;
    
    schedules.add({
      'location': name,
      'latitude': position.latitude,
      'longitude': position.longitude,
      'time_slots': _selectedTimeSlots.toList(),
      'date_range': '${_formatDate(_rangeStart!)} - ${_formatDate(_rangeEnd!)}',
    });
    
    _scheduleBox.put(dateKey, schedules);
    setState(() {});
  }
  
  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}';
  }
}
