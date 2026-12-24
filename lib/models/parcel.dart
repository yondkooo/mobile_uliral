import 'parcel_status.dart';

/// Төлөвийн түүхийн нэг мөр: аль төлөвт хэзээ орсон.
class StatusEvent {
  const StatusEvent(this.status, this.at);

  final ParcelStatus status;
  final DateTime at;
}

class Parcel {
  const Parcel({
    required this.id,
    required this.trackCode,
    required this.description,
    required this.ownerId,
    required this.status,
    required this.createdAt,
    this.weightKg,
    this.price,
    this.ownerName = '',
    this.ownerPhone = '',
    this.history = const [],
  });

  /// Локал SQLite-ийн дугаар (хадгалаагүй бол 0). Үүлэнд [trackCode] нь түлхүүр.
  final int id;
  final String trackCode;
  final String description;
  final String ownerId;
  final ParcelStatus status;
  final DateTime createdAt;

  /// Жин бүртгэх хүртэл жин, үнэ хоёр null.
  final double? weightKg;
  final int? price;

  /// users хүснэгттэй JOIN хийж авна.
  final String ownerName;
  final String ownerPhone;

  /// Зөвхөн дэлгэрэнгүй уншихад дүүрнэ.
  final List<StatusEvent> history;

  factory Parcel.fromMap(Map<String, Object?> map, {List<StatusEvent> history = const []}) => Parcel(
        id: map['id'] as int,
        trackCode: map['track_code'] as String,
        description: map['description'] as String,
        ownerId: map['owner_id'] as String,
        status: ParcelStatus.values.byName(map['status'] as String),
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        weightKg: (map['weight_kg'] as num?)?.toDouble(),
        price: map['price'] as int?,
        ownerName: map['owner_name'] as String? ?? '',
        ownerPhone: map['owner_phone'] as String? ?? '',
        history: history,
      );

  /// parcels хүснэгтийн багана (id-г SQLite өөрөө олгоно).
  Map<String, Object?> toMap() => {
        'track_code': trackCode,
        'description': description,
        'owner_id': ownerId,
        'status': status.name,
        'weight_kg': weightKg,
        'price': price,
        'created_at': createdAt.millisecondsSinceEpoch,
      };
}
