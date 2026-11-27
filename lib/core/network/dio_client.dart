import 'package:dio/dio.dart';
import 'api_endpoints.dart';

class DioClient {
  DioClient._();

  static Dio? _instance;

  static Dio get instance {
    _instance ??= _createDio();
    return _instance!;
  }

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(_QatraInterceptor());
    return dio;
  }
}

class _QatraInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final customException = _mapDioError(err);
    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: customException,
        message: customException.message,
      ),
    );
  }

  QatraApiException _mapDioError(DioException err) {
    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.unknown) {
      return const QatraApiException(
        message: 'لا يوجد اتصال بالإنترنت. تحقق من اتصالك وأعد المحاولة.',
        code: 0,
      );
    }

    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout) {
      return const QatraApiException(
        message: 'انتهت مهلة الاتصال. تحقق من سرعة الإنترنت وأعد المحاولة.',
        code: 0,
      );
    }

    final statusCode = err.response?.statusCode;
    switch (statusCode) {
      case 400:
        return const QatraApiException(
          message: 'البيانات المرسلة غير صحيحة. الرجاء التحقق والمحاولة مجدداً.',
          code: 400,
        );
      case 403:
        return const QatraApiException(
          message: 'ليس لديك صلاحية لإجراء هذه العملية.',
          code: 403,
        );
      case 404:
        return const QatraApiException(
          message: 'البيانات المطلوبة غير موجودة.',
          code: 404,
        );
      case 429:
        return const QatraApiException(
          message: 'لقد تجاوزت الحد اليومي للبلاغات. يمكنك إرسال بلاغ جديد غداً.',
          code: 429,
        );
      case 500:
      case 502:
      case 503:
        return const QatraApiException(
          message: 'حدث خطأ في الخادم. الرجاء المحاولة لاحقاً.',
          code: 500,
        );
      default:
        return QatraApiException(
          message: 'حدث خطأ غير متوقع (${statusCode ?? "غير معروف"}). الرجاء المحاولة مجدداً.',
          code: statusCode ?? -1,
        );
    }
  }
}

class QatraApiException implements Exception {
  final String message;
  final int code;

  const QatraApiException({required this.message, required this.code});

  @override
  String toString() => message;
}
