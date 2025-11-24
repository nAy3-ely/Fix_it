// 🔥 REGISTRO CON DISEÑO B DEL LOGIN

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const colorPrimario = Color(0xFFF6A23C);
const colorOscuro = Color(0xFF8C6B2F);

class RegistroPage extends StatefulWidget {
  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final nombreController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final passConfirmController = TextEditingController();

  bool ocultarPass = true;
  bool ocultarPassConfirm = true;

  bool nombreValido = false;
  bool emailValido = false;
  bool passValida = false;
  bool passConfirmValida = false;

  bool cargando = false;

  void mostrarSnack(String mensaje, {bool ok = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje, style: const TextStyle(fontSize: 15)),
        backgroundColor: ok ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    nombreController.dispose();
    emailController.dispose();
    passController.dispose();
    passConfirmController.dispose();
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
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/icon_oficios.png',
                        height: 85,
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Crear una cuenta',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 25),

                      _inputCampo(
                        label: "Nombre completo",
                        controller: nombreController,
                        icon: Icons.person_outline,
                        valido: nombreValido,
                        onChanged: (v) {
                          setState(() => nombreValido = v.trim().length >= 3);
                        },
                      ),

                      const SizedBox(height: 18),

                      _inputCampo(
                        label: "Correo electrónico",
                        controller: emailController,
                        icon: Icons.email_outlined,
                        valido: emailValido,
                        onChanged: (v) {
                          setState(() => emailValido = v.contains("@"));
                        },
                      ),

                      const SizedBox(height: 18),

                      _inputPassword(
                        label: "Contraseña",
                        controller: passController,
                        oculto: ocultarPass,
                        icon: Icons.lock_outline,
                        valido: passValida,
                        onChanged: (v) {
                          setState(() => passValida = v.length >= 6);
                        },
                        toggle: () =>
                            setState(() => ocultarPass = !ocultarPass),
                      ),

                      const SizedBox(height: 18),

                      _inputPassword(
                        label: "Confirmar contraseña",
                        controller: passConfirmController,
                        oculto: ocultarPassConfirm,
                        icon: Icons.lock_reset_outlined,
                        valido: passConfirmValida,
                        onChanged: (v) {
                          setState(() =>
                              passConfirmValida = v == passController.text);
                        },
                        toggle: () => setState(
                            () => ocultarPassConfirm = !ocultarPassConfirm),
                      ),

                      const SizedBox(height: 28),

                      cargando
                          ? const CircularProgressIndicator(color: Colors.white)
                          : _botonRegistro(),

                      const SizedBox(height: 18),

                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, "/login"),
                        child: const Text(
                          "¿Ya tienes una cuenta? Inicia sesión",
                          style: TextStyle(
                            color: Colors.white70,
                            decoration: TextDecoration.underline,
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

  // BOTÓN REGISTRO
  Widget _botonRegistro() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [colorPrimario, colorOscuro],
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () async {
            final nombre = nombreController.text.trim();
            final email = emailController.text.trim();
            final pass = passController.text.trim();
            final pass2 = passConfirmController.text.trim();

            if (nombre.isEmpty ||
                email.isEmpty ||
                pass.isEmpty ||
                pass2.isEmpty) {
              mostrarSnack("Completa todos los campos.");
              return;
            }

            if (pass.length < 6) {
              mostrarSnack("La contraseña debe tener mínimo 6 caracteres.");
              return;
            }

            if (pass != pass2) {
              mostrarSnack("Las contraseñas no coinciden.");
              return;
            }

            setState(() => cargando = true);

            try {
              UserCredential cred =
                  await FirebaseAuth.instance.createUserWithEmailAndPassword(
                email: email,
                password: pass,
              );

              await cred.user!.updateDisplayName(nombre);

              await FirebaseFirestore.instance
                  .collection("usuarios")
                  .doc(cred.user!.uid)
                  .set({
                "uid": cred.user!.uid,
                "nombre": nombre,
                "email": email,
                "fotoUrl": "", // sin foto al inicio
                "creado": DateTime.now(),
              });

              mostrarSnack("Registro exitoso 🎉", ok: true);

              await Future.delayed(const Duration(milliseconds: 600));

              Navigator.pushReplacementNamed(context, "/login");
            } catch (e) {
              mostrarSnack("Error al registrar: $e");
            }

            setState(() => cargando = false);
          },
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Center(
              child: Text(
                "Registrarse",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // INPUT TEXTO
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

  // INPUT PASSWORD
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
