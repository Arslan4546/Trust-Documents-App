import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trust_documents/bindings.dart';
import 'package:trust_documents/firebase_options.dart';
import 'package:trust_documents/parent_widget.dart';
import 'package:trust_documents/splash/splash_screen.dart';
import 'package:trust_documents/utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialBinding: InitialBinding(),
      title: 'Trust Documents',
      theme: buildTheme(),
      home: CustomParentWidget(child: SplashScreen()),
    );
  }
}
