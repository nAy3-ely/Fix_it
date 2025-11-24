import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'pantalla_base.dart';
import 'detalle_tecnico.dart';

class BuscarPage extends StatefulWidget {
  @override
  _BuscarPageState createState() => _BuscarPageState();
}

class _BuscarPageState extends State<BuscarPage> {
  String consulta = '';
  String categoriaSeleccionada = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is String) categoriaSeleccionada = args;
  }

  @override
  Widget build(BuildContext context) {
    return PantallaBase(
      currentIndex: 2,
      contenido: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.orange.shade50,
                labelText: categoriaSeleccionada.isEmpty
                    ? 'Buscar técnico...'
                    : 'Buscar en $categoriaSeleccionada...',
                prefixIcon: Icon(Icons.search, color: Colors.orange.shade800),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onChanged: (value) => setState(() => consulta = value),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection("tecnicos")
                    .orderBy("nombres")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  final resultados = docs.where((d) {
                    final nombre =
                        "${d['nombres']} ${d['apellidos']}".toLowerCase();

                    final area = d["area"] ?? "";

                    final matchTexto =
                        nombre.contains(consulta.toLowerCase());

                    final matchCat = categoriaSeleccionada.isEmpty
                        ? true
                        : area == categoriaSeleccionada;

                    return matchTexto && matchCat;
                  }).toList();

                  if (resultados.isEmpty) {
                    return Center(
                      child: Text(
                        "No se encontraron técnicos.",
                        style:
                            TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: resultados.length,
                    itemBuilder: (context, i) {
                      final t = resultados[i].data();

                      return AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        margin: EdgeInsets.only(bottom: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.all(12),

                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              t["imagen"],
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            ),
                          ),

                          title: Text(
                            "${t['nombres']} ${t['apellidos']}",
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold),
                          ),

                          subtitle: Text(
                            t["area"],
                            style: TextStyle(color: Colors.black54),
                          ),

                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DetalleTecnicoPage(tecnico: t),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
