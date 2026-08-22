import 'package:flutter/material.dart';
import 'package:free_video/app/app_theme.dart';
import 'package:free_video/app/app_routes.dart';
import 'package:free_video/pages/home/home_page.dart';
import 'package:free_video/pages/live/live_page.dart';
import 'package:free_video/pages/tv/tv_page.dart';
import 'package:free_video/widgets/common/app_drawer.dart';

/// 底部导航 Shell：首页 / 直播 / 电视 三个 tab
/// 使用 IndexedStack 保留各 tab 页面状态，避免切换重建
class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _openDrawer() {
    if (_currentIndex == 0) {
      _scaffoldKey.currentState?.openDrawer();
    }
  }

  void _goToSource() {
    Navigator.pushNamed(context, AppRoutes.source);
  }

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(onAvatarTap: _openDrawer, onMenuTap: _goToSource),
      LivePage(onAvatarTap: _openDrawer, onMenuTap: _goToSource),
      TvPage(onAvatarTap: _openDrawer, onMenuTap: _goToSource),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isHome = _currentIndex == 0;
    final body = IndexedStack(
      index: _currentIndex,
      children: _pages,
    );

    return Scaffold(
      key: _scaffoldKey,
      drawer: isHome ? const AppDrawer() : null,
      body: body,
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (i) => setState(() => _currentIndex = i),
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: const Color(0xFF888888),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: '首页'),
        BottomNavigationBarItem(
            icon: Icon(Icons.live_tv_outlined), label: '直播'),
        BottomNavigationBarItem(icon: Icon(Icons.tv_outlined), label: '电视'),
      ],
    );
  }
}
