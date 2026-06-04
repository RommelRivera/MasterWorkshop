import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_database/ui/firebase_animated_list.dart';
import 'package:flutter/material.dart';
import 'package:master_workshop/widgets.dart';

class ServiciosScreen extends StatefulWidget {
  final String idTaller;
  const ServiciosScreen({super.key, required this.idTaller});

  @override
  State<ServiciosScreen> createState() => _ServiciosScreenState();
}

class _ServiciosScreenState extends State<ServiciosScreen> {
  DatabaseReference _serviciosRef = FirebaseDatabase.instance.ref('Servicios');
  String idTaller = '';

  @override
  void initState() {
    init();
    super.initState();
  }

  void init() async {
    idTaller = widget.idTaller;
    _serviciosRef = _serviciosRef.child(idTaller);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.primary,
        appBar: const BarraSuperior(
          icono: Icons.settings_suggest,
          titulo: "Nuestros servicios",
          atras: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(50),
            child: FirebaseAnimatedList(
                query: _serviciosRef,
                itemBuilder: (context, snapshot, animation, index) {
                  if (snapshot.value.toString() == idTaller) {
                    return const Text('');
                  }
                  List<String> servicios =
                      snapshot.child('servicios').value.toString().split(',');
                  return Column(children: [
                    Container(
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(5)),
                        child: ExpansionTile(
                          title: Text(snapshot.child('nombre').value.toString(),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18)),
                          children: serviciosList(servicios),
                        )),
                    const SizedBox(
                      height: 25,
                    ),
                  ]);
                }),
          ),
        ));
  }
}

List<Widget> serviciosList(List<String> listaServicios) {
  List<Widget> servicios = [];
  for (String servicio in listaServicios) {
    servicios.add(ListTile(title: Text(servicio)));
  }
  return servicios;
}
