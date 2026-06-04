import 'package:flutter/material.dart';
import 'package:master_workshop/resenas.dart';
import 'package:master_workshop/widgets.dart';
import 'package:firebase_database/firebase_database.dart';

class EditarResena extends StatefulWidget {
  final String idTaller;
  final String idUsuario;
  const EditarResena(
      {super.key, required this.idTaller, required this.idUsuario});

  @override
  State<EditarResena> createState() => EditarResenaState();
}

class EditarResenaState extends State<EditarResena> {
  String idTaller = '0';
  String idUsuario = '0';
  final TextEditingController _estrellasController = TextEditingController();
  final TextEditingController _resenaController = TextEditingController();
  final DatabaseReference _resenaRef = FirebaseDatabase.instance.ref('Reseñas');
  final DatabaseReference _tallerRef =
      FirebaseDatabase.instance.ref('Talleres');
  String idResena = '0';
  String puntuacionOld = "";
  String puntuacionTaller = "";
  String cantidad = "";
  String selectedEstrella = "";

  @override
  void initState() {
    init();
    super.initState();
  }

  void init() async {
    idTaller = widget.idTaller;
    idUsuario = widget.idUsuario;
    await _resenaRef
        .orderByChild('idTaller')
        .equalTo(idTaller)
        .once()
        .then((event) {
      for (var entry in event.snapshot.children) {
        if (entry.child('idUsuario').value.toString() == idUsuario) {
          setState(() {
            idResena = entry.key ?? '';
            _estrellasController.text =
                entry.child('puntuación').value.toString();
            _resenaController.text = entry.child('reseña').value.toString();
            selectedEstrella = _estrellasController.text;
            puntuacionOld = _estrellasController.text;
          });
        }
      }
    });
    await _tallerRef
        .orderByChild('idTaller')
        .equalTo(idTaller)
        .once()
        .then((event) {
      for (var entry in event.snapshot.children) {
        setState(() {
          cantidad = entry.child('reseñas').value.toString();
          puntuacionTaller = entry.child('puntuación').value.toString();
        });
      }
    });
  }

  void editar() async {
    double puntuacion = double.parse(_estrellasController.text);
    _tallerRef.child(idTaller).update({
      'puntuación':
          (((double.parse(cantidad) * (double.parse(puntuacionTaller))) -
                  double.parse(puntuacionOld) +
                  puntuacion) /
              double.parse(cantidad))
    });
    _resenaRef
        .child(idResena)
        .update({'puntuación': puntuacion, 'reseña': _resenaController.text});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      appBar: const BarraSuperior(
        icono: Icons.edit,
        titulo: "Editar reseña",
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
                    padding: const EdgeInsets.fromLTRB(25, 75, 25, 50),
                    child: Column(children: [
                      const Row(children: [
                        Text(
                          "Estrellas:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                              color: Colors.black87),
                        )
                      ]),
                      DropdownButtonHideUnderline(
                          child: Container(
                              width: 300,
                              decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor,
                                  borderRadius: BorderRadius.circular(15)),
                              child: DropdownMenu(
                                menuHeight: 300,
                                controller: _estrellasController,
                                menuStyle: MenuStyle(
                                  backgroundColor:
                                      WidgetStateProperty.resolveWith((states) {
                                    return Theme.of(context).primaryColor;
                                  }),
                                ),
                                inputDecorationTheme: InputDecorationTheme(
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(15))),
                                dropdownMenuEntries: estrellas(),
                                width: 300,
                                textStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                                onSelected: (value) {
                                  setState(() {
                                    selectedEstrella = value;
                                  });
                                },
                              ))),
                      const SizedBox(
                        height: 30,
                      ),
                      const Row(children: [
                        Text("Reseña:",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 22,
                                color: Colors.black87))
                      ]),
                      TextField(
                        controller: _resenaController,
                        decoration: const InputDecoration(
                          hintText: 'Ingrese su reseña',
                        ),
                        maxLines: 10,
                      ),
                      const SizedBox(height: 40),
                      BotonPequeno(
                          texto: "Editar reseña",
                          accion: () {
                            editar();
                            Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        ResenasScreen(idTaller: idTaller)));
                          },
                          ancho: 150),
                      const SizedBox(height: 50),
                      BotonPequeno(
                        texto: "Cancelar",
                        accion: () {
                          Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      ResenasScreen(idTaller: idTaller)));
                        },
                        color: Colors.red,
                        ancho: 150,
                      )
                    ])),
              )
            ],
          ),
        ),
      ))),
    );
  }
}
