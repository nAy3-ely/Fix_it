import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'pantalla_base.dart';
import '../screens/user_session.dart';

class InicioPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PantallaBase(
      currentIndex: 0,
      contenido: _contenido(context),
    );
  }

  ImageProvider _avatarImage() {
    if (UserSession.fotoUrl != null && UserSession.fotoUrl!.isNotEmpty) {
      return NetworkImage(UserSession.fotoUrl!);
    }
    return const AssetImage('assets/images/user_default.png');
  }

  Widget _contenido(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _headerUsuario(),

          const SizedBox(height: 25),

          _bannerUnete(context),

          const SizedBox(height: 25),

          _titulo("Accesos rápidos"),
          const SizedBox(height: 15),

          _accesosRapidos(context),

          const SizedBox(height: 30),

          _titulo("Últimas solicitudes"),
          const SizedBox(height: 15),

          _solicitudesTiempoReal(),

          const SizedBox(height: 35),
        ],
      ),
    );
  }

  Widget _headerUsuario() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundImage: _avatarImage(),
          ),
          const SizedBox(width: 18),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hola, ${UserSession.nombre.isEmpty ? "Usuario" : UserSession.nombre}",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                UserSession.email.isEmpty ? "Sin correo" : UserSession.email,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _bannerUnete(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.orange.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.engineering,
              color: Colors.orange.shade800, size: 32),
          const SizedBox(width: 12),

          Expanded(
            child: Text(
              "¿Eres técnico y quieres trabajar con nosotros?\nPostúlate aquí",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.orange.shade900,
              ),
            ),
          ),

          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/formulario');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.shade700,
            ),
            child: const Text("Unirme"),
          ),
        ],
      ),
    );
  }

  Widget _titulo(String t) {
    return Text(
      t,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
    );
  }

  Widget _accesosRapidos(BuildContext context) {
    final List<Map<String, dynamic>> items = [
      {"nombre": "Electricidad", "icon": Icons.bolt_outlined},
      {"nombre": "Plomería", "icon": Icons.build_outlined},
      {"nombre": "Carpintería", "icon": Icons.chair_alt},
      {"nombre": "Asistencia Doméstica", "icon": Icons.cleaning_services},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: items.map((i) {
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.pushNamed(
              context,
              '/buscar',
              arguments: i["nombre"],
            );
          },
          child: Column(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.orange.shade100,
                child: Icon(
                  i["icon"],
                  color: Colors.orange.shade700,
                  size: 30,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                i["nombre"],
                style: const TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // 🔥 YA CORREGIDO → IMÁGENES DESDE STORAGE
  Widget _solicitudesTiempoReal() {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection("solicitudes")
          .where("usuario", isEqualTo: UserSession.email)
          .orderBy("fecha", descending: true)
          .limit(3)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Text(
            "Aún no tienes solicitudes.",
            style: TextStyle(color: Colors.black54, fontSize: 14),
          );
        }

        return Column(
          children: docs.map((d) {
            return _itemSolicitud(
              d['servicio'],
              d['estado'],
              d['imagen'], // URL STORAGE
            );
          }).toList(),
        );
      },
    );
  }

  // 🔥 TARJETA DE SOLICITUD (CON IMAGEN DE STORAGE)
  Widget _itemSolicitud(String servicio, String estado, String imagen) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              imagen,
              width: 55,
              height: 55,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(width: 12),

          Text(
            servicio,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),

          const Spacer(),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              estado,
              style: TextStyle(
                color: Colors.orange.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
