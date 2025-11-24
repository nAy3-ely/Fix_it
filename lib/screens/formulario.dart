import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart'; // 🔥 Storage IMPORTANTE
import 'pantalla_base.dart';

class FormularioPage extends StatefulWidget {
  const FormularioPage({super.key});

  @override
  State<FormularioPage> createState() => _FormularioPageState();
}

class _FormularioPageState extends State<FormularioPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nombres = TextEditingController();
  final TextEditingController _apellidos = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _telefono = TextEditingController();
  final TextEditingController _experiencia = TextEditingController();
  final TextEditingController _habilidades = TextEditingController();
  final TextEditingController _direccion = TextEditingController();

  String? _area = "Plomería";
  DateTime? _fechaNacimiento;

  // 🔥 FUNCIÓN PARA OBTENER LA URL REAL DEL STORAGE
  Future<String> obtenerUrlImagen(String area) async {
    String archivo;

    switch (area) {
      case "Plomería":
        archivo = "plomeria.jpg";
        break;
      case "Electricidad":
        archivo = "electricidad.jpg";
        break;
      case "Carpintería":
        archivo = "carpinteria.jpg";
        break;
      case "Asistencia Doméstica":
        archivo = "domestica.jpg";
        break;
      case "Cerrajería":
        archivo = "cerrajeria.jpg";
        break;
      case "Jardinería":
        archivo = "jardineria.jpg";
        break;
      default:
        archivo = "domestica.jpg";
    }

    final ref = FirebaseStorage.instance.ref().child(archivo);
    return await ref.getDownloadURL(); // 🔥 URL lista para mostrar en Image.network()
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1960),
      lastDate: DateTime.now(),
      locale: const Locale('es', 'ES'),
    );

    if (picked != null) {
      setState(() => _fechaNacimiento = picked);
    }
  }

  void _guardarTecnico() async {
    if (!_formKey.currentState!.validate() || _fechaNacimiento == null) return;

    // 🚀 OBTENER URL DEL STORAGE
    String urlImagen = await obtenerUrlImagen(_area!);

    await FirebaseFirestore.instance.collection("tecnicos").add({
      "nombres": _nombres.text.trim(),
      "apellidos": _apellidos.text.trim(),
      "correo": _email.text.trim(),
      "telefono": _telefono.text.trim(),
      "fechaNacimiento": _fechaNacimiento.toString().split(" ")[0],
      "area": _area,
      "experiencia": _experiencia.text.trim(),
      "habilidades": _habilidades.text.trim(),
      "direccion": _direccion.text.trim(),

      // 🔥 Guardamos URL verdadera
      "imagen": urlImagen,

      "fechaRegistro": DateTime.now(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Postulación enviada")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PantallaBase(
      currentIndex: 4,
      contenido: _buildForm(),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _campo(_nombres, "Nombres", Icons.person),
            const SizedBox(height: 15),

            _campo(_apellidos, "Apellidos", Icons.person_2_outlined),
            const SizedBox(height: 15),

            InkWell(
              onTap: _selectDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: "Fecha de nacimiento",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  _fechaNacimiento == null
                      ? "Seleccione una fecha"
                      : _fechaNacimiento.toString().split(" ")[0],
                ),
              ),
            ),

            const SizedBox(height: 15),

            _campo(_email, "Correo electrónico", Icons.email),
            const SizedBox(height: 15),

            _campo(_telefono, "Teléfono", Icons.phone,
                type: TextInputType.phone),
            const SizedBox(height: 25),

            DropdownButtonFormField<String>(
              value: _area,
              items: [
                "Plomería",
                "Electricidad",
                "Carpintería",
                "Asistencia Doméstica",
                "Cerrajería",
                "Jardinería"
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _area = v),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Área de postulación",
                prefixIcon: Icon(Icons.work),
              ),
            ),

            const SizedBox(height: 20),

            _campo(_experiencia, "Años de experiencia", Icons.timer,
                type: TextInputType.number),
            const SizedBox(height: 20),

            _campo(_habilidades, "Habilidades", Icons.star, maxLines: 3),
            const SizedBox(height: 20),

            _campo(_direccion, "Dirección", Icons.location_on, maxLines: 2),
            const SizedBox(height: 35),

            ElevatedButton.icon(
              onPressed: _guardarTecnico,
              icon: const Icon(Icons.send),
              label: const Text("Enviar postulación"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campo(
    TextEditingController c,
    String label,
    IconData icon, {
    int maxLines = 1,
    TextInputType type = TextInputType.text,
  }) {
    return TextFormField(
      controller: c,
      keyboardType: type,
      maxLines: maxLines,
      validator: (v) => (v == null || v.isEmpty) ? "Campo obligatorio" : null,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: Icon(icon),
      ),
    );
  }
}
