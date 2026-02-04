import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_router.dart';
import 'injection_container.dart' as di;
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/customer_provider.dart';
import 'presentation/providers/quotation_provider.dart';

class SolarApp extends StatelessWidget {
  const SolarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(userRepository: di.sl()),
        ),
        ChangeNotifierProvider(
          create: (_) => CustomerProvider(repository: di.sl()),
        ),
        ChangeNotifierProvider(
          create: (_) => QuotationProvider(
            masterDataRepository: di.sl(),
            quotationRepository: di.sl(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Akhanddeep Solar',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}
