// 🔥 LOGIN FINAL COMPLETO (DISEÑO B + UserSession + foto)

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/user_session.dart';

const colorPrimario = Color(0xFFF6A23C);
const colorOscuro = Color(0xFF8C6B2F);

class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passController = TextEditingController();

  bool oculto = true;
  bool emailValido = false;
  bool passValida = false;
  bool cargando = false;

  void mostrarSnack(String msg, {bool ok = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontSize: 15)),
        backgroundColor: ok ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/fondo_oficios.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                width: 380,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(color: Colors.white30),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset("assets/images/icon_oficios.png", height: 85),

                    const SizedBox(height: 20),

                    const Text(
                      "Inicia sesión en tu cuenta",
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 30),

                    _inputCampo(
                      label: "Correo electrónico",
                      controller: emailController,
                      icon: Icons.email_outlined,
                      valido: emailValido,
                      onChanged: (v) {
                        setState(() => emailValido = v.contains("@"));
                      },
                    ),

                    const SizedBox(height: 20),

                    _inputPassword(
                      label: "Contraseña",
                      controller: passController,
                      oculto: oculto,
                      icon: Icons.lock_outline,
                      valido: passValida,
                      onChanged: (v) {
                        setState(() => passValida = v.length >= 6);
                      },
                      toggle: () => setState(() => oculto = !oculto),
                    ),

                    const SizedBox(height: 30),

                    cargando
                        ? const CircularProgressIndicator(color: Colors.white)
                        : _botonLogin(context),

                    const SizedBox(height: 15),

                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, "/registro"),
                      child: const Text(
                        "¿No tienes una cuenta? Regístrate",
                        style: TextStyle(
                          color: Colors.white,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🔥 BOTÓN LOGIN
  Widget _botonLogin(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [colorPrimario, colorOscuro],
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () async {
            if (!emailValido || !passValida) {
              mostrarSnack("Completa todos los campos correctamente.");
              return;
            }

            setState(() => cargando = true);

            try {
              final cred =
                  await FirebaseAuth.instance.signInWithEmailAndPassword(
                email: emailController.text.trim(),
                password: passController.text.trim(),
              );

              final user = cred.user!;
              // Sacar datos extra de Firestore
              final snap = await FirebaseFirestore.instance
                  .collection("usuarios")
                  .doc(user.uid)
                  .get();

              String nombre = user.displayName ?? "Usuario";
              String? fotoUrl;

              if (snap.exists) {
                final data = snap.data() as Map<String, dynamic>;
                nombre = (data["nombre"] ?? nombre) as String;
                fotoUrl = data["fotoUrl"] as String?;
              }

              // Guardar en sesión
              UserSession.login(
                uidValue: user.uid,
                name: nombre,
                mail: emailController.text.trim(),
                photo: fotoUrl,
              );

              mostrarSnack("Inicio de sesión exitoso", ok: true);

              await Future.delayed(const Duration(milliseconds: 400));

              Navigator.pushReplacementNamed(context, "/inicio");
            } catch (e) {
              mostrarSnack("Correo o contraseña incorrectos.");
            }

            setState(() => cargando = false);
          },
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Center(
              child: Text(
                "Iniciar sesión",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🔥 INPUT TEXTO
  Widget _inputCampo({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required Function(String) onChanged,
    required bool valido,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withOpacity(0.25),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white, fontSize: 17),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white),
          border: InputBorder.none,
          icon: Icon(icon, color: Colors.white, size: 22),
          suffixIcon: valido
              ? const Icon(Icons.check_circle, color: Colors.greenAccent)
              : null,
        ),
        cursorColor: Colors.white,
      ),
    );
  }

  // 🔥 INPUT PASSWORD
  Widget _inputPassword({
    required String label,
    required TextEditingController controller,
    required bool oculto,
    required IconData icon,
    required Function(String) onChanged,
    required bool valido,
    required VoidCallback toggle,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(18),
      ),
      child: TextField(
        controller: controller,
        obscureText: oculto,
        style: const TextStyle(color: Colors.white),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white),
          border: InputBorder.none,
          icon: Icon(icon, color: Colors.white),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  oculto ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white,
                ),
                onPressed: toggle,
              ),
              if (valido)
                const Icon(Icons.check_circle, color: Colors.greenAccent),
            ],
          ),
        ),
        cursorColor: Colors.white,
      ),
    );
  }
}
