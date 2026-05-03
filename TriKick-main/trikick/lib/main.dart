import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hexcolor/hexcolor.dart';
import 'screens/leagues_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: AuthCheck(),
    );
  }
}

class AuthCheck extends StatelessWidget {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _auth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(),
          );
        } else if (snapshot.hasData) {
          return LeaguesScreen();
        } else {
          return LoginOrRegisterScreen();
        }
      },
    );
  }
}

class LoginOrRegisterScreen extends StatefulWidget {
  final Color themeColor;
  final String currentLanguage;

  LoginOrRegisterScreen({
    this.themeColor = const Color(0xFF000000),
    this.currentLanguage = 'en',
  });

  @override
  _LoginOrRegisterScreenState createState() => _LoginOrRegisterScreenState();
}

class _LoginOrRegisterScreenState extends State<LoginOrRegisterScreen> {
  bool showLogin = true;
  Color themeColor = const Color(0xFF000000);
  late String currentLanguage;

  final Map<String, Map<String, String>> translations = {
    'en': {
      'welcome': 'Welcome',
      'login': 'Login',
      'register': 'Register',
      'email': 'Email',
      'password': 'Password',
      'confirm_password': 'Confirm Password',
      'already_have_account': 'Already have an account? Login here',
      'no_account': 'Don\'t have an account? Register here',
    },
    'tr': {
      'welcome': 'Hoş Geldiniz',
      'login': 'Giriş Yap',
      'register': 'Kayıt Ol',
      'email': 'E-posta',
      'password': 'Şifre',
      'confirm_password': 'Şifreyi Onayla',
      'already_have_account': 'Zaten bir hesabınız var mı? Buradan giriş yapın',
      'no_account': 'Hesabınız yok mu? Buradan kayıt olun',
    },
    'az': {
      'welcome': 'Xoş Gəldiniz',
      'login': 'Daxil Ol',
      'register': 'Qeydiyyatdan Keç',
      'email': 'E-poçt',
      'password': 'Şifrə',
      'confirm_password': 'Şifrəni Təsdiqləyin',
      'already_have_account': 'Artıq bir hesabınız var? Buradan daxil olun',
      'no_account': 'Hesabınız yoxdur? Buradan qeydiyyatdan keçin',
    },
  };

  @override
  void initState() {
    super.initState();
    currentLanguage = widget.currentLanguage;
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final savedColor = prefs.getString('theme_color');
    final savedLanguage = prefs.getString('selected_language');

    setState(() {
      if (savedColor != null) {
        themeColor = HexColor(savedColor);
      }
      if (savedLanguage != null) {
        currentLanguage = savedLanguage;
      }
    });
  }

  String t(String key) {
    return translations[currentLanguage]?[key] ?? key;
  }

  void toggleScreens() {
    setState(() {
      showLogin = !showLogin;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: themeColor,
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 50.0),
            child: Text(
              "TriKick",
              style: TextStyle(
                fontSize: 60,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: showLogin
                ? LoginScreen(
              toggleScreens: toggleScreens,
              themeColor: themeColor,
              t: t,
            )
                : RegisterScreen(
              toggleScreens: toggleScreens,
              themeColor: themeColor,
              t: t,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: Image.asset(
                'lib/assets/logo.png',
                height: 120,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class LoginScreen extends StatelessWidget {
  final Function toggleScreens;
  final Color themeColor;
  final String Function(String) t;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  LoginScreen({
    required this.toggleScreens,
    required this.themeColor,
    required this.t,
  });

  void loginUser(BuildContext context) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(
            e.toString(),
            style: TextStyle(color: Colors.black),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextField(
            controller: emailController,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: t('email'),
              labelStyle: TextStyle(color: Colors.white70),
              filled: true,
              fillColor: Color(0xFF2c3a47),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: 20),
          TextField(
            controller: passwordController,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: t('password'),
              labelStyle: TextStyle(color: Colors.white70),
              filled: true,
              fillColor: Color(0xFF2c3a47),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            obscureText: true,
          ),
          SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => loginUser(context),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                t('login'),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          TextButton(
            onPressed: () => toggleScreens(),
            child: Text(
              t('no_account'),
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}

class RegisterScreen extends StatelessWidget {
  final Function toggleScreens;
  final Color themeColor;
  final String Function(String) t;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  RegisterScreen({
    required this.toggleScreens,
    required this.themeColor,
    required this.t,
  });

  void registerUser(BuildContext context) async {
    if (passwordController.text.trim() != confirmPasswordController.text.trim()) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(t('confirm_password')),
        ),
      );
      return;
    }

    try {
      await _auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );


      toggleScreens();
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(
            e.toString(),
            style: TextStyle(color: Colors.black),
          ),
        ),
      );
    }
  }



  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextField(
            controller: emailController,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: t('email'),
              labelStyle: TextStyle(color: Colors.white70),
              filled: true,
              fillColor: Color(0xFF2c3a47),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: 20),
          TextField(
            controller: passwordController,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: t('password'),
              labelStyle: TextStyle(color: Colors.white70),
              filled: true,
              fillColor: Color(0xFF2c3a47),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            obscureText: true,
          ),
          SizedBox(height: 20),
          TextField(
            controller: confirmPasswordController,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: t('confirm_password'),
              labelStyle: TextStyle(color: Colors.white70),
              filled: true,
              fillColor: Color(0xFF2c3a47),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            obscureText: true,
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => registerUser(context),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              t('register'),
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: () => toggleScreens(),
            child: Text(
              t('already_have_account'),
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}
