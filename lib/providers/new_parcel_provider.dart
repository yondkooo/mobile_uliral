import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import 'loadable.dart';

/// Ачаа нэмэх үйлдэл.
class NewParcelProvider extends Loadable {
  NewParcelProvider(this._repository, this.user);

  final ParcelRepository _repository;
  final AppUser user;

  bool _busy = false;
  bool get busy => _busy;

  Future<String?> create({required String trackCode, required String description}) async {
    _busy = true;
    notifyListeners();
    final error = await guardAction(
        () => _repository.create(user, trackCode: trackCode, description: description));
    _busy = false;
    notifyListeners();
    return error;
  }
}
