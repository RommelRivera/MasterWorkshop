import 'package:flutter/material.dart';
import 'package:master_workshop/lista.dart';
import 'package:master_workshop/login.dart';
import 'package:master_workshop/editar_taller.dart';
import 'package:master_workshop/widgets.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(options: DefaultFirebaseOptions().currentPlatform);
  runApp(const MasterWorkshop());
}

class MasterWorkshop extends StatelessWidget {
  const MasterWorkshop({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      color: Colors.white,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          primary: fondo,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Theme.of(context).colorScheme.primary,
          titleTextStyle: const TextStyle(
              fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 22),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontWeight: FontWeight.bold),
          bodyMedium: TextStyle(color: Colors.white, fontSize: 18),
        ),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  void initState() {
    super.initState();
    revisarSesion();
  }

  revisarSesion() async {
    SharedPreferences _pref = await SharedPreferences.getInstance();
    String idUsuario = _pref.getString('idUsuario') ?? '0';
    String idTaller = _pref.getString('idTaller') ?? '0';

    if (idUsuario != '0') {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => const Lista()));
    } else if (idTaller != '0') {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (context) => const EditarTaller()));
    } else {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => const Login()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: const Center(),
    );
  }
}
