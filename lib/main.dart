import 'package:flutter/material.dart';
import 'screens/menuPrincipalScreen.dart';

void main() {
  runApp(NotaXpress());
}

class NotaXpress extends StatelessWidget {
  const NotaXpress({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NotaXpress',
      theme: _buildAppTheme(),
      debugShowCheckedModeBanner: false,
      home: MenuPrincipalScreen(),
    );
  }

  ThemeData _buildAppTheme() {
    return ThemeData.dark().copyWith(
        // Colores principales
        primaryColor: Color(0xFF7E57C2),
        scaffoldBackgroundColor: Color(0xFF121212),
        colorScheme: ColorScheme.dark().copyWith(
          surface: Color(0xFF1E1E1E),
        ),
      
      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Color(0xFFE0E0E0),
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(
          color: Color(0xFF26C6DA),
        ),
      ),

      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Color(0xFF7E57C2),
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // Text Theme
      textTheme: TextTheme(
        titleLarge: TextStyle(
          color: Color(0xFFE0E0E0),
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: Color(0xFFE0E0E0),
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: Color(0xFF9E9E9E),
          fontSize: 14,
        ),
        bodySmall: TextStyle(
          color: Color(0xFF26C6DA),
          fontSize: 12,
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFF2D2D2D),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFF7E57C2)),
        ),
        hintStyle: TextStyle(
          color: Color(0xFF9E9E9E),
        ),
        labelStyle: TextStyle(
          color: Color(0xFFE0E0E0),
        ),
      ),

      // Icon Theme
      iconTheme: IconThemeData(
        color: Color(0xFF26C6DA),
      ),

      // Divider Theme
      dividerTheme: DividerThemeData(
        color: Color(0xFF2D2D2D),
        thickness: 1,
        space: 1,
      ),

      // List Tile Theme
      listTileTheme: ListTileThemeData(
        tileColor: Color(0xFF1E1E1E),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}