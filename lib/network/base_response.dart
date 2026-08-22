/// 通用响应实体，禁止直接解析 dynamic json（规范第六条）
class BaseResponse<T> {
  final int code;
  final String msg;
  final T? data;

  const BaseResponse({
    required this.code,
    required this.msg,
    this.data,
  });

  bool get isSuccess => code == 200;

  factory BaseResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json)? fromJsonT,
  ) {
    return BaseResponse<T>(
      code: json['code'] as int,
      msg: json['msg'] as String,
      data: fromJsonT != null ? fromJsonT(json['data']) : json['data'] as T?,
    );
  }
}
