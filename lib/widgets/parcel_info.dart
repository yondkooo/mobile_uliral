import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'parcel_card.dart';

/// Дэлгэрэнгүй дэлгэцийн үндсэн мэдээлэл (хэрэглэгч, админ хоёуланд).
class ParcelInfo extends StatelessWidget {
  const ParcelInfo({super.key, required this.parcel, this.showOwner = false});

  final Parcel parcel;
  final bool showOwner;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(parcel.trackCode, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(parcel.description),
            const SizedBox(height: 12),
            StatusBadge(status: parcel.status),
            const Divider(height: 32),
            if (showOwner) ...[
              _Row('Эзэн', parcel.ownerName),
              _Row('Утас', parcel.ownerPhone),
            ],
            _Row('Жин', formatWeight(parcel.weightKg)),
            _Row('Үнэ', formatPrice(parcel.price)),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label),
          const SizedBox(width: 16),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

/// 5 төлөв, орсон огноотойгоо. Хүрээгүй төлөв бүдэг харагдана.
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.history});

  final List<StatusEvent> history;

  @override
  Widget build(BuildContext context) {
    final dates = {for (final e in history) e.status: e.at};
    final outline = Theme.of(context).colorScheme.outline;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            for (final status in ParcelStatus.values)
              ListTile(
                dense: true,
                leading: Icon(status.icon, color: dates[status] == null ? outline : status.color),
                title: Text(status.label,
                    style: dates[status] == null ? TextStyle(color: outline) : null),
                trailing: Text(dates[status] == null ? '—' : formatDateTime(dates[status]!)),
              ),
          ],
        ),
      ),
    );
  }
}
