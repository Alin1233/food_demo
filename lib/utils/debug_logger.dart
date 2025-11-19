class DebugLogger {
  final StringBuffer _buffer = StringBuffer();

  void info(String message) => _buffer.writeln(message);

  void logRequest(String url, String method, {dynamic body}) {
    _buffer.writeln("--- API REQUEST ($method) ---");
    _buffer.writeln("URL: $url");
    if (body != null) {
      String bodyStr = body.toString();
      _buffer.writeln(
        "Body: ${bodyStr.length > 200 ? '${bodyStr.substring(0, 200)}... [truncated]' : bodyStr}",
      );
    }
  }

  void logResponse(int statusCode, String body) {
    _buffer.writeln("\n--- API RESPONSE ---");
    _buffer.writeln("Status: $statusCode");
    _buffer.writeln(
      "Body: ${body.length > 500 ? '${body.substring(0, 500)}...' : body}",
    );
  }

  void logError(dynamic e) {
    _buffer.writeln("\n--- EXCEPTION ---");
    _buffer.writeln(e.toString());
  }

  String get output => _buffer.toString();
}
