class ApiResponse<T> {
  final T? data;
  final String? error;
  final int? statusCode;

  ApiResponse.success(this.data, {this.statusCode}) : error = null;

  ApiResponse.failure(this.error, {this.statusCode}) : data = null;

  bool get isSuccess => error == null;
}
