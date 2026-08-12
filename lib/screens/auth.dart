import 'package:chat_app/screens/chat.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

final _firebase = FirebaseAuth.instance;

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();

  String _enteredUsername = '';
  String _enteredEmail = '';
  String _enteredPassword = '';

  bool _isLogin = true;
  bool isAuthenticating = false;
  

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) {
      ScaffoldMessenger.of(context).clearSnackBars();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter all required information.',
          ),
        ),
      );

      return;
    }

    _formKey.currentState!.save();

    FocusScope.of(context).unfocus();

    setState(() {
      isAuthenticating = true;
    });

    try {
      if (_isLogin) {
        // =========================
        // LOGIN
        // =========================

        final userCredential =
            await _firebase.signInWithEmailAndPassword(
          email: _enteredEmail.trim(),
          password: _enteredPassword.trim(),
        );

        if (userCredential.user != null) {
          if (!mounted) return;

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => const ChatScreen(),
            ),
            (route) => false,
          );
        }
      } else {
        // =========================
        // SIGN UP
        // =========================

        final userCredential =
            await _firebase.createUserWithEmailAndPassword(
          email: _enteredEmail.trim(),
          password: _enteredPassword.trim(),
        );

        final user = userCredential.user;

        if (user == null) {
          throw Exception(
            'Unable to create user account.',
          );
        }

        // Create user document BEFORE opening ChatScreen.
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'username': _enteredUsername.trim(),
          'email': _enteredEmail.trim(),
          'ImageURL': '',
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => const ChatScreen(),
          ),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (error) {
      String message;

      switch (error.code) {
        case 'email-already-in-use':
          message = 'This email is already registered.';
          break;

        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;

        case 'weak-password':
          message = 'Password is too weak.';
          break;

        case 'user-not-found':
          message = 'No account found with this email.';
          break;

        case 'wrong-password':
        case 'invalid-credential':
          message = 'Incorrect email or password.';
          break;

        case 'network-request-failed':
          message = 'Please check your internet connection.';
          break;

        default:
          message = error.message ??
              'Something went wrong with authentication.';
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).clearSnackBars();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );

      setState(() {
        isAuthenticating = false;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).clearSnackBars();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Something went wrong: $error',
          ),
        ),
      );

      setState(() {
        isAuthenticating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Theme.of(context).colorScheme.primary,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(
                  top: 60,
                  bottom: 40,
                  left: 50,
                  right: 50,
                ),
                width: 150,
                child: Image.asset(
                  'lib/assets/l0g0.png',
                  height: 100,
                  width: 100,
                ),
              ),

              Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 30,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // =========================
                        // USERNAME
                        // =========================

                        if (!_isLogin)
                          TextFormField(
                            decoration:
                                const InputDecoration(
                              labelText: 'Username',
                              prefixIcon:
                                  Icon(Icons.person),
                            ),
                            autocorrect: false,
                            textCapitalization:
                                TextCapitalization.words,
                            validator: (value) {
                              if (value == null ||
                                  value.trim().length < 5) {
                                return 'Username must be at least 5 characters.';
                              }

                              return null;
                            },
                            onSaved: (value) {
                              _enteredUsername =
                                  value!.trim();
                            },
                          ),

                        if (!_isLogin)
                          const SizedBox(height: 20),

                        // =========================
                        // EMAIL
                        // =========================

                        TextFormField(
                          decoration:
                              const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon:
                                Icon(Icons.email),
                          ),
                          autocorrect: false,
                          textCapitalization:
                              TextCapitalization.none,
                          keyboardType:
                              TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty ||
                                !value.contains('@')) {
                              return 'Please enter a valid email.';
                            }

                            return null;
                          },
                          onSaved: (value) {
                            _enteredEmail =
                                value!.trim();
                          },
                        ),

                        const SizedBox(height: 20),

                        // =========================
                        // PASSWORD
                        // =========================

                        TextFormField(
                          decoration:
                              const InputDecoration(
                            labelText: 'Password',
                            prefixIcon:
                                Icon(Icons.lock),
                          ),
                          autocorrect: false,
                          textCapitalization:
                              TextCapitalization.none,
                          obscureText: true,
                          validator: (value) {
                            if (value == null ||
                                value.trim().length < 6) {
                              return 'Password must be at least 6 characters.';
                            }

                            return null;
                          },
                          onSaved: (value) {
                            _enteredPassword =
                                value!.trim();
                          },
                        ),

                        const SizedBox(height: 25),

                        // =========================
                        // LOGIN / SIGNUP BUTTON
                        // =========================

                        if (isAuthenticating)
                          const CircularProgressIndicator(),

                        if (!isAuthenticating)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _submit,
                              child: Text(
                                _isLogin
                                    ? 'Login'
                                    : 'Sign Up',
                              ),
                            ),
                          ),

                        const SizedBox(height: 15),

                        // =========================
                        // SWITCH LOGIN / SIGNUP
                        // =========================

                        TextButton(
                          onPressed: isAuthenticating
                              ? null
                              : () {
                                  setState(() {
                                    _isLogin =
                                        !_isLogin;
                                  });
                                },
                          child: Text(
                            _isLogin
                                ? "Don't have an account? Sign Up"
                                : 'Already have an account? Login',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}