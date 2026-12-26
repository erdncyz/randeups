/// Kullanıcıya gösterilebilir, iki dilli hata.
class AppException implements Exception {
  final String tr;
  final String en;
  const AppException(this.tr, this.en);

  @override
  String toString() => tr;
}

/// Kullanıcı bilerek vazgeçti (ör. Google penceresini kapattı); hata gösterilmez.
class CancelledException implements Exception {
  const CancelledException();
}
