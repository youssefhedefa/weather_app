import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class ApiLoggerInterceptor extends Interceptor {
  final Logger logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 75,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    logger.i(
      '┌─────────────────────────────────────────────────────────────────────\n'
      '│ 🚀 REQUEST\n'
      '├─────────────────────────────────────────────────────────────────────\n'
      '│ Method: ${options.method}\n'
      '│ URL: ${options.uri}\n'
      '│ Headers: ${_formatHeaders(options.headers)}\n'
      '│ Query Parameters: ${options.queryParameters}\n'
      '│ Body: ${options.data ?? 'No body'}\n'
      '└─────────────────────────────────────────────────────────────────────',
    );
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    logger.i(
      '┌─────────────────────────────────────────────────────────────────────\n'
      '│ ✅ RESPONSE\n'
      '├─────────────────────────────────────────────────────────────────────\n'
      '│ Status Code: ${response.statusCode}\n'
      '│ URL: ${response.requestOptions.uri}\n'
      '│ Headers: ${_formatHeaders(response.headers.map)}\n'
      '│ Response Data: ${_formatResponseData(response.data)}\n'
      '└─────────────────────────────────────────────────────────────────────',
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    logger.e(
      '┌─────────────────────────────────────────────────────────────────────\n'
      '│ ❌ ERROR\n'
      '├─────────────────────────────────────────────────────────────────────\n'
      '│ URL: ${err.requestOptions.uri}\n'
      '│ Method: ${err.requestOptions.method}\n'
      '│ Error Type: ${err.type}\n'
      '│ Error Message: ${err.message}\n'
      '│ Status Code: ${err.response?.statusCode ?? 'No status code'}\n'
      '│ Response Data: ${err.response?.data ?? 'No response data'}\n'
      '└─────────────────────────────────────────────────────────────────────',
    );
    super.onError(err, handler);
  }

  String _formatHeaders(Map<String, dynamic> headers) {
    if (headers.isEmpty) return 'No headers';
    final buffer = StringBuffer('\n');
    headers.forEach((key, value) {
      buffer.writeln('│   $key: $value');
    });
    return buffer.toString().trimRight();
  }

  String _formatResponseData(dynamic data) {
    if (data == null) return 'No data';

    // If data is too large, show truncated version
    final dataString = data.toString();
    if (dataString.length > 500) {
      return '${dataString.substring(0, 500)}...\n│   (Response truncated - ${dataString.length} total characters)';
    }
    return dataString;
  }
}

