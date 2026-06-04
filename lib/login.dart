import 'package:flutter/material.dart';
import 'package:master_workshop/lista.dart';
import 'package:master_workshop/registro.dart';
import 'package:master_workshop/editar_taller.dart';
import 'package:master_workshop/widgets.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  late DatabaseReference _usuariosRef;
  late DatabaseReference _tallerRef;
  TextEditingController mailController = TextEditingController();
  TextEditingController contrasenaController = TextEditingController();

  @override
  void initState() {
    init();
    super.initState();
  }

  void init() async {
    _usuariosRef = FirebaseDatabase.instance.ref('Usuarios');
    _tallerRef = FirebaseDatabase.instance.ref('Talleres');
  }

  void agregarSesion(String dato, String idUsuario) async {
    SharedPreferences _pref = await SharedPreferences.getInstance();
    await _pref.setString(dato, idUsuario);
  }

  void login() async {
    await _usuariosRef
        .orderByChild('correo')
        .equalTo(mailController.text)
        .once()
        .then((event) {
      if (event.snapshot.children.isEmpty) {
        loginTaller();
      } else {
        var usuario = event.snapshot.children.first;
        if (usuario.child('correo').value.toString() == mailController.text &&
            usuario.child('contraseña').value.toString() ==
                contrasenaController.text) {
          agregarSesion(
              'idUsuario', usuario.child('idUsuario').value.toString());
          agregarSesion('idTaller', '0');
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (context) => const Lista()));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Contraseña incorrecta.")));
        }
      }
    });
  }

  void loginTaller() async {
    await _tallerRef
        .orderByChild('correo')
        .equalTo(mailController.text)
        .once()
        .then((event) {
      if (event.snapshot.children.isEmpty) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Usuario incorrecto.")));
      } else {
        var taller = event.snapshot.children.first;
        if (taller.child('correo').value.toString() == mailController.text &&
            taller.child('contraseña').value.toString() ==
                contrasenaController.text) {
          agregarSesion('idTaller', taller.child('idTaller').value.toString());
          agregarSesion('idUsuario', '0');
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (context) => const EditarTaller()));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Contraseña incorrecta.")));
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      appBar: const BarraSuperior(icono: Icons.account_box, titulo: "Login"),
      body: Center(
        child: Padding(
            padding: const EdgeInsets.all(50),
            child: SingleChildScrollView(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: double.maxFinite,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5)),
                  child: Padding(
                      padding: const EdgeInsets.fromLTRB(25, 75, 25, 50),
                      child: Column(children: [
                        TextField(
                          controller: mailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            hintText: 'Ingrese su email',
                          ),
                        ),
                        const SizedBox(height: 30),
                        TextField(
                          controller: contrasenaController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            hintText: 'Ingrese su contraseña',
                          ),
                        ),
                        const SizedBox(height: 80),
                        BotonPequeno(
                          texto: "Iniciar Sesión",
                          accion: () {
                            login();
                          },
                          ancho: 150,
                        ),
                        const SizedBox(height: 20),
                        BotonPequeno(
                            texto: "Registrarse",
                            accion: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => const Registrar()));
                            },
                            ancho: 150),
                      ])),
                ),
              ],
            ))),
      ),
    );
  }

  @override
  void dispose() {
    mailController.dispose();
    contrasenaController.dispose();
    super.dispose();
  }
}
