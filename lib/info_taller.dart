import 'dart:convert';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:master_workshop/resenas.dart';
import 'package:master_workshop/servicios.dart';
import 'package:master_workshop/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class InfoTaller extends StatefulWidget {
  final String idTaller;
  const InfoTaller({super.key, required this.idTaller});

  @override
  State<InfoTaller> createState() => _InfoTallerState();
}

class _InfoTallerState extends State<InfoTaller> {
  late GoogleMapController mapController;
  DatabaseReference _tallerRef = FirebaseDatabase.instance.ref('Talleres');
  String idTaller = '';
  String nombre = '';
  String descripcion = '';
  String ubicacion = '';
  String plusCode = '';
  Future<LatLng>? coordenadas;
  double puntuacion = 0.0;

  @override
  void initState() {
    init();
    super.initState();
  }

  void init() async {
    idTaller = widget.idTaller;
    _tallerRef = _tallerRef.child(idTaller);
    await _tallerRef.once().then((event) {
      setState(() {
        nombre = event.snapshot.child('nombre').value.toString();
        descripcion = event.snapshot.child('descripción').value.toString();
        puntuacion =
            double.parse(event.snapshot.child('puntuación').value.toString());
      });
    });
  }

  Future<LatLng> setCoordenadas() async {
    await _tallerRef.once().then((event) {
      plusCode = event.snapshot.child('ubicación').value.toString();
    });
    print(plusCode);
    ubicacion = await http.Client().read(Uri.https('plus.codes', '/api', {
      'address': plusCode,
      'key': dotenv.env['GOOGLE_MAPS_API_KEY'] ?? ''
    }));

    Map<String, dynamic> ubicacionJson = const JsonDecoder().convert(ubicacion);
    Map<String, dynamic> location =
        ubicacionJson['plus_code']['geometry']['location'];
    LatLng coord = LatLng(location['lat'], location['lng']);

    return coord;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.onPrimaryFixed,
        appBar: BarraSuperior(
          icono: Icons.garage_rounded,
          titulo: nombre,
          atras: true,
        ),
        body: SingleChildScrollView(
          child: Center(
              child: Column(
            children: [
              Padding(
                  padding: const EdgeInsets.all(50),
                  child: Column(children: [
                    Text(descripcion),
                    const SizedBox(
                      height: 50,
                    ),
                    // ignore: sized_box_for_whitespace
                    Container(
                        width: double.maxFinite,
                        child: OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5)),
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero),
                            child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: ClipRRect(
                                    borderRadius: BorderRadius.circular(5),
                                    // Google map: https://developers.google.com/maps/documentation/android-sdk/get-api-key | https://codelabs.developers.google.com/codelabs/google-maps-in-flutter#3
                                    child: FutureBuilder(
                                        future: setCoordenadas(),
                                        builder: (context, snapshot) {
                                          if (snapshot.connectionState ==
                                              ConnectionState.done) {
                                            return SizedBox(
                                              width: double.maxFinite,
                                              height: 200,
                                              child: GoogleMap(
                                                onMapCreated:
                                                    (GoogleMapController
                                                        controller) {
                                                  mapController = controller;
                                                },
                                                initialCameraPosition:
                                                    CameraPosition(
                                                        target: snapshot.data!,
                                                        zoom: 17),
                                                markers: {
                                                  Marker(
                                                      markerId:
                                                          MarkerId(plusCode),
                                                      position: snapshot.data!)
                                                },
                                                onTap: (coord) async {
                                                  String url =
                                                      "https://www.google.com/maps/search/?api=1&query=${snapshot.data!.latitude},${snapshot.data!.longitude}";
                                                  if (await canLaunch(url)) {
                                                    await launch(url);
                                                  }
                                                },
                                              ),
                                            );
                                          }
                                          return const Text('');
                                        }))))),
                    const SizedBox(height: 25),
                    BotonTaller(
                        texto: "Nuestros Servicios",
                        accion: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => ServiciosScreen(
                                        idTaller: idTaller,
                                      )));
                        }),
                    const SizedBox(height: 25),
                    BotonTaller(
                        texto: "Reseñas",
                        accion: () {
                          Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => ResenasScreen(
                                        idTaller: idTaller,
                                      )));
                        }),
                    const SizedBox(height: 25),
                    BotonTaller(
                      texto: "Puntuación: ${parsePuntuacion(puntuacion)}",
                      accion: () {},
                      icono: Icons.star,
                    )
                  ])),
            ],
          )),
        ));
  }
}
