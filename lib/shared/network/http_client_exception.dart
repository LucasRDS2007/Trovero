class HttpClientException implements Exception {
  /// Para o registro do app: não é traduzida, então não vai para a tela.
  final String message;
  final int? statusCode;
  final Object? responseData;

  const HttpClientException({
    required this.message,
    this.statusCode,
    this.responseData,
  });

  @override
  String toString() => message;
}
