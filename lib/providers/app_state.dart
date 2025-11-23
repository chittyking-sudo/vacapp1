import 'package:flutter/foundation.dart';

class AppState extends ChangeNotifier {
  // User identity information
  String _characterType = 'single'; // single or multiple
  String _relationship = '';
  int _age = 25;
  String _gender = '';
  String _occupation = '';
  
  // Story configuration
  String _storyStyle = 'drama'; // drama, comedy, romance, mystery, documentary
  double _plotCurveSpeed = 0.5; // 0.0 to 1.0
  String _surpriseFrequency = 'daily'; // twice_daily, daily, every_2days
  
  // Worldview
  String _selectedWorldview = '';
  
  // Current project
  String? _currentProjectId;
  
  // Getters
  String get characterType => _characterType;
  String get relationship => _relationship;
  int get age => _age;
  String get gender => _gender;
  String get occupation => _occupation;
  String get storyStyle => _storyStyle;
  double get plotCurveSpeed => _plotCurveSpeed;
  String get surpriseFrequency => _surpriseFrequency;
  String get selectedWorldview => _selectedWorldview;
  String? get currentProjectId => _currentProjectId;
  
  // Setters
  void setCharacterType(String value) {
    _characterType = value;
    notifyListeners();
  }
  
  void setRelationship(String value) {
    _relationship = value;
    notifyListeners();
  }
  
  void setAge(int value) {
    _age = value;
    notifyListeners();
  }
  
  void setGender(String value) {
    _gender = value;
    notifyListeners();
  }
  
  void setOccupation(String value) {
    _occupation = value;
    notifyListeners();
  }
  
  void setStoryStyle(String value) {
    _storyStyle = value;
    notifyListeners();
  }
  
  void setPlotCurveSpeed(double value) {
    _plotCurveSpeed = value;
    notifyListeners();
  }
  
  void setSurpriseFrequency(String value) {
    _surpriseFrequency = value;
    notifyListeners();
  }
  
  void setWorldview(String value) {
    _selectedWorldview = value;
    notifyListeners();
  }
  
  void setCurrentProjectId(String? id) {
    _currentProjectId = id;
    notifyListeners();
  }
}
