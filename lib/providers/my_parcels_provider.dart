import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'loadable.dart';

/// Хэрэглэгчийн нүүр: өөрийнх нь ачаанууд, нийт төлбөр.
class MyParcelsProvider extends Loadable {
  MyParcelsProvider(this._repository, this.user) {
    _repository.addListener(_reload);
  }

  final ParcelRepository _repository;
  final AppUser user;

  List<Parcel> _parcels = const [];
  bool _offline = false;

  List<Parcel> get parcels => _parcels;
  bool get offline => _offline;

  /// Олгогдоогүй ачаануудын нийт төлбөр (жинлээгүй ачаа 0-ээр тооцогдоно).
  int get totalDue => _parcels
      .where((p) => p.status != ParcelStatus.delivered)
      .fold(0, (sum, p) => sum + (p.price ?? 0));

  Future<void> load({bool showLoading = true}) => guardLoad(() async {
        _offline = !await _repository.sync(user);
        _parcels = await _repository.myParcels(user);
      }, showLoading: showLoading);

  void _reload() =>
      guardLoad(() async => _parcels = await _repository.myParcels(user), showLoading: false);

  @override
  void dispose() {
    _repository.removeListener(_reload);
    super.dispose();
  }
}
