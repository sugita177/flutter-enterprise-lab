import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// 認証状態を保持・通知するシンプルな状態ホルダー
/// （ログイン/ログアウト時に GoRouter へ再評価を通知するために使用）
final ValueNotifier<bool> demoAuthNotifier = ValueNotifier<bool>(false);

/// Phase 2 - Step 4:
/// go_router による宣言的ルーティング、認証ガード (redirect)、パスパラメータ、
/// および標準 Navigator との使い分けの演習
GoRouter createDemoRouter() {
  return GoRouter(
    initialLocation: '/',
    // (1): demoAuthNotifier の変化を監視し、ログイン/ログアウト時に
    // redirect を自動再実行させるため `refreshListenable: demoAuthNotifier` を設定してください。
    refreshListenable: demoAuthNotifier,
    redirect: (context, state) {
      final isLoggedIn = demoAuthNotifier.value;
      final isGoingToLogin = state.matchedLocation == '/login';

      // (2): 認証ガードを実装してください。
      // 1. 未ログイン (!isLoggedIn) かつ '/login' 以外へ行こうとしている場合は '/login' を返す
      // 2. ログイン済み (isLoggedIn) かつ '/login' にいる場合は '/' を返す
      // 3. それ以外は null（リダイレクトしない）を返す
      if (!isLoggedIn && !isGoingToLogin) {
        return '/login';
      }
      if (isLoggedIn && isGoingToLogin) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const _LoginScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const _MenuScreen(),
        routes: [
          // ネストされたルート: '/detail/:terminalId'
          GoRoute(
            path: 'detail/:terminalId',
            builder: (context, state) {
              // (3): state.pathParameters['terminalId'] から端末IDを取得し
              // _DetailScreen へ渡してください（null の場合は 'UNKNOWN'）。
              final terminalId =
                  state.pathParameters['terminalId'] ?? 'UNKNOWN';
              return _DetailScreen(terminalId: terminalId);
            },
          ),
        ],
      ),
    ],
  );
}

class RoutingDemoApp extends StatelessWidget {
  RoutingDemoApp({super.key});

  final GoRouter _router = createDemoRouter();

  @override
  Widget build(BuildContext context) {
    // GoRouter を使うときは MaterialApp.router を使います
    return MaterialApp.router(
      title: 'Routing Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.indigo)),
      routerConfig: _router,
    );
  }
}

class _LoginScreen extends StatelessWidget {
  const _LoginScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('端末ログイン')),
      body: Center(
        child: ElevatedButton.icon(
          onPressed: () {
            // (4): demoAuthNotifier.value = true; に更新してログイン状態にしてください。
            // refreshListenable + redirect により、手動で画面遷移しなくても自動で '/' へ移動します！
            demoAuthNotifier.value = true;
          },
          icon: const Icon(Icons.login),
          label: const Text('作業員としてログイン'),
        ),
      ),
    );
  }
}

class _MenuScreen extends StatelessWidget {
  const _MenuScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('業務メニュー'),
        actions: [
          IconButton(
            onPressed: () {
              // ログアウト: false に戻すと redirect により自動で '/login' へ戻されます
              demoAuthNotifier.value = false;
            },
            icon: const Icon(Icons.logout),
            tooltip: 'ログアウト',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                // (5): context.go('/detail/HT-001') で詳細画面へ遷移してください。
                context.go('/detail/HT-001');
              },
              icon: const Icon(Icons.info_outline),
              label: const Text('端末 HT-001 の詳細へ (go_router)'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                // 標準の Navigator.push を使って一時的なヘルプ画面を開く例
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const _QuickHelpPage(),
                  ),
                );
              },
              icon: const Icon(Icons.help_outline),
              label: const Text('操作ヘルプを開く (標準 Navigator.push)'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailScreen extends StatelessWidget {
  final String terminalId;

  const _DetailScreen({required this.terminalId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('端末詳細: $terminalId')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '端末ID: $terminalId',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: const Text('メニューへ戻る (pop)'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickHelpPage extends StatelessWidget {
  const _QuickHelpPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('操作ヘルプ')),
      body: const Center(child: Text('ここは URL を持たない一時的なヘルプ画面です')),
    );
  }
}
