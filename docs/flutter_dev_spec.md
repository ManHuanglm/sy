# Flutter 软件开发规范

# Flutter 软件开发规范

> 涵盖项目结构、命名、代码格式、Dart 编码、状态管理、Widget、性能、资源、Git、注释，适合团队协作。基于 Dart 官方规范 \+ Flutter 最佳实践。
> 
> 

## 一、项目目录结构（推荐）

```Plain Text
lib/
├── main.dart                 # 程序入口
├── app/                      # App全局配置
│   ├── app.dart              # MaterialApp根组件
│   ├── routes.dart           # 路由定义
│   └── theme.dart            # 主题、颜色、字体
├── core/                     # 核心基础层
│   ├── constants/            # 常量(字符串、key、时间、正则)
│   ├── utils/                # 工具类(日期、加密、格式化)
│   ├── extensions/           # Dart扩展方法
│   ├── exceptions/           # 自定义异常
│   └── helpers/              # 通用辅助方法
├── network/                  # 网络层
│   ├── api.dart              # api地址
│   ├── dio_client.dart       # dio封装、拦截器
│   └── response_model.dart   # 通用响应实体
├── models/                   # 数据模型，json序列化实体
├── repositories/             # 仓库层，业务数据聚合(网络+本地缓存)
├── providers/                # 状态管理(riverpod/bloc/provider)
├── widgets/                  # 全局公共组件
│   ├── common/               # 通用基础组件 Button/Dialog/Loading
│   └── business/             # 业务通用组件
└── pages/                    # 业务页面，按模块分包
    ├── home/
    │   ├── home_page.dart
    │   ├── home_provider.dart
    │   └── widgets/          # 当前页面私有小组件
    └── mine/
```

> 原则：**页面私有 Widget 放在本页面 widgets 文件夹，不要放到全局 widgets**
> 
> 

## 二、命名规范

### 1\. 文件 \& 文件夹

- 文件、文件夹：**小写 \+ 下划线 snake\_case**

```dart
// ✅ good
home_page.dart
user_repository.dart
dio_client.dart
// ❌ bad
HomePage.dart userRepository.dart
```

### 2\. 类名 \(Widget、Model、Bloc\)：大驼峰 PascalCase

```dart
class UserInfoPage extends StatelessWidget {}
class UserResponse {}
```

### 3\. 变量、函数、参数：小驼峰 camelCase

```dart
// ✅
final String userName;
void fetchUserInfo(){}
// ❌
final String UserName;
```

### 4\. 常量：优先小驼峰，或者全大写下划线

```dart
// 推荐
const int pageSize = 20;
// 也允许
const int PAGE_SIZE = 20;
```

### 5\. 私有变量 / 函数：下划线开头 `_`

```dart
final String _token;
void _parseData(){}
```

### 6\. 枚举 PascalCase，枚举值小驼峰

```dart
enum OrderStatus { pending, paid, finished }
```

### 7\. 导入规范

1. dart 官方库优先，再 flutter，再第三方，再本地，空行隔开

2. **禁止相对导入上级，尽量使用包导入 ****`import 'package:xxx/...'`**

3. 不要导入整个库 show/hide 按需导入

```dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import 'package:demo/core/utils.dart';
```

## 三、Widget 编写规范

### 1\. Stateless / Stateful

- 无状态用`StatelessWidget`；有状态才用`StatefulWidget`

- Widget 构造函数**必须加 ****`key? key`**

- 成员变量全部用`final`，不可变优先

```dart
// ✅
class UserCard extends StatelessWidget {
  final String name;
  const UserCard({super.key, required this.name});
  ...
}
```

### 2\. 拆分 Widget 原则

> 大 build 函数一定要拆分，build 函数不要超过 80 行
> 
> 

- 页面内局部 UI，抽成私有 Widget `_UserHeader()`，放在页面文件内或者页面 widgets 文件夹

- 多处复用抽至全局 widgets

- ❌不要在 build 里面写大量逻辑，逻辑移到方法 /provider

### 3\. 避免嵌套地狱

不滥用链式嵌套，适当拆组件，或者使用`Column、Row`，避免多层`Padding→Container→Padding`嵌套

### 4\. 布局约束

- 尽量使用`Expanded/Flexible`，避免硬编码宽高

- 不要滥用`Container(width: double.infinity)`，优先`SizedBox.expand`

### 5\. 不要在 build 做业务逻辑

❌禁止：网络请求、计算、写本地存储放在 build \(\)，build 会重复执行

### 6\. const 优化

能加`const`就加上，减少重建

```dart
const SizedBox(height:12),
const Text("hello"),
```

## 四、Dart 代码规范

### 1\. 格式化

项目开启 `dart format`，保存自动格式化，不要手动调换行。
`analysis_options.yaml` 强制规则。

```yaml
# analysis_options.yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    prefer_const_constructors: true
    prefer_const_literals_to_create_immutables: true
    avoid_print: true
    unnecessary_this: true
    use_super_parameters: true
    always_declare_return_types: true
```

### 2\. 类型

- 尽量不要`var`，优先明确类型，简单局部循环可 var

- 禁止 `dynamic`，优先泛型 Object?

- 空安全严格遵守，能非空就不要用可空`?`

```dart
// ✅
String getName(){}
// ❌
getName(){} //不写返回类型
dynamic data;
```

### 3\. 打印

禁止直接`print()`，封装日志工具类，release 环境关闭输出

### 4\. 异步

- 所有 async 函数必须写返回类型 `Future<T>`

- 必须 try‑catch 捕获异常，不要裸 await

```dart
Future<void> loadData() async {
  try {
    await api.fetch();
  }catch(e){
    //处理错误
  }
}
```

### 5\. ?? 、?\. 优先，少用 if 判断空

```dart
final name = user?.name ?? "未知";
```

## 五、状态管理规范

> 以 Riverpod 推荐，Bloc 也适用
> 
> 

1. UI 页面只负责展示，业务逻辑放到 Provider/Repository 层

2. Widget 不要存放业务状态，只放 UI 临时状态（输入框、开关）

3. Repository 层：负责数据源聚合（网络、本地存储），Provider 调用 Repository

4. 禁止在 Widget 直接调用 Dio，全部走 repository

分层：
`Widget → Provider → Repository → Network/LocalStorage`

## 六、网络层规范

1. Dio 全局单例，统一拦截器（token、错误处理、日志）

2. 统一封装返回模型，不要直接解析 dynamic json

3. 接口地址统一管理，不要硬编码字符串

4. 区分成功 / 错误状态码，统一异常封装，向上抛出，页面统一处理 toast 提示

5. 请求增加超时时间

## 七、模型规范

1. 使用 json\_serializable 自动生成序列化，禁止手写 fromJson

2. 模型字段全部 final，构造 const 优先

3. 模型只存数据，不写业务逻辑，业务逻辑交给 Repository

```dart
@JsonSerializable()
class User {
  final int id;
  final String name;
  User({required this.id,required this.name});
  factory User.fromJson(Map<String,dynamic> json)=>_$UserFromJson(json);
  Map<String,dynamic> toJson()=>_$UserToJson(this);
}
```

## 八、路由规范

1. 统一管理路由名称常量，不要硬编码字符串路由名

2. 使用命名路由 / GoRouter，不推荐直接`Navigator.push(MaterialPageRoute(builder:...))`到处写

3. 参数传递：使用路由参数，避免全局传参

## 九、资源管理

1. 图片、字体放在`assets`，在 pubspec\.yaml 声明

2. 图片路径使用常量管理，禁止代码硬写`Image.asset("assets/xxx.png")`

3. 颜色、字体、尺寸全部抽离 theme 常量，不要写死`Colors.red, 20`

```dart
class AppColors{
  static const Color primary = Color(0xff1677ff);
}
```

## 十、注释规范

1. 类、公共方法写文档注释 `///`，说明功能、参数、返回值

2. 复杂业务逻辑写行注释，简单逻辑不写废话注释

3. `// TODO: 待实现`标记待完成代码

```dart
/// 获取用户信息
/// [userId] 用户id
Future<User?> getUser(int userId) async{}
```

## 十一、性能规范

1. ListView 必须提供`itemCount`，尽量使用`ListView.builder`，禁止直接`ListView(children:[...])`大量数据

2. 列表 item 尽量`const`，避免不必要重建

3. 大列表使用`RepaintBoundary`隔离重绘

4. 避免在`build`里面创建对象，不要`build(){ return Text("${DateTime.now()}")}`

5. 图片指定宽高，使用 cache 图片，避免内存暴涨

6. 慎用`setState`，局部状态优先使用状态管理，不要整个页面刷新

## 十二、Git 提交规范

commit message 格式

```Plain Text
feat: 新增登录页面
fix: 修复列表闪退bug
refactor: 重构网络层
docs: 更新注释
style: 格式化代码
```

禁止：随便写 `update`、`modify`

## 十三、代码禁止项

1. ❌ 不要到处写`Navigator.of(context).push`，统一路由管理

2. ❌ 不要硬编码颜色、尺寸、字符串

3. ❌ 不要在 State 直接操作 dio，业务逻辑上移

4. ❌ 不要大量嵌套 Widget，及时拆分组件

5. ❌ 不要裸 print，release 要关闭日志

6. ❌ 不要忽略 async 异常，不写 try‑catch

7. ❌ 不要使用`new`关键字 \(Dart2 后不需要\)

8. ❌ 不要跨页面直接访问 State 成员

## 十四、补充团队建议

1. 项目提交前运行 `dart format . && flutter analyze`，消除警告

2. 禁止提交编译警告到仓库

3. 模块之间低耦合，页面不要直接 import 其他页面内部 widget

4. 工具类只做通用处理，不要写业务代码

