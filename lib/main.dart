import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// 🔥 Firebase
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// 👉 NECESARIO PARA DatePicker EN ESPAÑOL
import 'package:flutter_localizations/flutter_localizations.dart';

// Tema
import 'theme_provider.dart';

// Pantallas
import 'screens/bienvenida.dart';
import 'screens/login.dart';
import 'screens/registro.dart';
import 'screens/perfil.dart';
import 'screens/botones.dart';
import 'screens/categorias.dart';
import 'screens/buscar.dart';
import 'screens/solicitudes.dart';
import 'screens/formulario.dart';
import 'screens/inicio.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FIXIT',

      // ⭐ PARA QUE funcione showDatePicker SIN ERRORES
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', 'ES'),
        Locale('en', 'US'),
      ],

      themeMode: themeProvider.themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.orange,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.deepPurple,
      ),

      initialRoute: '/',

      routes: {
        '/': (context) => BienvenidaPage(),
        '/inicio': (context) => InicioPage(),
        '/login': (context) => LoginPage(),
        '/registro': (context) => RegistroPage(),
        '/perfil': (context) => Perfil(),
        '/botones': (context) => BotonesPage(),
        '/categorias': (context) => CategoriasPage(),
        '/buscar': (context) => BuscarPage(),
        '/solicitudes': (context) => SolicitudesPage(),
        '/formulario': (context) => FormularioPage(),
      },
    );
  }
}
