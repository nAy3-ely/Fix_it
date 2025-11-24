import 'package:flutter/material.dart';
import 'pantalla_base.dart';
import '../models/servicio.dart';

class DetallePage extends StatelessWidget {
  final Servicio servicio;

  const DetallePage({required this.servicio});

  @override
  Widget build(BuildContext context) {
    final bool esSolicitado = solicitudes.contains(servicio);

    return PantallaBase(
      contenido: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ⭐ Imagen con borde
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                servicio.imagen,
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 20),

            // ⭐ Nombre del servicio
            Text(
              servicio.nombre,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            // ⭐ Categoría
            Row(
              children: [
                Icon(Icons.work_outline, size: 20, color: Colors.orange.shade700),
                const SizedBox(width: 6),
                Text(
                  servicio.categoria,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.orange.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ⭐ Descripción
            Text(
              servicio.descripcion,
              style: const TextStyle(
                fontSize: 16,
                height: 1.4,
                color: Colors.black87,
              ),
              textAlign: TextAlign.left,
            ),

            const SizedBox(height: 25),

            // ⭐ Título habilidades
            const Text(
              "Habilidades",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            // ⭐ Chips de habilidades
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: servicio.habilidades.map((h) {
                return Chip(
                  label: Text(h),
                  backgroundColor: Colors.orange.shade50,
                  labelStyle: TextStyle(
                    color: Colors.orange.shade800,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 35),

            // ⭐ BOTÓN SOLICITAR PRO
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(
                  Icons.event_note,
                  color: Colors.white,
                ),
                label: Text(
                  esSolicitado ? "Ya solicitado" : "Solicitar este servicio",
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () {
                  if (!esSolicitado) {
                    solicitudes.add(servicio);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Solicitud enviada correctamente"),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Ya has solicitado este servicio"),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF08A1C),
                  padding: const EdgeInsets.symmetric(vertical: 14),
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
