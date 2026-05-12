import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/wallet/wallet_screen.dart';
import '../screens/wallet/wallet_transactions_screen.dart';
import '../screens/wallet/connect_wallet_screen.dart';
import '../screens/expense/add_expense_screen.dart';
import '../screens/bills/bill_details_screen.dart';
import '../screens/bills/bill_payment_screen.dart';
import '../screens/bills/bill_receipt_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(BuildContext context) {
  final authProvider = context.read<AppAuthProvider>();

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = authProvider.isLoggedIn;
      final isSplash = state.matchedLocation == '/splash';
      final isOnboarding = state.matchedLocation == '/onboarding';
      final isAuth = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (isSplash || isOnboarding || isAuth) return null;
      if (!isLoggedIn) return '/login';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (c, s) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
      GoRoute(path: '/register', builder: (c, s) => const RegisterScreen()),
      GoRoute(path: '/home', builder: (c, s) => const HomeScreen()),
      GoRoute(path: '/wallet', builder: (c, s) => const WalletScreen()),
      GoRoute(
        path: '/wallet/transactions',
        builder: (c, s) => const WalletTransactionsScreen(),
      ),
      GoRoute(
        path: '/wallet/connect',
        builder: (c, s) => const ConnectWalletScreen(),
      ),
      GoRoute(
        path: '/expense/add',
        builder: (c, s) {
          final extra = s.extra as Map<String, dynamic>?;
          return AddExpenseScreen(type: extra?['type'] ?? 'expense');
        },
      ),
      GoRoute(
        path: '/bills/details',
        builder: (c, s) {
          final extra = s.extra as Map<String, dynamic>?;
          return BillDetailsScreen(billData: extra ?? {});
        },
      ),
      GoRoute(
        path: '/bills/payment',
        builder: (c, s) {
          final extra = s.extra as Map<String, dynamic>?;
          return BillPaymentScreen(billData: extra ?? {});
        },
      ),
      GoRoute(
        path: '/bills/receipt',
        builder: (c, s) {
          final extra = s.extra as Map<String, dynamic>?;
          return BillReceiptScreen(billData: extra ?? {});
        },
      ),
    ],
  );
}
