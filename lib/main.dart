import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:untitled1/Homepage/homepage.dart';
import 'package:untitled1/admin/add%20barbers.dart';
import 'package:untitled1/admin/add%20services%20page.dart';

import 'authentication/landing (1).dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gyans Saloon',
      home: LandingPage(),
      // home: Admin(),
      // home: Barbers(),
    );
  }
}


