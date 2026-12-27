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
    final status = parcel.status;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusIcon(status: status),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(status.label,
                      style: TextStyle(
                          color: status.color, fontSize: 17, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            StatusProgress(status: status),
            const SizedBox(height: 20),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(parcel.trackCode, style: trackCodeStyle.copyWith(fontSize: 24)),
            ),
            const SizedBox(height: 4),
            Text(parcel.description, style: const TextStyle(color: AppColors.muted, fontSize: 15)),
            const Divider(height: 36, color: AppColors.line),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _Fact('Жин', formatWeight(parcel.weightKg))),
                Expanded(child: _Fact('Үнэ', formatPrice(parcel.price))),
              ],
            ),
            if (showOwner) ...[
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _Fact('Эзэн', parcel.ownerName)),
                  Expanded(child: _Fact('Утас', parcel.ownerPhone)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        ],
      );
}

/// 5 төлөв, орсон огноотойгоо. Хүрээгүй төлөв бүдэг харагдана.
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.history});

  final List<StatusEvent> history;

  @override
  Widget build(BuildContext context) {
    final dates = {for (final e in history) e.status: e.at};
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Төлөвийн түүх',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            for (final status in ParcelStatus.values)
              _TimelineStep(
                status: status,
                date: dates[status],
                nextReached: status.next != null && dates[status.next] != null,
              ),
          ],
        ),
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({required this.status, required this.date, required this.nextReached});

  final ParcelStatus status;
  final DateTime? date;
  final bool nextReached;

  @override
  Widget build(BuildContext context) {
    final reached = date != null;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: reached ? AppColors.ink : Colors.white,
                  border: Border.all(color: reached ? AppColors.ink : AppColors.line, width: 2),
                ),
                child: reached ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
              ),
              if (status.next != null)
                Expanded(
                  child: Container(width: 2, color: nextReached ? AppColors.ink : AppColors.line),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(status.label,
                      style: TextStyle(
                        color: reached ? AppColors.ink : AppColors.muted,
                        fontWeight: reached ? FontWeight.w600 : FontWeight.w400,
                      )),
                  if (reached)
                    Text(formatDateTime(date!),
                        style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
