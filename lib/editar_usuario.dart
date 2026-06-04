import 'package:flutter/material.dart';
import 'package:master_workshop/lista.dart';
import 'package:master_workshop/widgets.dart';
import 'package:firebase_database/firebase_database.dart';

class EditarUsuario extends StatefulWidget {
  final String idUsuario;
  const EditarUsuario({super.key, required this.idUsuario});

  @override
  State<EditarUsuario> createState() => _EditarUsuarioState();
}

class _EditarUsuarioState extends State<EditarUsuario> {
  String idUsuario = '0';
  final TextEditingController _usuarioController = TextEditingController();
  final TextEditingController _mailController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();
  DatabaseReference _usuarioRef = FirebaseDatabase.instance.ref('Usuarios');

  @override
  void initState() {
    init();
    super.initState();
  }

  void init() async {
    idUsuario = widget.idUsuario;
    _usuarioRef = _usuarioRef.child(idUsuario);
    await _usuarioRef.once().then((event) {
      setState(() {
        _usuarioController.text =
            event.snapshot.child('nombre').value.toString();
        _mailController.text = event.snapshot.child('correo').value.toString();
        _contrasenaController.text =
            event.snapshot.child('contraseña').value.toString();
      });
    });
  }

  void editar() async {
    _usuarioRef.update({
      'nombre': _usuarioController.text,
      'correo': _mailController.text,
      'contraseña': _contrasenaController.text
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.primary,
        appBar: const BarraSuperior(
          icono: Icons.edit,
          titulo: "Editar datos del usuario",
        ),
        body: Center(
            child: SingleChildScrollView(
                child: Center(
                    child: Padding(
          padding: const EdgeInsets.all(50),
          child: Column(
            children: [
              Container(
                width: double.maxFinite,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5)),
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(25, 50, 25, 50),
                    child: Column(children: [
                      const Row(children: [
                        Text(
                          "Nombre de usuario:",
                          style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold),
                        )
                      ]),
                      TextField(
                        controller: _usuarioController,
                        decoration: const InputDecoration(
                          hintText: 'Nombre de usuario',
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Row(children: [
                        Text(
                          "Correo electrónico:",
                          style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold),
                        )
                      ]),
                      TextField(
                        controller: _mailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: 'Ingrese su correo',
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Row(children: [
                        Text(
                          "Contraseña:",
                          style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold),
                        )
                      ]),
                      TextField(
                        controller: _contrasenaController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: 'Ingrese su contraseña',
                        ),
                      ),
                      const SizedBox(height: 40),
                      BotonPequeno(
                        texto: "Editar datos",
                        accion: () {
                          editar();
                          Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const Lista()));
                        },
                        ancho: 150,
                      ),
                      const SizedBox(height: 50),
                      BotonPequeno(
                        texto: "Cancelar",
                        accion: () {
                          Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const Lista()));
                        },
                        color: Colors.red,
                        ancho: 150,
                      )
                    ])),
              )
            ],
          ),
        )))));
  }
}
