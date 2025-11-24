import 'package:flutter/material.dart';
import '../screens/user_session.dart';

class PantallaBase extends StatefulWidget {
  final Widget contenido;
  final int? currentIndex;

  const PantallaBase({
    required this.contenido,
    this.currentIndex,
    super.key,
  });

  @override
  State<PantallaBase> createState() => _PantallaBaseState();
}

class _PantallaBaseState extends State<PantallaBase> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<String> rutas = [
    '/inicio',
    '/categorias',
    '/buscar',
    '/solicitudes',
    '/formulario',
    '/perfil',
  ];

  int navIndex = 0;

  @override
  void initState() {
    super.initState();
    if (widget.currentIndex != null) {
      navIndex = widget.currentIndex!;
    }
  }

  ImageProvider _avatar() {
    if (UserSession.fotoUrl != null &&
        UserSession.fotoUrl!.isNotEmpty) {
      return NetworkImage(UserSession.fotoUrl!);
    }
    return AssetImage("assets/images/user_default.png");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,

      appBar: AppBar(
        title: Text("FIX IT!!"),
        leading: IconButton(
          icon: Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
      ),

      drawer: Drawer(
        child: NavigationDrawer(
          selectedIndex: navIndex,
          onDestinationSelected: (i) {
            setState(() => navIndex = i);
            Navigator.pushReplacementNamed(context, rutas[i]);
          },
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, 30, 20, 15),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundImage: _avatar(),
                  ),
                  SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        UserSession.nombre.isEmpty
                            ? "Usuario"
                            : UserSession.nombre,
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        UserSession.email.isEmpty
                            ? "Inicia sesión"
                            : UserSession.email,
                        style: TextStyle(
                            fontSize: 13, color: Colors.black54),
                      ),
                    ],
                  )
                ],
              ),
            ),

            NavigationDrawerDestination(
                icon: Icon(Icons.home), label: Text("Inicio")),
            NavigationDrawerDestination(
                icon: Icon(Icons.category), label: Text("Categorías")),
            NavigationDrawerDestination(
                icon: Icon(Icons.search), label: Text("Buscar")),
            NavigationDrawerDestination(
                icon: Icon(Icons.event_note), label: Text("Solicitudes")),
            NavigationDrawerDestination(
                icon: Icon(Icons.dynamic_form_outlined),
                label: Text("Formulario")),
            NavigationDrawerDestination(
                icon: Icon(Icons.person), label: Text("Perfil")),
          ],
        ),
      ),

      body: widget.contenido,
    );
  }
}
