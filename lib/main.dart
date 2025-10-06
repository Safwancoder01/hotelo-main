import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'registration_screen.dart';
import 'welcome_screen.dart';
import 'splash_screen.dart'; // Ensure this import exists <button class="citation-flag" data-index="5"><button class="citation-flag" data-index="9">

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotelo App',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Color(0xFF8B00FF), // Vivid purple
        colorScheme: ColorScheme.dark(
          primary: Color(0xFF8B00FF), // Vivid purple
          secondary: Color(0xFFAA00FF), // Electric purple
          surface: Colors.black,
          background: Colors.black,
          error: Color(0xFFFF00FF), // Magenta
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Color(0xFFE2E8F0),
          onBackground: Color(0xFFE2E8F0),
        ),
        cardColor: Color(0xFF1A0033), // Deep purple-black
        dialogBackgroundColor: Color(0xFF1A0033),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.black,
          selectedItemColor: Color(0xFFAA00FF),
          unselectedItemColor: Color(0xFF4A0080),
          elevation: 8,
          type: BottomNavigationBarType.fixed,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.black,
          elevation: 0,
          iconTheme: IconThemeData(
            color: Color(0xFFAA00FF),
            size: 28,
          ),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.black,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Color(0xFF8B00FF), width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: Color(0xFF8B00FF).withOpacity(0.5),
              width: 2,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: Color(0xFFAA00FF),
              width: 3,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Color(0xFFFF00FF), width: 2),
          ),
          labelStyle: TextStyle(
            color: Color(0xFFAA00FF),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          hintStyle: TextStyle(
            color: Color(0xFF4A0080),
            fontSize: 14,
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF8B00FF),
            foregroundColor: Colors.white,
            elevation: 8,
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            shadowColor: Color(0xFFAA00FF),
            textStyle: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Color(0xFFAA00FF),
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            textStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF8B00FF),
          foregroundColor: Colors.white,
          elevation: 8,
          splashColor: Color(0xFFAA00FF),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return Color(0xFFAA00FF);
            }
            return Color(0xFF4A0080);
          }),
          trackColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return Color(0xFF8B00FF);
            }
            return Color(0xFF1A0033);
          }),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return Color(0xFFAA00FF);
            }
            return Color(0xFF4A0080);
          }),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        radioTheme: RadioThemeData(
          fillColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return Color(0xFFAA00FF);
            }
            return Color(0xFF4A0080);
          }),
        ),
        textTheme: TextTheme(
          titleLarge: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
          titleMedium: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
          bodyLarge: TextStyle(
            color: Color(0xFFE2E8F0),
            fontSize: 16,
            letterSpacing: 0.5,
          ),
          bodyMedium: TextStyle(
            color: Color(0xFFBB86FC),
            fontSize: 14,
            letterSpacing: 0.3,
          ),
        ),
        dividerColor: Color(0xFF4A0080),
        progressIndicatorTheme: ProgressIndicatorThemeData(
          color: Color(0xFFAA00FF),
          linearTrackColor: Color(0xFF1A0033),
          circularTrackColor: Color(0xFF1A0033),
        ),
        sliderTheme: SliderThemeData(
          activeTrackColor: Color(0xFFAA00FF),
          inactiveTrackColor: Color(0xFF1A0033),
          thumbColor: Color(0xFFAA00FF),
          overlayColor: Color(0xFFAA00FF).withOpacity(0.2),
        ),
      ),
      debugShowCheckedModeBanner: false,
      // Start with SplashScreen instead of LoginPage <button class="citation-flag" data-index="5"><button class="citation-flag" data-index="9">
      home: SplashScreen(),
      routes: {
        '/login': (context) => LoginScreen(),
        '/register': (context) => RegisterPage(),
        '/welcome': (context) => WelcomeScreen(),
      },
      onGenerateRoute: (settings) {
        // Fallback to login for unknown routes
        return MaterialPageRoute(builder: (context) => LoginScreen());
      },
    );
  }
}
