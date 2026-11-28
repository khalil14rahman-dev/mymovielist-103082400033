// Entry point aplikasi MyMovieList dengan konfigurasi GetMaterialApp dan registrasi FilmController.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';
import 'package:mymovielist_103082400033/pages/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(FilmController());
  runApp(const MyMovieListApp());
}

class MyMovieListApp extends StatelessWidget {
  const MyMovieListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'MyMovieList',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
