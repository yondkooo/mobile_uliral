/// Хэрэглэгчид шууд харуулж болох монгол мессежтэй алдаа.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Интернэт / сервертэй холбогдож чадаагүй.
class OfflineException extends AppException {
  const OfflineException() : super('Интернэт холболтоо шалгана уу');
}

/// catch хийсэн аливаа алдааг хэрэглэгчид ойлгомжтой мессеж болгоно.
String errorMessage(Object error) =>
    error is AppException ? error.message : 'Алдаа гарлаа. Дахин оролдоно уу';
