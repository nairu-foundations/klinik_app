import 'package:flutter/material.dart';
import '../service/login_service.dart';
import 'beranda.dart';

class Login extends StatefulWidget {
  const Login({Key? key}) : super(key: key);

  @override
  _LoginState createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffefefe),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isCompact = constraints.maxHeight < 600;

            return SizedBox(
              width: double.infinity,
              height: constraints.maxHeight,
              child: Column(
                children: [
                  // ILUSTRASI KLINIK FULL WIDTH
                  SizedBox(
                    width: double.infinity,
                    height: isCompact
                        ? constraints.maxHeight * 0.30
                        : constraints.maxHeight * 0.38,
                    child: Image.asset(
                      'assets/images/image_2026-11-26_134617410.png',
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),

                  // CARD LOGIN
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(
                            maxWidth: 440,
                          ),
                          margin: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 10,
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 25,
                            vertical: isCompact ? 14 : 25,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    const Color(0xFF238B83).withOpacity(0.10),
                                blurRadius: 25,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // JUDUL
                                Text(
                                  "Login Admin",
                                  style: TextStyle(
                                    fontSize: isCompact ? 25 : 28,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF176B68),
                                  ),
                                ),

                                const SizedBox(height: 6),

                                const Text(
                                  "Selamat datang kembali Admin!\nSilakan masuk untuk mengelola data dan informasi klinik",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF78909C),
                                    height: 1.5,
                                  ),
                                ),

                                SizedBox(height: isCompact ? 14 : 25),

                                // USERNAME
                                _usernameTextField(),

                                const SizedBox(height: 12),

                                // PASSWORD
                                _passwordTextField(),

                                SizedBox(height: isCompact ? 15 : 25),

                                // TOMBOL LOGIN
                                _tombolLogin(isCompact),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // TEXT FIELD USERNAME
  Widget _usernameTextField() {
    return TextFormField(
      controller: _usernameCtrl,
      decoration: InputDecoration(
        hintText: "Username",
        prefixIcon: const Icon(
          Icons.person_outline_rounded,
          color: Color(0xFF238B83),
        ),
        filled: true,
        fillColor: const Color(0xFFF5FAFA),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Color(0xFFDCEBEC),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Color(0xFFDCEBEC),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Color(0xFF238B83),
            width: 1.5,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Username tidak boleh kosong";
        }
        return null;
      },
    );
  }

  // TEXT FIELD PASSWORD
  Widget _passwordTextField() {
    return TextFormField(
      controller: _passwordCtrl,
      obscureText: !_isPasswordVisible,
      decoration: InputDecoration(
        hintText: "Password",
        prefixIcon: const Icon(
          Icons.lock_outline_rounded,
          color: Color(0xFF238B83),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            _isPasswordVisible
                ? Icons.visibility_rounded
                : Icons.visibility_off_rounded,
            color: const Color(0xFF78909C),
          ),
          onPressed: () {
            setState(() {
              _isPasswordVisible = !_isPasswordVisible;
            });
          },
        ),
        filled: true,
        fillColor: const Color(0xFFF5FAFA),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Color(0xFFDCEBEC),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Color(0xFFDCEBEC),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Color(0xFF238B83),
            width: 1.5,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Password tidak boleh kosong";
        }
        return null;
      },
    );
  }

  // TOMBOL LOGIN
  Widget _tombolLogin(bool isCompact) {
    return SizedBox(
      width: double.infinity,
      height: isCompact ? 48 : 55,
      child: ElevatedButton(
        onPressed: () async {
          if (_formKey.currentState!.validate()) {
            String username = _usernameCtrl.text;
            String password = _passwordCtrl.text;

            await LoginService().login(username, password).then((value) {
              if (value == true) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Beranda(),
                  ),
                );
              } else {
                AlertDialog alertDialog = AlertDialog(
                  content: const Text(
                    "Username atau Password Tidak Valid",
                  ),
                  actions: [
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      child: const Text("OK"),
                    ),
                  ],
                );

                showDialog(
                  context: context,
                  builder: (context) => alertDialog,
                );
              }
            });
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF238B83),
          foregroundColor: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Login",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 10),
            Icon(Icons.login_rounded),
          ],
        ),
      ),
    );
  }
}
