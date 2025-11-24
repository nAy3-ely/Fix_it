import 'dart:io';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'pantalla_base.dart';
import 'user_session.dart';

class Perfil extends StatefulWidget {
  const Perfil({Key? key}) : super(key: key);

  @override
  State<Perfil> createState() => _PerfilState();
}

class _PerfilState extends State<Perfil> {
  final nombreController = TextEditingController();

  @override
  void initState() {
    super.initState();
    nombreController.text = UserSession.nombre;
  }

  @override
  void dispose() {
    nombreController.dispose();
    super.dispose();
  }

  ImageProvider _avatarImage() {
    if (UserSession.fotoUrl != null &&
        UserSession.fotoUrl!.isNotEmpty) {
      return NetworkImage(UserSession.fotoUrl!);
    }
    return const AssetImage('user_default');
  }

  Future<void> _subirFoto() async {
    if (!UserSession.isLoggedIn || UserSession.uid.isEmpty) return;

    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);

    if (picked == null) return;

    final file = File(picked.path);

    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('perfiles')
          .child('${UserSession.uid}.jpg');

      await ref.putFile(file);
      final url = await ref.getDownloadURL();

      // guardar en Firestore
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(UserSession.uid)
          .update({"fotoUrl": url});

      UserSession.updateFoto(url);

      setState(() {}); // refrescar avatar

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Foto actualizada")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al subir foto: $e")),
      );
    }
  }

  Future<void> _guardarNombre() async {
    final nuevoNombre = nombreController.text.trim();
    if (nuevoNombre.isEmpty || !UserSession.isLoggedIn) return;

    try {
      await FirebaseAuth.instance.currentUser?.updateDisplayName(nuevoNombre);

      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(UserSession.uid)
          .update({"nombre": nuevoNombre});

      UserSession.updateNombre(nuevoNombre);

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nombre actualizado")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al actualizar nombre: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Si NO hay sesión → pantalla sin AppBar
    if (!UserSession.isLoggedIn) {
      return Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFFFF6E9),
                Color(0xFFE8F5FF),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: Container(
                  width: 350,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 30, vertical: 40),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.white70, width: 1.2),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/icon_oficios.png',
                        height: 95,
                      ),
                      const SizedBox(height: 25),
                      const Text(
                        'Aún no has iniciado sesión',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Inicia sesión para acceder a tu perfil, tus servicios y tus solicitudes.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/login'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF78D02),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 45, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 3,
                        ),
                        child: const Text("Iniciar sesión"),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/registro'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFF39C12),
                          side: const BorderSide(
                            color: Color(0xFFF39C12),
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 45, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text("Registrarse"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // SI hay sesión → perfil normal dentro de PantallaBase
    return PantallaBase(
      currentIndex: 5,
      contenido: _buildPerfil(context),
    );
  }

  Widget _buildPerfil(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          GestureDetector(
            onTap: _subirFoto,
            child: CircleAvatar(
              radius: 60,
              backgroundImage: _avatarImage(),
            ),
          ),

          const SizedBox(height: 12),
          const Text(
            "Toca la foto para cambiarla",
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),

          const SizedBox(height: 20),

          TextField(
            controller: nombreController,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: "Nombre",
            ),
          ),

          const SizedBox(height: 5),

          Text(
            UserSession.email,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),

          const SizedBox(height: 10),

          ElevatedButton(
            onPressed: _guardarNombre,
            child: const Text("Guardar nombre"),
          ),

          const SizedBox(height: 30),
          const Divider(),

          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Cerrar sesión'),
            onTap: () {
              UserSession.logout();
              FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
    );
  }
}
