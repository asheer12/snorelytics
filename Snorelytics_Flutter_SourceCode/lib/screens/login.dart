import 'package:carousel_indicator/carousel_indicator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:snorelytics/colors.dart';
import 'package:snorelytics/screens/Bottom_Nav_Bar/bottom_navigation_bar.dart';
import 'package:snorelytics/screens/home_screen.dart';
import 'package:snorelytics/screens/signup.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final email_controller = TextEditingController();
  final password_controller = TextEditingController();
  bool _passwordvisible = false;
  String error = "";
  bool google_sign_in = false;
  bool sign_in = false;

  Future<User?> loginusingemailpassword({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    FirebaseAuth auth = FirebaseAuth.instance;
    User? user;
    try {
      UserCredential userCredential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      user = userCredential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        setState(() {
          error = "No user found for that email.";
        });
        print('No user found for that email.');
      } else if (e.code == 'wrong-password') {
        setState(() {
          error = "Wrong password provided.";
        });
        print('Wrong password provided.');
      }
    } catch (e) {
      print("Separate : $e");
    }
    return user;
  }

  Future<UserCredential> signInWithGoogle() async {
    // Trigger the authentication flow
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

    // Obtain the auth details from the request
    final GoogleSignInAuthentication? googleAuth =
        await googleUser?.authentication;

    // Create a new credential
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth?.accessToken,
      idToken: googleAuth?.idToken,
    );

    // Once signed in, return the UserCredential
    return await FirebaseAuth.instance.signInWithCredential(credential);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Container(
          height: 100.h,
          width: 100.w,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Top Section with Gradient and Rounded Bottom
                Stack(
                  children: [
                    ClipPath(
                      clipper: CustomCurveClipper(),
                      child: Container(
                        height: 220,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFF2E4ED8),
                              Color(0xFF4361EE),
                              Color(0xFF6F86F5),
                              Color(0xFFA5B4FC),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 40,
                      left: 15,
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    Positioned(
                      top: 100,
                      left: 0,
                      right: 0,
                      child: Column(
                        children: [
                          Text(
                            "Login",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            "Please login to continue",
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 25),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Container(
                        width: 85.w,
                        height: 100,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Text(
                              "Email Address",
                              style: GoogleFonts.lato(
                                fontSize: 16,
                                color: AppColors.button,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextFormField(
                              controller: email_controller,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your email';
                                }
                              },
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Color(0xfff5f3f4),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide(
                                    color: Color(0xffe9ecef),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide(
                                    color: Color(0xffe9ecef),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide(
                                    color: Color(0xffe9ecef),
                                  ),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide(
                                    color: Color(0xffe9ecef),
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide(
                                    color: Color(0xffe9ecef),
                                  ),
                                ),
                                hintText: 'Enter Email Address',
                                hintStyle: GoogleFonts.poppins(fontSize: 13),
                              ),
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 85.w,
                        height: 100,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Text(
                              "Password",
                              style: GoogleFonts.lato(
                                fontSize: 16,
                                color: AppColors.button,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextFormField(
                              controller: password_controller,
                              validator: (value) {
                                if ((value.toString()).length <= 8 &&
                                    value != null &&
                                    value.isNotEmpty) {
                                  return 'Enter password more then 8 characters';
                                } else if (value == null || value.isEmpty) {
                                  return 'Enter your password';
                                } else
                                  return null;
                              },
                              obscureText: !_passwordvisible,
                              decoration: InputDecoration(
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _passwordvisible
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: Colors.black,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _passwordvisible = !_passwordvisible;
                                    });
                                  },
                                ),
                                filled: true,
                                fillColor: Color(0xfff5f3f4),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide(
                                    color: Color(0xffe9ecef),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide(
                                    color: Color(0xffe9ecef),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide(
                                    color: Color(0xffe9ecef),
                                  ),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide(
                                    color: Color(0xffe9ecef),
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide(
                                    color: Color(0xffe9ecef),
                                  ),
                                ),
                                hintText: 'Enter Password',
                                hintStyle: GoogleFonts.poppins(fontSize: 13),
                              ),
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: EdgeInsets.only(left: 150),
                  child: TextButton(
                    onPressed: () {
                      //  Navigator.push(context, MaterialPageRoute(builder: (context)=>Forget_password()));
                    },
                    child: Text(
                      "Forget Password?",
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                Container(
                  height: 40,
                  width: 277,
                  decoration: BoxDecoration(
                    color: AppColors.button,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: ElevatedButton(
                    onPressed: () async {
                      setState(() {
                        sign_in = true;
                      });
                      if (_formKey.currentState!.validate()) {
                        User? user = await loginusingemailpassword(
                          email: email_controller.text,
                          password: password_controller.text,
                          context: context,
                        );
                        if (user != null) {
                          if (user.emailVerified) {
                            Fluttertoast.showToast(
                              msg: 'Successfully logged in',
                              backgroundColor: AppColors.button,
                              textColor: Colors.white,
                            );
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(user.uid)
                                .update({'active': true, 'online': true});
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BottomNavbar(),
                              ),
                            );
                          } else {
                            Fluttertoast.showToast(
                              msg: 'Your Email is not Verified',
                              backgroundColor: AppColors.primary,
                              textColor: Colors.white,
                            );
                          }
                        } else {
                          Fluttertoast.showToast(
                            msg: '$error',
                            backgroundColor: AppColors.primary,
                            textColor: Colors.white,
                          );
                        }
                      }
                      setState(() {
                        sign_in = false;
                      });
                    },
                    child: Row(
                      children: [
                        Spacer(),
                        Text(
                          "Login",
                          style: GoogleFonts.lato(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Spacer(),
                      ],
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      surfaceTintColor: Colors.transparent,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Spacer(),
                    Text(
                      "Dont have an account yet?",
                      style: GoogleFonts.lato(
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Signup()),
                        );
                      },
                      child: Text(
                        "Sign Up",
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.button,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Spacer(),
                  ],
                ),
                SizedBox(height: 20),
                Padding(padding: EdgeInsets.only(left: 0), child: Text("OR")),
                SizedBox(height: 20),

                Container(
                  height: 50,
                  width: 280,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xffe5e5e5),
                        blurRadius: 7,
                        spreadRadius: 7,
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () async {
                      setState(() {
                        google_sign_in = true;
                      });
                      UserCredential userCredential = await signInWithGoogle();
                      if (userCredential.user != null) {
                        if (userCredential.additionalUserInfo!.isNewUser) {
                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(userCredential.user!.uid)
                              .set({
                                'email': userCredential.user!.email,
                                'name': userCredential.user!.displayName,
                                'phone#': '',
                                'active': true,
                                'alert': true,
                                'online': true,
                                'verification': false,
                                'profile-photo-url': '',
                                'uid': userCredential.user!.uid,
                                'created-at': DateTime.now(),
                              });
                          setState(() {
                            google_sign_in = false;
                          });
                        } else {
                          Fluttertoast.showToast(
                            msg: 'Successfully logged in',
                            backgroundColor: AppColors.button,
                            textColor: Colors.white,
                          );

                          setState(() {
                            google_sign_in = false;
                          });

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BottomNavbar(),
                            ),
                          );
                        }
                      } else {
                        setState(() {
                          google_sign_in = false;
                        });
                      }
                    },
                    child: google_sign_in
                        ? CircularProgressIndicator()
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Image(
                                image: AssetImage('images/google.png'),
                                height: 30,
                                width: 30,
                              ),
                              Text(
                                "Sign in with google",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      surfaceTintColor: Colors.transparent,
                      //make color or elevated button transparent
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ✅ Custom Clipper for Curved Top Section
class CustomCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 50); // Start from bottom left
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 50,
      size.width,
      size.height - 50,
    );
    path.lineTo(size.width, 0); // Top-right corner
    path.close(); // Complete the path
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
