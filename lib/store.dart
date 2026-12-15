import 'package:flutter/foundation.dart';

import 'native.dart';

class Store extends ChangeNotifier {
  Store(this.settings, this.access);

  IslandSettings settings;
  AccessState access;

  Future<void> update(IslandSettings next) async {
    settings = next;
    notifyListeners();
    await Native.save(next);
  }

  Future<void> refreshAccess() async {
    final next = await Native.access();
    if (next.listener == access.listener && next.overlay == access.overlay) {
      return;
    }
    access = next;
    notifyListeners();
  }
}
