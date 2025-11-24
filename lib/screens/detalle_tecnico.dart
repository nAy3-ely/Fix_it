import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'pantalla_base.dart';
import '../screens/user_session.dart';

class DetalleTecnicoPage extends StatelessWidget {
  final Map<String, dynamic> tecnico;

  const DetalleTecnicoPage({
    super.key,
    required this.tecnico,
  });

  @override
  Widget build(BuildContext context) {
    return PantallaBase(
      contenido: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // FOTO DEL TÉCNICO DESDE FIREBASE STORAGE
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                tecnico["imagen"],
                width: double.infinity,
                height: 230,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "${tecnico['nombres']} ${tecnico['apellidos']}",
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Icon(Icons.engineering,
                    size: 20, color: Colors.orange.shade700),
                const SizedBox(width: 6),
                Text(
                  tecnico["area"],
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.orange.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Text(
              "Años de experiencia",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              tecnico["experiencia"],
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            Text(
              "Habilidades",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: tecnico["habilidades"]
                  .toString()
                  .split(',')
                  .map(
                    (h) => Chip(
                      label: Text(h.trim()),
                      backgroundColor: Colors.orange.shade50,
                      labelStyle: TextStyle(
                        color: Colors.orange.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                  .toList(),
            ),

            const SizedBox(height: 35),

            // BOTÓN PARA SOLICITAR TÉCNICO
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.event_note, color: Colors.white),
                label: const Text(
                  "Solicitar este técnico",
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection("solicitudes")
                      .add({
                    "servicio":
                        "${tecnico['nombres']} ${tecnico['apellidos']}",
                    "categoria": tecnico["area"],
                    "imagen": tecnico["imagen"], // URL STORAGE
                    "estado": "En espera",
                    "fecha": FieldValue.serverTimestamp(), // CORREGIDO
                    "usuario": UserSession.email,
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("Solicitud enviada correctamente")),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF08A1C),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
