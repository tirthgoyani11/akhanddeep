import 'package:flutter/material.dart';
import '../presentation/screens/splash/splash_screen.dart';
import '../presentation/screens/home/home_screen.dart';
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/screens/auth/registration_screen.dart';
import '../presentation/screens/customer/customer_list_screen.dart';
import '../presentation/screens/customer/customer_form_screen.dart';
import '../presentation/screens/quotation/quotation_flow_screen.dart';
import '../presentation/screens/quotation/quotation_list_screen.dart';
import '../presentation/screens/settings/settings_screen.dart';
import '../domain/entities/customer.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/register':
        return MaterialPageRoute(builder: (_) => const RegistrationScreen());
      case '/home':
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case '/customers':
        return MaterialPageRoute(builder: (_) => const CustomerListScreen());
      case '/add-customer':
        return MaterialPageRoute(builder: (_) => const CustomerFormScreen());
      case '/quotations':
        return MaterialPageRoute(builder: (_) => const QuotationListScreen());
      case '/settings':
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case '/quotation-flow':
        final customer = settings.arguments as Customer;
        return MaterialPageRoute(
          builder: (_) => QuotationFlowScreen(customer: customer),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
