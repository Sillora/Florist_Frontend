import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/services/feedback_service.dart';
import '../data/services/courier_service.dart';

class SettingsProvider extends ChangeNotifier {
  final feedback = FeedbackService();
  final _courier = CourierService();
  bool online = true, sound = true, vibrate = true;
  ThemeMode themeMode = ThemeMode.light;
  String defaultAddress = '';
  bool get isDark => themeMode == ThemeMode.dark;

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    online = sp.getBool('online') ?? true;
    sound = sp.getBool('sound') ?? true;
    vibrate = sp.getBool('vibrate') ?? true;
    themeMode = (sp.getBool('dark') ?? false) ? ThemeMode.dark : ThemeMode.light;
    defaultAddress = sp.getString('addr') ?? '';
    feedback.sound = sound;
    feedback.vibrate = vibrate;
    notifyListeners();
  }

  Future<void> _save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('online', online);
    await sp.setBool('sound', sound);
    await sp.setBool('vibrate', vibrate);
    await sp.setBool('dark', isDark);
    await sp.setString('addr', defaultAddress);
  }

  Future<void> toggleShift() async {
    online = !online;
    notifyListeners();
    await _save();
    try { await _courier.setShift(online); } catch (_) {}
  }

  Future<void> setSound(bool v) async { sound = v; feedback.sound = v; notifyListeners(); await _save(); }
  Future<void> setVibrate(bool v) async { vibrate = v; feedback.vibrate = v; notifyListeners(); await _save(); }
  Future<void> setDark(bool v) async { themeMode = v ? ThemeMode.dark : ThemeMode.light; notifyListeners(); await _save(); }
  Future<void> setAddress(String a) async { defaultAddress = a; notifyListeners(); await _save(); }
}