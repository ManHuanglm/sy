# Flutter项目模板（Riverpod \+ Dio \+ 代码规范配置）

# 1、analysis\_options\.yaml（完整可直接复制使用）

放到项目根目录，和pubspec\.yaml同级

```YAML
# analysis_options.yaml
include: package:flutter_lints/flutter.yaml

# 自定义linter规则
linter:
  rules:
    # const 构造强制
    prefer_const_constructors: true
    prefer_const_literals_to_create_immutables: true
    prefer_const_constructors_in_immutables: true

    # 返回类型强制
    always_declare_return_types: true

    # super 参数简写
    use_super_parameters: true

    # 禁止 print，统一日志工具
    avoid_print: true

    # 无用 this
    unnecessary_this: true

    # 空安全相关
    prefer_null_aware_operators: true
    prefer_conditional_assignment: true

    # import 规范
    avoid_relative_lib_imports: true
    prefer_relative_imports: false

    # 格式化 & 代码风格
    unawaited_futures: true
    await_only_futures: true
    camel_case_extensions: true
    camel_case_types: true
    constant_identifier_names: true
    file_names: true
    non_constant_identifier_names: true
    prefer_final_fields: true
    prefer_final_in_for_each: true
    prefer_is_empty: true
    prefer_is_not_empty: true
    prefer_single_quotes: true
    sort_child_properties_last: true
    type_annotate_public_apis: true

    # 关闭部分过于严格规则，团队可按需开启
    omit_local_variable_types: false
    lines_longer_than_80_chars: false

analyzer:
  strong-mode:
    implicit-casts: false
    implicit-dynamic: false
  errors:
    # 将警告提升为错误，提交前必须修复
    avoid_print: error
    always_declare_return_types: error
    avoid_relative_lib_imports: error
    unawaited_futures: warning
    prefer_const_constructors: warning
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
    - "build/**"
    - "lib/generated/**"
```

> 使用命令校验代码：

```Bash
# 格式化全部代码
dart format .
# 静态代码检查
flutter analyze
```

---

# 2、Flutter项目模板（Riverpod \+ Dio 分层模板）

> 目录完全对齐上一节规范，只贴关键示例代码

## 目录总览

```Plaintext
lib
├── main.dart
├── app
│   ├── app.dart
│   ├── app_routes.dart
│   └── app_theme.dart
├── core
│   ├── constants
│   │   ├── app_constants.dart
│   │   └── api_constants.dart
│   ├── extensions
│   │   └── string_ext.dart
│   └── utils
│       ├── logger_util.dart
│       └── toast_util.dart
├── network
│   ├── dio_client.dart
│   └── base_response.dart
├── models
│   └── user_model.dart
├── repositories
│   └── user_repository.dart
├── providers
│   └── user_provider.dart
├── widgets
│   └── common
│       └── app_button.dart
└── pages
    ├── home
    │   ├── home_page.dart
    │   └── widgets
    │       └── user_item_widget.dart
    └── mine
        └── mine_page.dart
```

### pubspec\.yaml 依赖片段（需要的库）

```YAML
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.5.1
  dio: ^5.7.0
  json_annotation: ^4.9.0
  fluttertoast: ^8.2.8

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  build_runner: ^2.4.12
  json_serializable: ^6.8.0
```

---

## 关键文件示例代码

### lib/main\.dart

```Dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:demo/app/app.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}
```

### lib/app/app\.dart

```Dart
import 'package:flutter/material.dart';
import 'package:demo/app/app_routes.dart';
import 'package:demo/app/app_theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Template',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}
```

### lib/app/app\_routes\.dart

```Dart
import 'package:flutter/material.dart';
import 'package:demo/pages/home/home_page.dart';
import 'package:demo/pages/mine/mine_page.dart';

class AppRoutes {
  static const String home = '/home';
  static const String mine = '/mine';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case mine:
        return MaterialPageRoute(builder: (_) => const MinePage());
      default:
        return MaterialPageRoute(
          builder: (_) => const HomePage(),
        );
    }
  }
}
```

### lib/app/app\_theme\.dart

```Dart
import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xff1677ff);
  static const Color textPrimary = Color(0xff333333);
  static const Color textSecondary = Color(0xff999999);
  static const Color bgPage = Color(0xfff5f7fa);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.bgPage,
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontSize: 18, color: AppColors.textPrimary),
        bodyMedium: TextStyle(fontSize: 14, color: AppColors.textPrimary),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData.dark();
  }
}
```

### lib/core/constants/api\_constants\.dart

```Dart
class ApiConstants {
  static const String baseUrl = 'https://api.example.com';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static const String getUserInfo = '/user/info';
}
```

### lib/core/utils/logger\_util\.dart

```Dart
import 'dart:developer' as dev;

class LoggerUtil {
  static bool enableLog = true;

  static void d(String msg) {
    if (!enableLog) return;
    dev.log('【D】$msg');
  }

  static void e(String msg, [Object? error]) {
    if (!enableLog) return;
    dev.log('【E】$msg', error: error);
  }
}
```

### lib/network/base\_response\.dart

```Dart
class BaseResponse<T> {
  final int code;
  final String msg;
  final T? data;

  BaseResponse({
    required this.code,
    required this.msg,
    this.data,
  });

  bool get isSuccess => code == 200;

  factory BaseResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json)? fromJsonT,
  ) {
    return BaseResponse(
      code: json['code'] as int,
      msg: json['msg'] as String,
      data: fromJsonT != null ? fromJsonT(json['data']) : json['data'] as T?,
    );
  }
}
```

### lib/network/dio\_client\.dart

```Dart
import 'package:dio/dio.dart';
import 'package:demo/core/constants/api_constants.dart';
import 'package:demo/core/utils/logger_util.dart';
import 'package:demo/network/base_response.dart';

class DioClient {
  static final DioClient instance = DioClient._internal();
  late Dio dio;

  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );
    _addInterceptor();
  }

  void _addInterceptor() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          LoggerUtil.d('Request: ${options.uri}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          LoggerUtil.d('Response: ${response.data}');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          LoggerUtil.e('DioError', e);
          return handler.next(e);
        },
      ),
    );
  }

  Future<BaseResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic json) fromJsonT,
  }) async {
    final res = await dio.get(path, queryParameters: queryParameters);
    return BaseResponse.fromJson(res.data, fromJsonT);
  }

  Future<BaseResponse<T>> post<T>(
    String path, {
    dynamic data,
    required T Function(dynamic json) fromJsonT,
  }) async {
    final res = await dio.post(path, data: data);
    return BaseResponse.fromJson(res.data, fromJsonT);
  }
}
```

### lib/models/user\_model\.dart

```Dart
import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final int id;
  final String userName;
  final String avatar;

  UserModel({
    required this.id,
    required this.userName,
    required this.avatar,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}
```

> 生成序列化命令：

```Bash
dart run build_runner build
```

### lib/repositories/user\_repository\.dart

```Dart
import 'package:demo/core/constants/api_constants.dart';
import 'package:demo/models/user_model.dart';
import 'package:demo/network/dio_client.dart';

class UserRepository {
  Future<UserModel> getUserInfo() async {
    final resp = await DioClient.instance.get(
      ApiConstants.getUserInfo,
      fromJsonT: (json) => UserModel.fromJson(json as Map<String, dynamic>),
    );
    if (!resp.isSuccess) {
      throw Exception(resp.msg);
    }
    return resp.data!;
  }
}
```

### lib/providers/user\_provider\.dart

```Dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:demo/models/user_model.dart';
import 'package:demo/repositories/user_repository.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

final userInfoProvider = FutureProvider.autoDispose<UserModel>((ref) async {
  final repo = ref.watch(userRepositoryProvider);
  return await repo.getUserInfo();
});
```

### lib/widgets/common/app\_button\.dart

```Dart
import 'package:flutter/material.dart';
import 'package:demo/app/app_theme.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const AppButton({
    super.key,
    required this.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onPressed: onTap,
        child: Text(text),
      ),
    );
  }
}
```

### lib/pages/home/home\_page\.dart（页面示例）

```Dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:demo/providers/user_provider.dart';
import 'package:demo/widgets/common/app_button.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userInfoProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('首页')),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('错误：$err')),
        data: (user) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('用户名：${user.userName}'),
                const SizedBox(height: 20),
                AppButton(
                  text: '去我的页面',
                  onTap: () {
                    Navigator.pushNamed(context, '/mine');
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
```

### lib/pages/mine/mine\_page\.dart

```Dart
import 'package:flutter/material.dart';

class MinePage extends StatelessWidget {
  const MinePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: const Center(child: Text('Mine Page')),
    );
  }
}
```

---

# 使用说明

1. 将 `analysis_options.yaml` 放到项目根目录；

2. 复制目录结构和示例代码；

3. 在pubspec添加依赖；

4. 运行 `dart run build_runner build` 生成json序列化`.g.dart`文件；

5. 提交代码前执行：

```Bash
dart format .
flutter analyze
```
