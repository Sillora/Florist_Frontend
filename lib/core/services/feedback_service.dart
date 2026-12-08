import 'package:flutter/services.dart';

enum FbKind { notif, success, error, click }

class FeedbackService {
  bool sound = true, vibrate = true;
  Future<void> play(FbKind k) async {
    if (sound) SystemSound.play(k == FbKind.click ? SystemSoundType.click : SystemSoundType.alert);
    if (vibrate) {
      switch (k) {
        case FbKind.notif: HapticFeedback.heavyImpact(); break;
        case FbKind.success: HapticFeedback.mediumImpact(); break;
        case FbKind.error: HapticFeedback.vibrate(); break;
        case FbKind.click: HapticFeedback.selectionClick(); break;
      }
    }
  }
}