import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:master_workshop/editar_usuario.dart';
import 'package:master_workshop/info_taller.dart';
import 'package:master_workshop/login.dart';
import 'package:master_workshop/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Lista extends StatefulWidget {
  const Lista({super.key});

  @override
  State<Lista> createState() => _ListaState();
}

class _ListaState extends State<Lista> {
  bool test = false;
  String nombre = '';
  String correo = '';
  final DatabaseReference _talleresRef =
      FirebaseDatabase.instance.ref('Talleres');
  final DatabaseReference _aseguradorasRef =
      FirebaseDatabase.instance.ref('Aseguradoras');
  String idUsuario = '0';
  final TextEditingController _buscarController = TextEditingController();
  final TextEditingController _departamentoController = TextEditingController();
  final TextEditingController _aseguradoraController = TextEditingController();
  final TextEditingController _estrellaMinController = TextEditingController();
  final TextEditingController _estrellaMaxController = TextEditingController();
  String selectedDepartamento = "";
  String selectedAseguradora = "";
  String selectedEstrellaMin = "0.0";
  String selectedEstrellaMax = "5.0";
  List<DropdownMenuEntry> aseguradoras = [];
  Map<String, String> talleres = {};

  @override
  void initState() {
    init();
    super.initState();
  }

  void init() async {
    SharedPreferences _pref = await SharedPreferences.getInstance();
    idUsuario = _pref.getString('idUsuario') ?? '0';
    DatabaseReference _usuarioRef =
        FirebaseDatabase.instance.ref('Usuarios/$idUsuario');
    await _usuarioRef.once().then((event) {
      setState(() {
        nombre = event.snapshot.child('nombre').value.toString();
        correo = event.snapshot.child('correo').value.toString();
      });
    });
    aseguradoras = await initAseguradoras();
    _estrellaMinController.text = "0.0";
    _estrellaMaxController.text = "5.0";
    talleres = await initTalleres();
    filtrar();
  }

  Future<Map<String, String>> initTalleres() async {
    Map<String, String> lista = {};
    await _talleresRef.once().then((event) {
      for (var entry in event.snapshot.children) {
        lista.putIfAbsent(entry.child('idTaller').value.toString(),
            () => entry.child('nombre').value.toString());
      }
    });

    return lista;
  }

  Future<List<DropdownMenuEntry>> initAseguradoras() async {
    Map<String, String> aseguradoras = {};
    List<DropdownMenuEntry> lista = [];
    await _aseguradorasRef.once().then((event) {
      for (var entry in event.snapshot.children) {
        aseguradoras.putIfAbsent(entry.child('idAseguradora').value.toString(),
            () => entry.child('nombre').value.toString());
      }
    });
    aseguradoras.forEach((key, value) {
      lista.add(DropdownMenuEntry(
          value: key,
          label: value,
          labelWidget: Text(
            value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
          style: MenuItemButton.styleFrom(
              backgroundColor: fondo,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)))));
    });

    return lista;
  }

  void filtrar() async {
    Map<String, String> busqueda = {};
    Map<String, String> departamentos = {};
    Map<String, String> aseguradoras = {};
    Map<String, String> estrellas = {};
    Map<String, String> lista = await initTalleres();
    Map<String, String> quitar = {};

    if (_buscarController.text != "") {
      await _talleresRef.orderByChild('nombre').once().then((event) {
        for (var entry in event.snapshot.children) {
          String nombre = entry.child('nombre').value.toString().toLowerCase();
          if (nombre.contains(_buscarController.text.toLowerCase())) {
            busqueda.putIfAbsent(entry.child('idTaller').value.toString(),
                () => entry.child('nombre').value.toString());
          }
        }
      });
    }

    if (_departamentoController.text != "") {
      await _talleresRef
          .orderByChild('departamento')
          .equalTo(_departamentoController.text)
          .once()
          .then((event) {
        for (var entry in event.snapshot.children) {
          departamentos.putIfAbsent(entry.child('idTaller').value.toString(),
              () => entry.child('nombre').value.toString());
        }
      });
    }

    if (_aseguradoraController.text != "") {
      await _talleresRef
          .orderByChild('aseguradoras/${_aseguradoraController.text}')
          .once()
          .then((event) {
        for (var entry in event.snapshot.children) {
          aseguradoras.putIfAbsent(entry.child('idTaller').value.toString(),
              () => entry.child('nombre').value.toString());
        }
      });
    }

    await _talleresRef
        .orderByChild('puntuación')
        .startAt(double.parse(_estrellaMinController.text))
        .endAt(double.parse(_estrellaMaxController.text))
        .once()
        .then((event) {
      for (var entry in event.snapshot.children) {
        estrellas.putIfAbsent(entry.child('idTaller').value.toString(),
            () => entry.child('nombre').value.toString());
      }
    });

    lista.forEach((key, value) {
      if (_buscarController.text != "" && !busqueda.containsKey(key)) {
        quitar.putIfAbsent(key, () => value);
      } else if (_departamentoController.text != "" &&
          !departamentos.containsKey(key)) {
        quitar.putIfAbsent(key, () => value);
      } else if (_aseguradoraController.text != "" &&
          !aseguradoras.containsKey(key)) {
        quitar.putIfAbsent(key, () => value);
      } else if (!estrellas.containsKey(key)) {
        quitar.putIfAbsent(key, () => value);
      }
    });

    quitar.forEach((key, value) {
      if (lista.containsKey(key)) {
        lista.remove(key);
      }
    });

    setState(() {
      talleres = lista;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.primary,
        appBar: AppBar(
            automaticallyImplyLeading: false,
            toolbarHeight: 150,
            backgroundColor: Theme.of(context).colorScheme.primary,
            title: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(children: [
                  Row(children: [
                    Builder(
                        builder: (context) => GestureDetector(
                              onTap: () {
                                Scaffold.of(context).openDrawer();
                              },
                              child: const Icon(Icons.menu),
                            )),
                    const SizedBox(width: 15),
                    Expanded(
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                          Expanded(
                              child: TextField(
                            controller: _buscarController,
                            decoration: const InputDecoration(
                                hintText: "Buscar Talleres"),
                            onSubmitted: (value) {
                              filtrar();
                            },
                          )),
                        ])),
                    const Row(
                      children: [
                        SizedBox(width: 10),
                        Icon(Icons.search, size: 25),
                        Padding(padding: EdgeInsets.only(right: 10)),
                      ],
                    ),
                  ]),
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: BotonPequeno(
                              texto: "Filtros",
                              accion: () {
                                setState(() {
                                  showModalBottomSheet(
                                      isScrollControlled: true,
                                      context: context,
                                      builder: (BuildContext context) {
                                        return SizedBox(
                                            height: 600,
                                            child: Center(
                                              child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(50),
                                                  child: Column(
                                                    children: [
                                                      const TextoExpandido(
                                                        texto: "Departamento:",
                                                      ),
                                                      const SizedBox(
                                                        height: 10,
                                                      ),
                                                      DropdownButtonHideUnderline(
                                                          child: Container(
                                                              width: 330,
                                                              decoration: BoxDecoration(
                                                                  color: Theme.of(
                                                                          context)
                                                                      .primaryColor,
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              15)),
                                                              child:
                                                                  DropdownMenu(
                                                                menuHeight: 300,
                                                                controller:
                                                                    _departamentoController,
                                                                menuStyle:
                                                                    MenuStyle(
                                                                  backgroundColor:
                                                                      WidgetStateProperty
                                                                          .resolveWith(
                                                                              (states) {
                                                                    return Theme.of(
                                                                            context)
                                                                        .primaryColor;
                                                                  }),
                                                                ),
                                                                inputDecorationTheme:
                                                                    InputDecorationTheme(
                                                                        border: OutlineInputBorder(
                                                                            borderRadius:
                                                                                BorderRadius.circular(15))),
                                                                dropdownMenuEntries:
                                                                    departamentos(),
                                                                width: 330,
                                                                textStyle: const TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold),
                                                                onSelected:
                                                                    (value) {
                                                                  setState(() {
                                                                    selectedDepartamento =
                                                                        value;
                                                                  });
                                                                },
                                                              ))),
                                                      const SizedBox(
                                                          height: 25),
                                                      const TextoExpandido(
                                                          texto:
                                                              "Aseguradora:"),
                                                      const SizedBox(
                                                        height: 10,
                                                      ),
                                                      DropdownButtonHideUnderline(
                                                          child: Container(
                                                              width: 330,
                                                              decoration: BoxDecoration(
                                                                  color: Theme.of(
                                                                          context)
                                                                      .primaryColor,
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              15)),
                                                              child:
                                                                  DropdownMenu(
                                                                menuHeight: 300,
                                                                controller:
                                                                    _aseguradoraController,
                                                                menuStyle:
                                                                    MenuStyle(
                                                                  backgroundColor:
                                                                      WidgetStateProperty
                                                                          .resolveWith(
                                                                              (states) {
                                                                    return Theme.of(
                                                                            context)
                                                                        .primaryColor;
                                                                  }),
                                                                ),
                                                                inputDecorationTheme:
                                                                    InputDecorationTheme(
                                                                        border: OutlineInputBorder(
                                                                            borderRadius:
                                                                                BorderRadius.circular(15))),
                                                                dropdownMenuEntries:
                                                                    aseguradoras,
                                                                width: 330,
                                                                textStyle: const TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold),
                                                                onSelected:
                                                                    (value) {
                                                                  setState(() {
                                                                    selectedAseguradora =
                                                                        value;
                                                                  });
                                                                },
                                                              ))),
                                                      const SizedBox(
                                                        height: 25,
                                                      ),
                                                      const TextoExpandido(
                                                          texto: "Estrellas:"),
                                                      const SizedBox(
                                                        height: 10,
                                                      ),
                                                      Row(
                                                        children: [
                                                          DropdownButtonHideUnderline(
                                                              child: Container(
                                                                  width: 150,
                                                                  decoration: BoxDecoration(
                                                                      color: Theme.of(
                                                                              context)
                                                                          .primaryColor,
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              15)),
                                                                  child:
                                                                      DropdownMenu(
                                                                    menuHeight:
                                                                        300,
                                                                    controller:
                                                                        _estrellaMinController,
                                                                    menuStyle:
                                                                        MenuStyle(
                                                                      backgroundColor:
                                                                          WidgetStateProperty.resolveWith(
                                                                              (states) {
                                                                        return Theme.of(context)
                                                                            .primaryColor;
                                                                      }),
                                                                    ),
                                                                    inputDecorationTheme:
                                                                        InputDecorationTheme(
                                                                            border:
                                                                                OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                                                                    dropdownMenuEntries:
                                                                        estrellas(),
                                                                    width: 330,
                                                                    textStyle: const TextStyle(
                                                                        color: Colors
                                                                            .white,
                                                                        fontWeight:
                                                                            FontWeight.bold),
                                                                    onSelected:
                                                                        (value) {
                                                                      setState(
                                                                          () {
                                                                        selectedEstrellaMin =
                                                                            value;
                                                                      });
                                                                    },
                                                                  ))),
                                                          const Padding(
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          10),
                                                              child: Text(
                                                                "a",
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .black87),
                                                              )),
                                                          DropdownButtonHideUnderline(
                                                              child: Container(
                                                                  width: 150,
                                                                  decoration: BoxDecoration(
                                                                      color: Theme.of(
                                                                              context)
                                                                          .primaryColor,
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              15)),
                                                                  child:
                                                                      DropdownMenu(
                                                                    menuHeight:
                                                                        300,
                                                                    controller:
                                                                        _estrellaMaxController,
                                                                    menuStyle:
                                                                        MenuStyle(
                                                                      backgroundColor:
                                                                          WidgetStateProperty.resolveWith(
                                                                              (states) {
                                                                        return Theme.of(context)
                                                                            .primaryColor;
                                                                      }),
                                                                    ),
                                                                    inputDecorationTheme:
                                                                        InputDecorationTheme(
                                                                            border:
                                                                                OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                                                                    dropdownMenuEntries:
                                                                        estrellas(),
                                                                    width: 330,
                                                                    textStyle: const TextStyle(
                                                                        color: Colors
                                                                            .white,
                                                                        fontWeight:
                                                                            FontWeight.bold),
                                                                    onSelected:
                                                                        (value) {
                                                                      setState(
                                                                          () {
                                                                        selectedEstrellaMax =
                                                                            value;
                                                                      });
                                                                    },
                                                                  ))),
                                                        ],
                                                      ),
                                                      const SizedBox(
                                                        height: 50,
                                                      ),
                                                      BotonExpandido(
                                                          texto: "Aplicar",
                                                          accion: () {
                                                            filtrar();
                                                            Navigator.pop(
                                                                context);
                                                          }),
                                                      const SizedBox(
                                                        height: 25,
                                                      ),
                                                      BotonExpandido(
                                                          texto: "Limpiar",
                                                          color: Colors.red,
                                                          accion: () async {
                                                            selectedDepartamento =
                                                                "";
                                                            _departamentoController
                                                                .clear();
                                                            selectedAseguradora =
                                                                "";
                                                            _aseguradoraController
                                                                .clear();
                                                            _estrellaMinController
                                                                .text = "0.0";
                                                            selectedEstrellaMin =
                                                                "0.0";
                                                            _estrellaMaxController
                                                                .text = "5.0";
                                                            selectedEstrellaMax =
                                                                "5.0";
                                                            var update =
                                                                await initTalleres();
                                                            setState(() {
                                                              talleres = update;
                                                            });
                                                            Navigator.pop(
                                                                context);
                                                          })
                                                    ],
                                                  )),
                                            ));
                                      });
                                });
                              }))
                    ],
                  ),
                ]),
              ),
            )),
        drawer: MenuLateral(
          nombre: nombre,
          correo: correo,
          idUsuario: idUsuario,
        ),
        body: Padding(
            padding: const EdgeInsets.all(50),
            child: AnimatedList(
              key: Key(talleres.toString()),
              initialItemCount: talleres.length,
              itemBuilder: (context, index, animation) {
                final items = talleres;
                return Column(
                  children: [
                    TallerCard(
                        logo: Icons.garage_rounded,
                        nombre: items.values.elementAt(index),
                        idTaller: items.keys.elementAt(index)),
                    const SizedBox(height: 15)
                  ],
                );
              },
              shrinkWrap: true,
            )));
  }
}

class TallerCard extends StatelessWidget {
  final IconData logo;
  final String nombre;
  final String idTaller;
  const TallerCard(
      {super.key,
      required this.logo,
      required this.nombre,
      required this.idTaller});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(5)),
      child: OutlinedButton(
          onPressed: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => InfoTaller(idTaller: idTaller)));
          },
          style: OutlinedButton.styleFrom(
              side: const BorderSide(width: 0, style: BorderStyle.none),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5)),
              padding: EdgeInsets.zero),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  logo,
                  size: 35,
                ),
                const SizedBox(width: 10.0),
                Padding(
                    padding: const EdgeInsets.all(5),
                    child: Expanded(
                        child: Row(
                      children: [
                        Text(
                          nombre,
                          style: const TextStyle(
                              color: Colors.black87, fontSize: 16),
                        ),
                      ],
                    )))
              ],
            ),
          )),
    );
  }
}

class MenuLateral extends StatelessWidget {
  final String nombre;
  final String correo;
  final String idUsuario;
  const MenuLateral(
      {super.key,
      required this.nombre,
      required this.correo,
      required this.idUsuario});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(children: [
            const SizedBox(
              height: 50,
            ),
            const CircleAvatar(
              radius: 100,
              foregroundImage: NetworkImage(
                "https://cdn.vectorstock.com/i/500p/08/19/gray-photo-placeholder-icon-design-ui-vector-35850819.jpg",
              ),
            ),
            const SizedBox(
              height: 35,
            ),
            Row(children: [
              Text(
                nombre,
                style: const TextStyle(color: Colors.black87, fontSize: 22),
              ),
            ]),
            const SizedBox(
              height: 15,
            ),
            Row(children: [
              Text(
                correo,
                style: const TextStyle(color: Colors.black87, fontSize: 16),
              ),
            ]),
            const SizedBox(
              height: 50,
            ),
            BotonPequeno(
              texto: "Editar datos",
              accion: () {
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            EditarUsuario(idUsuario: idUsuario)));
              },
              ancho: 150,
            ),
            const SizedBox(
              height: 100,
            ),
            BotonPequeno(
              texto: "Cerrar Sesión",
              accion: () async {
                SharedPreferences _pref = await SharedPreferences.getInstance();
                _pref.setString('idUsuario', '0');
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (context) => const Login()));
              },
              color: Colors.red,
              ancho: 150,
            )
          ])),
    );
  }
}
