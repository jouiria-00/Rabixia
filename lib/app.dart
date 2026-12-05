import 'package:flutter/material.dart';
import 'data/demo_state.dart';
import 'features/agent/agent_screen.dart';
import 'features/graphs/graphs_screen.dart';
import 'features/home/home_screen.dart';
import 'features/learning/learning_screen.dart';
import 'features/market/market_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/practice/practice_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/progress/progress_screen.dart';
import 'features/scan/scan_screen.dart';
import 'features/seller/seller_screen.dart';
import 'navigation/screen_catalog.dart';
import 'shared/theme.dart';

class RabixiaApp extends StatefulWidget {
  const RabixiaApp({
    super.key,
    this.initialRoute = '/launch',
    this.state,
    this.preview = false,
  });
  final String initialRoute;
  final DemoState? state;
  final bool preview;
  @override
  State<RabixiaApp> createState() => _RabixiaAppState();
}

class _RabixiaAppState extends State<RabixiaApp> {
  late final DemoState state = widget.state ?? DemoState();

  @override
  void dispose() {
    if (widget.state == null) state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, child) => MaterialApp(
      title: 'Rabixia',
      debugShowCheckedModeBanner: false,
      theme: rabixiaTheme(Brightness.light),
      darkTheme: rabixiaTheme(Brightness.dark),
      themeMode: state.dark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: widget.initialRoute,
      onGenerateInitialRoutes: (route) => [
        if (widget.preview && route != '/home')
          makeRoute(const RouteSettings(name: '/home')),
        makeRoute(RouteSettings(name: route)),
      ],
      onGenerateRoute: makeRoute,
    ),
  );

  Route<void> makeRoute(RouteSettings settings) => MaterialPageRoute<void>(
    settings: settings,
    builder: (_) => ListenableBuilder(
      listenable: state,
      builder: (context, child) =>
          buildScreen(findScreen(settings.name) ?? screens[27]),
    ),
  );

  Widget buildScreen(ScreenInfo screen) {
    final key = ValueKey(screen.route);
    final group = screen.group;
    final route = screen.route;
    if (group <= 2) {
      return OnboardingScreen(
        key: key,
        route: route,
        state: state,
        preview: widget.preview,
      );
    }
    if (group == 3) {
      return AgentScreen(
        key: key,
        route: route,
        state: state,
        preview: widget.preview,
      );
    }
    if (group == 4) {
      return GraphScreen(
        key: key,
        route: route,
        state: state,
        preview: widget.preview,
      );
    }
    if (group == 5) return HomeScreen(route: route, state: state);
    if (group == 6) return ProfileScreen(key: key, route: route, state: state);
    if (group == 7 || group == 8) {
      return LearningScreen(
        key: key,
        route: route,
        state: state,
        preview: widget.preview,
      );
    }
    if (group == 9 || group == 10) {
      return PracticeScreen(key: key, route: route, state: state);
    }
    if (group == 11) return ProgressScreen(route: route, state: state);
    if (group == 12 || group == 15) {
      return MarketScreen(
        key: key,
        route: route,
        state: state,
        preview: widget.preview,
      );
    }
    if (group == 13 || group == 14) {
      return ScanScreen(
        key: key,
        route: route,
        state: state,
        preview: widget.preview,
      );
    }
    return SellerScreen(
      key: key,
      route: route,
      state: state,
      preview: widget.preview,
    );
  }
}
