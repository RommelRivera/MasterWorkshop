import 'package:flutter/material.dart';

const Color fondo = Color(0xFF001D36);

class BarraSuperior extends StatelessWidget implements PreferredSizeWidget {
  final IconData icono;
  final String titulo;
  final bool atras;
  const BarraSuperior(
      {super.key,
      required this.icono,
      required this.titulo,
      this.atras = false});

  @override
  final Size preferredSize = const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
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
                  if (atras)
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Icon(Icons.arrow_back),
                    ),
                  const Padding(padding: EdgeInsets.only(left: 10)),
                  Icon(icono, size: 25),
                  const SizedBox(width: 10),
                ],
              ),
              Expanded(
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                    Text(
                      titulo,
                      textAlign: TextAlign.right,
                    ),
                  ])),
            ]),
          ),
        ));
  }
}

class TextoExpandido extends StatelessWidget {
  final String texto;
  final Color? color;
  const TextoExpandido(
      {super.key, required this.texto, this.color = Colors.black87});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
          child: Text(
        texto,
        style: TextStyle(color: color),
      ))
    ]);
  }
}

class BotonExpandido extends StatelessWidget {
  final String texto;
  final VoidCallback accion;
  final Color? color;
  final Color? textoColor;
  const BotonExpandido(
      {super.key,
      required this.texto,
      required this.accion,
      this.color = fondo,
      this.textoColor = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
          child: BotonPequeno(
        texto: texto,
        accion: accion,
        color: color,
        textoColor: textoColor,
      ))
    ]);
  }
}

class BotonPequeno extends StatelessWidget {
  final String texto;
  final VoidCallback accion;
  final double? ancho;
  final Color? color;
  final Color? textoColor;
  const BotonPequeno(
      {super.key,
      required this.texto,
      required this.accion,
      this.ancho = double.maxFinite,
      this.color = fondo,
      this.textoColor = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Container(
        width: ancho,
        decoration:
            BoxDecoration(color: color, borderRadius: BorderRadius.circular(5)),
        child: OutlinedButton(
          onPressed: () {
            accion();
          },
          style: OutlinedButton.styleFrom(
              side: const BorderSide(width: 0, style: BorderStyle.none),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5)),
              padding: EdgeInsets.zero),
          child: Row(
            children: [
              Expanded(
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                    Text(texto,
                        style: TextStyle(color: textoColor, fontSize: 16)),
                  ])),
            ],
          ),
        ));
  }
}

class BotonTaller extends StatelessWidget {
  final String texto;
  final VoidCallback accion;
  final Color? color;
  final Color? textoColor;
  final IconData? icono;
  const BotonTaller(
      {super.key,
      required this.texto,
      required this.accion,
      this.color = Colors.white,
      this.textoColor = Colors.black87,
      this.icono = Icons.arrow_forward_ios});

  @override
  Widget build(BuildContext context) {
    return Container(
        width: double.maxFinite,
        decoration:
            BoxDecoration(color: color, borderRadius: BorderRadius.circular(5)),
        child: OutlinedButton(
          onPressed: () {
            accion();
          },
          style: OutlinedButton.styleFrom(
              side: const BorderSide(width: 0),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5)),
              padding: EdgeInsets.zero),
          child: Row(
            children: [
              Expanded(
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 35),
                      child: Text(texto,
                          style: Theme.of(context).textTheme.titleLarge),
                    )
                  ])),
              Padding(
                  padding: const EdgeInsets.all(15),
                  child: Icon(
                    icono,
                    size: 25,
                    color: Colors.black87,
                  ))
            ],
          ),
        ));
  }
}

List<DropdownMenuEntry> estrellas() {
  List<String> estrellas = [
    "0.0",
    "0.5",
    "1.0",
    "1.5",
    "2.0",
    "2.5",
    "3.0",
    "3.5",
    "4.0",
    "4.5",
    "5.0"
  ];

  List<DropdownMenuEntry> lista = [];

  for (var entry in estrellas) {
    lista.add(DropdownMenuEntry(
        value: entry,
        label: entry,
        labelWidget: Text(
          entry,
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        style: MenuItemButton.styleFrom(
            backgroundColor: fondo,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15)))));
  }

  return lista;
}

List<DropdownMenuEntry> departamentos() {
  List<String> departamentos = [
    "Ahuachapán",
    "Santa Ana",
    "Sonsonate",
    "Chalatenango",
    "Cuscatlán",
    "San Salvador",
    "La Libertad",
    "Cabañas",
    "La Paz",
    "San Vicente",
    "Morazán",
    "San Miguel",
    "Usulután",
    "La Unión"
  ];
  List<DropdownMenuEntry> lista = [];

  for (var entry in departamentos) {
    lista.add(DropdownMenuEntry(
        value: entry,
        label: entry,
        labelWidget: Text(
          entry,
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        style: MenuItemButton.styleFrom(
            backgroundColor: fondo,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15)))));
  }

  return lista;
}

double parsePuntuacion(double puntuacion) {
  double decimal = puntuacion - puntuacion.floor();

  if (decimal > 0.0 && decimal < 0.5) {
    decimal = 0.0;
  } else if (decimal > 0.5 && decimal < 1.0) {
    decimal = 0.5;
  }

  return puntuacion.floor() + decimal;
}
