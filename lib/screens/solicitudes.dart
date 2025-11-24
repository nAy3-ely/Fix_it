import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'pantalla_base.dart';
import 'user_session.dart';

class SolicitudesPage extends StatelessWidget {
  Color _colorEstado(String estado) {
    switch (estado) {
      case 'En espera':
        return Colors.orange;
      case 'En camino':
        return Colors.blue;
      case 'Aprobada':
        return Colors.green;
    }
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return PantallaBase(
      currentIndex: 3,
      contenido: Padding(
        padding: const EdgeInsets.all(16.0),
        child: StreamBuilder(
          stream: FirebaseFirestore.instance
              .collection("solicitudes")
              .where("usuario", isEqualTo: UserSession.email)
              .orderBy("fecha", descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data!.docs;

            if (docs.isEmpty) {
              return Center(
                child: Text(
                  'No tienes solicitudes aún.',
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),
              );
            }

            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, i) {
                final d = docs[i].data();

                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      d["imagen"],
                      width: 55,
                      height: 55,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(
                    d["servicio"],
                    style: TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d["categoria"],
                          style: TextStyle(color: Colors.black54)),
                      const SizedBox(height: 6),
                      Container(
                        padding: EdgeInsets.symmetric(
                            vertical: 5, horizontal: 12),
                        decoration: BoxDecoration(
                          color: _colorEstado(d["estado"]).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          d["estado"],
                          style: TextStyle(
                            color: _colorEstado(d["estado"]),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert),
                    onSelected: (value) {
                      FirebaseFirestore.instance
                          .collection("solicitudes")
                          .doc(docs[i].id)
                          .update({"estado": value});
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                          value: "En espera", child: Text("En espera")),
                      PopupMenuItem(
                          value: "En camino", child: Text("En camino")),
                      PopupMenuItem(
                          value: "Aprobada", child: Text("Aprobada")),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
