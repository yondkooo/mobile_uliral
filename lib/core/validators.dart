// TextFormField.validator: зөв бол null, буруу бол хэрэглэгчид харуулах мессеж.

import 'cargo_rules.dart';

String? validateName(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Нэрээ оруулна уу';
  if (v.length < 2) return 'Хамгийн багадаа 2 тэмдэгт';
  return null;
}

/// 8 оронтой, 6–9-өөр эхэлнэ.
String? validatePhone(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Утасны дугаараа оруулна уу';
  if (!RegExp(r'^[6-9][0-9]{7}$').hasMatch(v)) return '8 оронтой, 6–9-өөр эхэлсэн дугаар оруулна уу';
  return null;
}

String? validatePassword(String? value) {
  final v = value ?? '';
  if (v.isEmpty) return 'Нууц үгээ оруулна уу';
  if (v.length < 6) return 'Хамгийн багадаа 6 тэмдэгт';
  return null;
}

String normalizeTrackCode(String value) => value.trim().toUpperCase();

/// 8–20 тэмдэгт, зөвхөн латин үсэг, тоо.
String? validateTrackCode(String? value) {
  final v = normalizeTrackCode(value ?? '');
  if (v.isEmpty) return 'Трак кодоо оруулна уу';
  if (v.length < 8 || v.length > 20) return 'Трак код 8–20 тэмдэгт байна';
  if (!RegExp(r'^[A-Z0-9]+$').hasMatch(v)) return 'Зөвхөн латин үсэг, тоо оруулна уу';
  return null;
}

String? validateDescription(String? value) {
  if ((value?.trim() ?? '').isEmpty) return 'Барааны тайлбар оруулна уу';
  return null;
}

/// «2.5» ба «2,5» хоёуланг хүлээж авна. Грамм хүртэл (3 орон) нарийвчлалтай.
double? parseWeight(String? value) {
  final v = (value ?? '').trim().replaceAll(',', '.');
  return RegExp(r'^\d+(\.\d{1,3})?$').hasMatch(v) ? double.parse(v) : null;
}

/// 0-ээс их, 1000 кг хүртэл.
String? validateWeight(String? value) {
  if ((value ?? '').trim().isEmpty) return 'Жингээ оруулна уу';
  final kg = parseWeight(value);
  if (kg == null) return 'Тоо оруулна уу (жишээ: 2.5, таслалаас хойш 3 орон хүртэл)';
  if (kg <= 0) return 'Жин 0-ээс их байна';
  if (kg > maxWeightKg) return 'Жин $maxWeightKg кг-аас ихгүй байна';
  return null;
}
