import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';

enum LoadState { loading, error, ready }

/// Өгөгдөл ачаалдаг provider-уудын нийтлэг төлөв: ачаалж буй / алдаа / бэлэн.
/// («Хоосон» нь бэлэн боловч жагсаалт хоосон үе — дэлгэц өөрөө шийднэ.)
abstract class Loadable extends ChangeNotifier {
  LoadState _state = LoadState.loading;
  String? _error;
  bool _disposed = false;

  LoadState get state => _state;
  String? get error => _error;

  @protected
  Future<void> guardLoad(Future<void> Function() action, {bool showLoading = true}) async {
    if (showLoading) {
      _state = LoadState.loading;
      notifyListeners();
    }
    try {
      await action();
      _state = LoadState.ready;
      _error = null;
    } catch (e) {
      _state = LoadState.error;
      _error = errorMessage(e);
    }
    notifyListeners();
  }

  /// Үйлдэл хийж, алдаатай бол мессежийг, амжилттай бол null буцаана.
  @protected
  Future<String?> guardAction(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } catch (e) {
      return errorMessage(e);
    }
  }

  /// Дэлгэц хаагдсаны дараа async ажил дуусаж болох тул шалгана.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
