import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'loadable.dart';

/// Админы нүүр: бүх ачаа, хайлт, төлвийн шүүлт, төлөв тус бүрийн тоо.
class AdminParcelsProvider extends Loadable {
  AdminParcelsProvider(this._repository, this.user) {
    _repository.addListener(_reload);
  }

  final ParcelRepository _repository;
  final AppUser user;

  List<Parcel> _parcels = const [];
  Map<ParcelStatus, int> _counts = const {};
  String _query = '';
  ParcelStatus? _status;
  bool _offline = false;
  int _request = 0;

  List<Parcel> get parcels => _parcels;
  ParcelStatus? get status => _status;
  bool get offline => _offline;
  bool get isFiltered => _query.trim().isNotEmpty || _status != null;
  int get total => _counts.values.fold(0, (a, b) => a + b);
  int countOf(ParcelStatus status) => _counts[status] ?? 0;

  Future<void> load({bool showLoading = true}) => guardLoad(() async {
        _offline = !await _repository.sync(user);
        await _read();
      }, showLoading: showLoading);

  void setQuery(String query) {
    _query = query;
    _reload();
  }

  /// null = бүх төлөв.
  void setStatus(ParcelStatus? status) {
    _status = status;
    _reload();
  }

  void _reload() => guardLoad(_read, showLoading: false);

  Future<void> _read() async {
    final request = ++_request;
    final parcels = await _repository.search(user, query: _query, status: _status);
    final counts = await _repository.countByStatus(user);
    // Хурдан бичихэд хуучин хайлтын хариу шинийг дарж болохгүй.
    if (request != _request) return;
    _parcels = parcels;
    _counts = counts;
  }

  @override
  void dispose() {
    _repository.removeListener(_reload);
    super.dispose();
  }
}
