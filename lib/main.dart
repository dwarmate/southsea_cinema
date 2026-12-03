import 'package:flutter/material.dart';
import 'package:southsea_cinema/screens/menu_screen.dart';
import 'package:southsea_cinema/constants.dart';

void main() {
  runApp(const SouthseaCinemaApp());
}

class SouthseaCinemaApp extends StatelessWidget {
  const SouthseaCinemaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Southsea Cinema',
      home: MenuScreen(),
      theme: ThemeData(
        appBarTheme: AppBarTheme(
          backgroundColor: cinemaSurface,
          iconTheme: IconThemeData(color: cinemaBrand),
          titleTextStyle: cinemaHeaderStyle,
          elevation: 0,
        ),
      ),
    );
  }
}
