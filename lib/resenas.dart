import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_database/ui/firebase_animated_list.dart';
import 'package:flutter/material.dart';
import 'package:master_workshop/agregar_resena.dart';
import 'package:master_workshop/editar_resena.dart';
import 'package:master_workshop/info_taller.dart';
import 'package:master_workshop/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ResenasScreen extends StatefulWidget {
  final String idTaller;
  const ResenasScreen({super.key, required this.idTaller});

  @override
  State<ResenasScreen> createState() => _OpinionesScreenState();
}

class _OpinionesScreenState extends State<ResenasScreen> {
  final DatabaseReference _resenaRef = FirebaseDatabase.instance.ref('Reseñas');
  final DatabaseReference _usuarioRef =
      FirebaseDatabase.instance.ref('Usuarios');
  String idTaller = '';
  String idUsuario = '';
  bool hayResena = false;

  @override
  void initState() {
    init();
    super.initState();
  }

  void init() async {
    idTaller = widget.idTaller;
    SharedPreferences _pref = await SharedPreferences.getInstance();
    idUsuario = _pref.getString('idUsuario') ?? '0';
    _resenaRef
        .orderByChild('idUsuario')
        .equalTo(idUsuario)
        .once()
        .then((event) {
      setState(() {
        hayResena = event.snapshot.children.isEmpty;
      });
    });
  }

  Widget agregar() {
    Widget res = const Text('');
    if (hayResena) {
      res = BotonTaller(
        texto: "Agregar reseña",
        accion: () {
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      AgregarResena(idTaller: idTaller, idUsuario: idUsuario)));
        },
        icono: Icons.add,
      );
    } else {
      res = const Text('');
    }
    return res;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      appBar: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: 100,
          backgroundColor: Theme.of(context).colorScheme.primary,
          title: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    InfoTaller(idTaller: idTaller)));
                      },
                      child: const Icon(Icons.arrow_back),
                    ),
                    const Padding(padding: EdgeInsets.only(left: 10)),
                    const Icon(Icons.star_rounded, size: 25),
                    const SizedBox(width: 10),
                  ],
                ),
                const Expanded(
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                      Text(
                        "Reseñas",
                        textAlign: TextAlign.right,
                      ),
                    ])),
              ]),
            ),
          )),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(50),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              agregar(),
              const SizedBox(height: 20.0),
              Expanded(
                  child: FirebaseAnimatedList(
                      query:
                          _resenaRef.orderByChild('idTaller').equalTo(idTaller),
                      itemBuilder: (context, snapshot, animation, index) {
                        List<String> format = DateTime.now()
                            .toIso8601String()
                            .split('T')
                            .first
                            .split('-');
                        String fecha = "${format[2]}/${format[1]}/${format[0]}";
                        var future = _usuarioRef
                            .child(snapshot.child('idUsuario').value.toString())
                            .once();
                        return FutureBuilder(
                            future: future,
                            builder: (context, snap) {
                              if (snap.hasData) {
                                String nombre = snap.data!.snapshot
                                    .child('nombre')
                                    .value
                                    .toString();
                                return OpinionCard(
                                  fotoUrl: 'https://via.placeholder.com/50',
                                  nombre: nombre,
                                  fecha: fecha,
                                  estrellas: double.parse(snapshot
                                      .child('puntuación')
                                      .value
                                      .toString()),
                                  opinion:
                                      snapshot.child('reseña').value.toString(),
                                  editar: (idUsuario ==
                                          snapshot
                                              .child('idUsuario')
                                              .value
                                              .toString())
                                      ? true
                                      : false,
                                  idTaller: idTaller,
                                  idUsuario: idUsuario,
                                );
                              } else {
                                return const Text('');
                              }
                            });
                      })),
            ],
          ),
        ),
      ),
    );
  }
}

class OpinionCard extends StatelessWidget {
  final String fotoUrl;
  final String nombre;
  final String fecha;
  final double estrellas;
  final String opinion;
  final bool editar;
  final String idTaller;
  final String idUsuario;

  const OpinionCard(
      {super.key,
      required this.fotoUrl,
      required this.nombre,
      required this.fecha,
      required this.estrellas,
      required this.opinion,
      this.editar = false,
      required this.idTaller,
      required this.idUsuario});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto del usuario
            CircleAvatar(
              backgroundImage: NetworkImage(fotoUrl),
              radius: 25.0,
            ),
            const SizedBox(width: 10.0),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nombre,
                    style: const TextStyle(
                        color: Colors.black87, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    fecha,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 5.0),
                  // Estrellas
                  Row(
                    children: List.generate(5, (index) {
                      if (estrellas - index == 0.5) {
                        return Icon(
                          Icons.star_half,
                          color: Colors.yellow[700],
                          size: 20.0,
                        );
                      } else {
                        return Icon(
                            index < estrellas ? Icons.star : Icons.star_border,
                            color: Colors.yellow[700],
                            size: 20);
                      }
                    }),
                  ),
                  const SizedBox(height: 5.0),
                  Text(
                    opinion,
                    style: const TextStyle(color: Colors.black87),
                  ),
                ],
              ),
            ),
            if (editar == true)
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => EditarResena(
                              idTaller: idTaller, idUsuario: idUsuario)));
                },
              )
          ],
        ),
      ),
    );
  }
}
