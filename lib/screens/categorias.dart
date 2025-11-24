import 'package:flutter/material.dart';
import 'pantalla_base.dart';

class CategoriasPage extends StatelessWidget {
  final List<Map<String, dynamic>> categorias = [
    {
      'nombre': 'Plomería',
      'imagen': 'assets/images/plomeria.jpg',
      'ruta': '/buscar',
    },
    {
      'nombre': 'Electricidad',
      'imagen': 'assets/images/electricidad.jpg',
      'ruta': '/buscar',
    },
    {
      'nombre': 'Carpintería',
      'imagen': 'assets/images/carpinteria.jpg',
      'ruta': '/buscar',
    },
    {
      'nombre': 'Asistencia Doméstica',
      'imagen': 'assets/images/domestica.jpg',
      'ruta': '/buscar',
    },
    {
      'nombre': 'Cerrajería',
      'imagen': 'assets/images/cerrajeria.jpg',
      'ruta': '/buscar',
    },
    {
      'nombre': 'Jardinería',
      'imagen': 'assets/images/jardineria.jpg',
      'ruta': '/buscar',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return PantallaBase(
      currentIndex: 1,
      contenido: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          itemCount: categorias.length,
          physics: BouncingScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 18,
            mainAxisSpacing: 18,
            childAspectRatio: 1.05,
          ),
          itemBuilder: (context, index) {
            final item = categorias[index];

            return GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  item['ruta'],
                  arguments: item['nombre'],
                );
              },
              child: TweenAnimationBuilder(
                duration: Duration(milliseconds: 300),
                tween: Tween<double>(begin: 1.0, end: 1.0),
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: child,
                  );
                },
                child: InkWell(
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      item['ruta'],
                      arguments: item['nombre'],
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                      image: DecorationImage(
                        image: AssetImage(item['imagen']),
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(
                          Colors.black.withOpacity(0.40),
                          BlendMode.darken,
                        ),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        item['nombre'],
                        style: TextStyle(
                          fontSize: 19,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                          shadows: [
                            Shadow(
                              color: Colors.black87,
                              blurRadius: 10,
                              offset: Offset(1, 1),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
