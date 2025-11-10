import 'package:aaila/config/firebase_config.dart';
import 'package:aaila/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/services/notification_service.dart';

void main() async {
  
  await FirebaseConfig.init();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MaterialApp.router(
        title: 'Simple E-commerce',
        // theme: ThemeData(primarySwatch: Colors.teal, fontFamily: 'Roboto'),
        theme: ThemeData.light().copyWith(
          scaffoldBackgroundColor: Color(0xFFF1F3F7),
        ),
        darkTheme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: Color(0xFF121212),
        ),
        themeMode: ThemeMode.system,

        routerConfig: router,
      ),
    );
  }
}
