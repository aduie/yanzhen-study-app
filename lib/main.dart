// ============================================================
// main.dart - 应用入口
// 对应 Android MainActivity.kt + Application.kt：
//   class MyApplication : Application() {
//       override fun onCreate() {
//           super.onCreate()
//           // 初始化 Hilt, Room, etc.
//       }
//   }
//
// Provider 对应 Hilt 依赖注入
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/database/app_database.dart';
import 'domain/usecase/tts_service.dart';
import 'viewmodel/study_view_model.dart';
import 'ui/theme/app_theme.dart';
import 'ui/home/home_screen.dart';
import 'ui/flashcard/flash_card_screen.dart';
import 'ui/practice/practice_screen.dart';
import 'ui/audio/audio_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化 Hive 数据库（对应 Android Room 初始化）
  await AppDatabase.initialize();

  runApp(
    // 多 Provider 注入（对应 Hilt 的 @InstallIn(SingletonComponent::class)）
    MultiProvider(
      providers: [
        // ViewModel Provider
        ChangeNotifierProvider(create: (_) => StudyViewModel()),
        // TTS Service Provider（全局单例，跨页面保持状态）
        ChangeNotifierProvider(create: (_) => TtsService()),
      ],
      child: const YanZhenApp(),
    ),
  );
}

/// 研真 App 根组件
class YanZhenApp extends StatelessWidget {
  const YanZhenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '研真',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainNavigationPage(),
    );
  }
}

// ============================================================
// MainNavigationPage - 底部导航主框架
// 对应 Android 的 BottomNavigationView + NavHostFragment
// ============================================================
class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;

  // 四个主页面（对应 Navigation Graph 中的 destination）
  static const List<Widget> _pages = [
    HomeScreen(),
    FlashCardScreen(),
    PracticeScreen(),
    AudioScreen(),
  ];

  // 底部导航项
  static const List<_NavItem> _navItems = [
    _NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: '首页',
    ),
    _NavItem(
      icon: Icons.style_outlined,
      activeIcon: Icons.style_rounded,
      label: '闪卡',
    ),
    _NavItem(
      icon: Icons.quiz_outlined,
      activeIcon: Icons.quiz_rounded,
      label: '练习',
    ),
    _NavItem(
      icon: Icons.volume_up_outlined,
      activeIcon: Icons.volume_up_rounded,
      label: '有声',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return MainTabController(
      onFileTapped: (ctx, file, vm) {
        // 点击文件卡片时跳转到闪卡页
        setState(() => _selectedIndex = 1);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.backgroundWhite,
        border: Border(
          top: BorderSide(color: AppTheme.surfaceBorder, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(_navItems.length, (index) {
              final item = _navItems[index];
              final isSelected = _selectedIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedIndex = index),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          isSelected ? item.activeIcon : item.icon,
                          key: ValueKey(isSelected),
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : AppTheme.textHint,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: AppTheme.fontXS,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : AppTheme.textHint,
                        ),
                      ),
                      // 选中指示点
                      const SizedBox(height: 3),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: isSelected ? 4 : 0,
                        height: isSelected ? 4 : 0,
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ─── 导航项数据模型 ────────────────────────────────────────────
class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
