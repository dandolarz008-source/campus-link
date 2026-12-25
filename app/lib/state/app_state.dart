import 'package:flutter/foundation.dart';

import '../data/mock_data.dart';

/// In-memory UI state. Nothing is saved between launches and there is
/// deliberately no "connected" flag until a real VPN engine exists.
class AppState extends ChangeNotifier {
  MockServer server = mockServers.first;
  bool reduceMotion = false;

  void selectServer(MockServer value) {
    server = value;
    notifyListeners();
  }

  void setReduceMotion(bool value) {
    reduceMotion = value;
    notifyListeners();
  }
}
