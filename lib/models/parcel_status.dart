/// Ачааны төлөв. Дараалал нь enum-ийн зарласан дараалалтай ижил.
enum ParcelStatus {
  registered('Бүртгүүлсэн'),
  arrived('Агуулахад ирсэн'),
  inTransit('Тээвэрлэж байна'),
  inUb('УБ-д ирсэн'),
  delivered('Олгосон');

  const ParcelStatus(this.label);

  final String label;

  /// Дараагийн шат. Сүүлийн төлөв бол null.
  ParcelStatus? get next => index + 1 < values.length ? values[index + 1] : null;
}
