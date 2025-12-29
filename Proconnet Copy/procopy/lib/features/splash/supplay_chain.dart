import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:procopy/features/agency%20dashboard/(a)homepage.dart';
import 'package:procopy/features/customer%20dashboard/home_page_cust.dart';
import 'package:procopy/features/retailer%20dashboard/retailer_homepage.dart';
import 'package:procopy/features/transport%20dashboard/home_tran_page.dart';
import 'package:procopy/features/wholesaler%20dashboard/wholeSalerSignUp.dart';
import 'package:procopy/features/wholesaler%20dashboard/wholesaler_homepage.dart';
import 'package:procopy/signups/AgencySignUp.dart';
import 'package:procopy/signups/CompanySignUp.dart';
import 'package:procopy/signups/CustomerSignUp.dart';
import 'package:procopy/signups/RetailerSignUp.dart';
import 'package:procopy/signups/SalesmanSignUp.dart';
import 'package:procopy/view/customer_home_page.dart';
import 'package:procopy/view/wholesalerhomepage_view.dart';
import '../company dashboard/c_dashboard_screen.dart';
import 'salesman dashboard/dashboard_screen.dart';

class ProLoginPage extends StatefulWidget {
  ProLoginPage({super.key});

  @override
  ProLoginPageState createState() => ProLoginPageState();
}

class ProLoginPageState extends State<ProLoginPage>
    with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool rememberMe = true;
  bool agreeTerms = false;
  String selectedRole = 'Company';
  String? subRole;
  String? username;
  bool _obscurePassword = true;

  late AnimationController _animationController;
  late AnimationController _logoController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _logoPulse;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_animationController);

    _logoPulse = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _logoController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _firebaseAuth.signInWithCredential(credential);
    } catch (e) {
      debugPrint("Google Sign-In Error: $e");
      return null;
    }
  }

  Future<void> signOutGoogle() async {
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
  }

  Widget _buildRoleButton(String role, IconData iconData) {
    bool isSelected = selectedRole == role;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedRole = role;
          subRole = null;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          gradient:
              isSelected
                  ? const LinearGradient(
                    colors: [const Color(0xFF00838F), Colors.cyanAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                  : const LinearGradient(colors: [Colors.white, Colors.white]),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isSelected ? Colors.cyan.withOpacity(0.4) : Colors.black12,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              iconData,
              size: 35,
              color: isSelected ? Colors.white : const Color(0xFF00838F),
            ),
            const SizedBox(height: 8),
            Text(
              role,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF00838F),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubRoleButton(String label) {
    bool isSelected = subRole == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          subRole = label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 120,
        height: 45,
        decoration: BoxDecoration(
          color: isSelected ? Colors.cyan : Colors.white,
          border: Border.all(color: Colors.cyan),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: isSelected ? Colors.cyan.withOpacity(0.3) : Colors.black12,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF00838F),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.cyan),
      hintText: hint,
      filled: true,
      fillColor: Colors.cyan.shade50,
      contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: const Color(0xFF00838F), width: 2),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }

  void _onContinue() async {
    if (!agreeTerms) {
      showSnackBar(
        "You must agree to the Terms & Conditions to continue.",
        isError: true,
      );
      return;
    }

    username = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (username!.isNotEmpty && password.isNotEmpty) {
      try {
        UserCredential userCredential = await _firebaseAuth
            .signInWithEmailAndPassword(email: username!, password: password);

        log(username!);
        log(userCredential.user!.uid);
        showSnackBar("Welcome ${userCredential.user!.email}", isSuccess: true);

        switch (selectedRole) {
          case 'Company':
            if (subRole == 'Company') {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => CompanyDashboardScreen(
                        username: '',
                        onDarkModeChanged: (bool value) {},
                      ),
                ),
              );
            } else if (subRole == 'Salesman') {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => DashboardScreen(username: '', role: ''),
                ),
              );
            }
            break;
          case 'Agency':
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => Homepage(username: '', email: ''),
              ),
            );
            break;
          case 'Transport':
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => TransporterHomePage(), // Your Transport Page
              ),
            );
            break;
          case 'ShopKeeper':
            if (subRole == 'Wholesaler') {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => WholesalerWHomePage()),
              );
            } else if (subRole == 'Retailer') {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => RetailerHomePage()),
              );
            }
            break;
          case 'Customer':
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => HomePage1()),
            );
            break;
        }
      } on FirebaseAuthException catch (e) {
        showSnackBar("Login failed: ${e.message}", isError: true);
      }
    } else {
      showSnackBar("Please enter Username and Password", isError: true);
    }

    if ((selectedRole == "ShopKeeper" || selectedRole == "Company") &&
        subRole == null) {
      showSnackBar("Please select a subrole", isError: true);
      return;
    }
  }

  Future<UserCredential?> signInWithGoogles() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      log("Google Sign-In error: $e");
      return null;
    }
  }

  void _onSignUp() {
    Widget targetPage;
    switch (selectedRole) {
      case 'Company':
        if (subRole == 'Salesman') {
          targetPage = const SalesmanSignUpPage();
        } else {
          targetPage = const CompanySignUpPage();
        }
        break;
      case 'Agency':
        targetPage = const AgencySignUpPage();
        break;
      // case 'Transport':
      //   targetPage = const TransportSignUpPage(); // Your Transport SignUp Page
      // break;
      case 'ShopKeeper':
        if (subRole == 'Wholesaler') {
          targetPage = const WholeSalerSignUpPage();
        } else {
          targetPage = const RetailerSignUpPage();
        }
        break;
      case 'Customer':
        targetPage = const CustomerSignupPage();
        break;
      default:
        targetPage = ProLoginPage();
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => targetPage));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
            child: SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  width: 360,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyan.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      ScaleTransition(
                        scale: _logoPulse,
                        child: Image.asset(
                          'assets/logo.png',
                          height: 150,
                          width: 150,
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Welcome!',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF00838F),
                        ),
                      ),
                      const SizedBox(height: 20),

                      Wrap(
                        spacing: 20,
                        runSpacing: 15,
                        children: [
                          _buildRoleButton('Company', Icons.business_rounded),
                          _buildRoleButton('Agency', Icons.assignment_outlined),
                          _buildRoleButton(
                            'Transport',
                            Icons.local_shipping_rounded,
                          ), // New Transport role
                          _buildRoleButton('ShopKeeper', Icons.store_rounded),
                          _buildRoleButton('Customer', Icons.person_outline),
                        ],
                      ),

                      if (selectedRole == 'Company') ...[
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildSubRoleButton('Company'),
                            const SizedBox(width: 20),
                            _buildSubRoleButton('Salesman'),
                          ],
                        ),
                      ],
                      if (selectedRole == 'ShopKeeper') ...[
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildSubRoleButton('Retailer'),
                            const SizedBox(width: 20),
                            _buildSubRoleButton('Wholesaler'),
                          ],
                        ),
                      ],

                      const SizedBox(height: 25),

                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: _buildInputDecoration(
                          'Email',
                          Icons.email_outlined,
                        ),
                      ),
                      const SizedBox(height: 12),

                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: const Color(0xFF00838F),
                          ),
                          hintText: 'Password',
                          filled: true,
                          fillColor: Colors.cyan.shade50,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 15,
                            horizontal: 20,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: const Color(0xFF00838F),
                              width: 2,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: const Color(0xFF00838F),
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Checkbox(
                            activeColor: const Color(0xFF00838F),
                            value: agreeTerms,
                            onChanged:
                                (val) =>
                                    setState(() => agreeTerms = val ?? false),
                          ),
                          const Expanded(
                            child: Text(
                              'I agree to the Terms & Conditions',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),

                      ElevatedButton(
                        onPressed: _onContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00838F),
                          padding: const EdgeInsets.symmetric(
                            vertical: 15,
                            horizontal: 90,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text(
                          'Continue',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Or connect with ',
                            style: TextStyle(fontSize: 12),
                          ),
                          IconButton(
                            onPressed: () async {
                              await signInWithGoogles();
                            },
                            icon: const FaIcon(
                              FontAwesomeIcons.google,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),

                      TextButton(
                        onPressed: _onSignUp,
                        child: const Text.rich(
                          TextSpan(
                            text: "Don't have an account?  ",
                            style: TextStyle(
                              color: const Color(0xFF00838F),
                              fontSize: 16,
                            ),
                            children: [
                              TextSpan(
                                text: "Sign Up",
                                style: TextStyle(
                                  color: Colors.cyanAccent,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// ✅ Colored SnackBar helper
  void showSnackBar(
    String message, {
    bool isError = false,
    bool isSuccess = false,
  }) {
    final color =
        isSuccess ? Colors.green : (isError ? Colors.redAccent : Colors.cyan);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
