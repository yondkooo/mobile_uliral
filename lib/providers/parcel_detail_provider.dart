import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'loadable.dart';

/// Нэг ачаа ба түүн дээрх үйлдлүүд. Үйлдэл бүр алдааны мессеж эсвэл null буцаана.
class ParcelDetailProvider extends Loadable {
  ParcelDetailProvider(this._repository, this.user, this.parcelId) {
    _repository.addListener(_onChanged);
  }

  final ParcelRepository _repository;
  final AppUser user;
  final int parcelId;

  Parcel? _parcel;
  bool _busy = false;

  Parcel? get parcel => _parcel;
  bool get busy => _busy;

  Future<void> load({bool showLoading = true}) => guardLoad(
        () async => _parcel = await _repository.getById(user, parcelId),
        showLoading: showLoading,
      );

  Future<String?> edit({required String trackCode, required String description}) => _act(() =>
      _repository.edit(user, parcelId, trackCode: trackCode, description: description));

  Future<String?> delete() async {
    // Устсаны дараа дахин уншвал «олдсонгүй» гарах тул сонсохоо болино.
    _repository.removeListener(_onChanged);
    final error = await _act(() => _repository.delete(user, parcelId));
    if (error != null) _repository.addListener(_onChanged);
    return error;
  }

  Future<String?> setWeight(double kg) => _act(() => _repository.setWeight(user, parcelId, kg));

  Future<String?> advance(ParcelStatus to) =>
      _act(() => _repository.changeStatus(user, parcelId, to));

  Future<String?> _act(Future<void> Function() action) async {
    if (_busy) return 'Өмнөх үйлдэл дуусаагүй байна';
    _busy = true;
    notifyListeners();
    final error = await guardAction(action);
    _busy = false;
    notifyListeners();
    return error;
  }

  void _onChanged() => load(showLoading: false);

  @override
  void dispose() {
    _repository.removeListener(_onChanged);
    super.dispose();
  }
}
