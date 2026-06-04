import 'package:flutter/material.dart';
import 'package:master_workshop/widgets.dart';
import 'package:firebase_database/firebase_database.dart';

class Registrar extends StatefulWidget {
  const Registrar({super.key});

  @override
  State<Registrar> createState() => _RegistrarState();
}

class _RegistrarState extends State<Registrar> {
  final TextEditingController _usuarioController = TextEditingController();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();
  late DatabaseReference _usuariosRef;

  @override
  void initState() {
    init();
    super.initState();
  }

  void init() async {
    _usuariosRef = FirebaseDatabase.instance.ref('Usuarios');
  }

  void registrar() async {
    DatabaseReference _newUsuario = _usuariosRef.push();
    _newUsuario.set({
      'idUsuario': _newUsuario.key,
      'nombre': _usuarioController.text,
      'correo': _correoController.text,
      'contraseña': _contrasenaController.text
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      appBar: const BarraSuperior(
        icono: Icons.person_add,
        titulo: "Registrar",
        atras: true,
      ),
      body: Center(
          child: SingleChildScrollView(
              child: Center(
                  child: Padding(
        padding: const EdgeInsets.all(50),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: double.maxFinite,
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(5)),
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(25, 75, 25, 50),
                  child: Column(children: [
                    TextField(
                      controller: _usuarioController,
                      decoration: const InputDecoration(
                        hintText: 'Ingrese su nombre de usuario',
                      ),
                    ),
                    const SizedBox(
                      height: 30,
                    ),
                    TextField(
                      controller: _correoController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'Ingrese su correo',
                      ),
                    ),
                    const SizedBox(height: 30),
                    TextField(
                      controller: _contrasenaController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        hintText: 'Ingrese su contraseña',
                      ),
                    ),
                    const SizedBox(height: 80),
                    BotonPequeno(
                        texto: "Registrarse",
                        accion: () {
                          registrar();
                          Navigator.pop(context);
                        },
                        ancho: 150),
                  ])),
            ),
          ],
        ),
      )))),
    );
  }

  @override
  void dispose() {
    _usuarioController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }
}
