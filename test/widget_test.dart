import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:free_video/app/app.dart';

void main() {
  testWidgets('App renders MainScaffold with bottom nav', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MyApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    // 验证底部导航三个 tab 存在
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('直播'), findsOneWidget);
    expect(find.text('电视'), findsOneWidget);
  });
}
