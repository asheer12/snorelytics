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

import 'login.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final _formKey = GlobalKey<FormState>();
  final email_controller = TextEditingController();
  final password_controller = TextEditingController();
  final name_controller = TextEditingController();
  final number_controller = TextEditingController();

  bool _passwordvisible = false;

  String error = "";

  bool sign_up = false;

  Future<User?> registerUsingEmailPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    FirebaseAuth auth = FirebaseAuth.instance;
    User? user;
    try {
      UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      user = userCredential.user;
      await user!.updateDisplayName(name);
      await user.reload();
      user = auth.currentUser;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        setState(() {
          error = 'The password provided is too weak.';
        });
        print('The password provided is too weak.');
      } else if (e.code == 'email-already-in-use') {
        setState(() {
          error = 'The account already exists for that email.';
        });
        print('The account already exists for that email.');
      }
    } catch (e) {
      print(e);
    }
    return user;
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
                        height: 200,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.primary, AppColors.button],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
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
                            "SignUp",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            "Register Your Account Here",
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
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
                      Container(
                        width: 85.w,
                        height: 100,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Text(
                              "Name",
                              style: GoogleFonts.lato(
                                fontSize: 16,
                                color: AppColors.button,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextFormField(
                              controller: name_controller,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your name';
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

                                hintText: 'Enter Name',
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
                              "Phone #",
                              style: GoogleFonts.lato(
                                fontSize: 16,
                                color: AppColors.button,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextFormField(
                              controller: number_controller,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Enter Your Phone #';
                                } else
                                  return null;
                              },
                              obscureText: !_passwordvisible,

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

                                hintText: 'Enter Phone#',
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
                SizedBox(height: 30),
                Container(
                  height: 40,
                  width: 277,
                  decoration: BoxDecoration(
                    color: AppColors.button,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        setState(() {
                          sign_up = true;
                        });

                        User? user = await registerUsingEmailPassword(
                          name: name_controller.text,
                          email: email_controller.text,
                          password: password_controller.text,
                        );
                        if (user != null) {
                          setState(() {
                            sign_up = false;
                          });

                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(user.uid)
                              .set({
                                'email': user.email,
                                'password': password_controller.text,
                                'name': user.displayName,
                                'phone#': number_controller.text,
                                'active': false,
                                'alert': true,
                                'online': true,
                                'verification': false,
                                'profile-photo-url': '',

                                'uid': user.uid,
                                'created-at': DateTime.now(),
                              });

                          Fluttertoast.showToast(
                            msg:
                                'Resistration Successful\nCheck your email inbox or Spam Folder',
                            backgroundColor: AppColors.primary,
                            textColor: Colors.white,
                          );
                          await user.sendEmailVerification();
                        } else {
                          setState(() {
                            sign_up = false;
                          });
                          Fluttertoast.showToast(
                            msg: 'Something went wrong\n$error',
                            backgroundColor: AppColors.primary,
                            textColor: Colors.white,
                          );
                        }
                      }
                    },

                    child: Row(
                      children: [
                        Spacer(),
                        Text(
                          "Sign up",
                          style: GoogleFonts.montserrat(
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
