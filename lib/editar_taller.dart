import 'package:flutter/material.dart';
import 'package:master_workshop/clases/categorias.dart';
import 'package:master_workshop/login.dart';
import 'package:master_workshop/widgets.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditarTaller extends StatefulWidget {
  const EditarTaller({super.key});

  @override
  State<EditarTaller> createState() => _EditarTallerState();
}

class _EditarTallerState extends State<EditarTaller> {
  final DatabaseReference _aseguradoraRef =
      FirebaseDatabase.instance.ref('Aseguradoras');
  DatabaseReference _tallerRef = FirebaseDatabase.instance.ref('Talleres');
  final DatabaseReference _serviciosRef =
      FirebaseDatabase.instance.ref('Servicios');
  final TextEditingController _tallerController = TextEditingController();
  final TextEditingController _mailController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();
  final TextEditingController _ubicacionController = TextEditingController();
  final TextEditingController _departamentoController = TextEditingController();
  final TextEditingController _categoriaController = TextEditingController();
  final TextEditingController _servicioController = TextEditingController();
  Map<Map<String, String>, Widget> listaServicios = {};
  Map<String, String> listaAseguradoras = {};
  Map<Map<String, String>, Widget> mapaAseguradoras = {};
  Map<String, String> selectedAseguradora = {};
  String selectedDepartamento = "";
  final TextEditingController _valorMenu = TextEditingController();

  String idTaller = '0';

  @override
  void initState() {
    init();
    super.initState();
  }

  void init() async {
    SharedPreferences _pref = await SharedPreferences.getInstance();
    idTaller = _pref.getString('idTaller') ?? '0';
    _tallerRef = _tallerRef.child(idTaller);
    await _tallerRef.once().then((event) {
      _tallerController.text = event.snapshot.child('nombre').value.toString();
      _mailController.text = event.snapshot.child('correo').value.toString();
      _contrasenaController.text =
          event.snapshot.child('contraseña').value.toString();
      _descripcionController.text =
          event.snapshot.child('descripción').value.toString();
      _ubicacionController.text =
          event.snapshot.child('ubicación').value.toString();
      _departamentoController.text =
          event.snapshot.child('departamento').value.toString();
      selectedDepartamento =
          event.snapshot.child('departamento').value.toString();
    });
    mapaAseguradoras = await cargarAseguradoras();
    listaAseguradoras = await initAseguradoras();
    cargarServicios();
  }

  void editar() async {
    _tallerRef.update({
      'nombre': _tallerController.text,
      'correo': _mailController.text,
      'contraseña': _contrasenaController.text,
      'descripción': _descripcionController.text,
      'ubicación': _ubicacionController.text,
      'departamento': selectedDepartamento
    });
    List<String> serviciosBorrar = [];
    _serviciosRef.child(idTaller).once().then((event) {
      for (var item in event.snapshot.children) {
        for (int i = 0; i <= listaServicios.keys.length; i++) {
          if (i == listaServicios.keys.length) {
            if (item.child('nombre').value.toString() != idTaller) {
              serviciosBorrar.add(item.child('nombre').value.toString());
            }
            break;
          }
          if (listaServicios.keys.elementAt(i).keys.single ==
              item.child('nombre').value.toString()) {
            break;
          }
        }
      }
      for (var item in serviciosBorrar) {
        _serviciosRef.child("$idTaller/$item").remove();
      }
    });
    for (var item in listaServicios.keys) {
      _serviciosRef
          .child("$idTaller/${item.keys.single}")
          .set({"nombre": item.keys.single, "servicios": item.values.single});
    }
    _tallerRef.child("aseguradoras").set({});
    for (var item in mapaAseguradoras.keys) {
      _tallerRef
          .child("aseguradoras")
          .update({item.keys.single: item.keys.single});
    }
  }

  List<DropdownMenuEntry> menuAseguradoras() {
    Map<String, String> aseguradoras = listaAseguradoras;
    List<DropdownMenuEntry> lista = [];
    mapaAseguradoras.forEach((key, value) {
      aseguradoras.removeWhere((keyA, valueA) => keyA == key.keys.single);
    });
    aseguradoras.forEach((key, value) {
      lista.add(DropdownMenuEntry(
          value: {key: value},
          label: value,
          labelWidget: Text(
            value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
          style: MenuItemButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor)));
    });
    return lista;
  }

  Future<Map<String, String>> initAseguradoras() async {
    Map<String, String> aseguradoras = {};
    await _aseguradoraRef.once().then((event) {
      for (var entry in event.snapshot.children) {
        aseguradoras.putIfAbsent(entry.child('idAseguradora').value.toString(),
            () => entry.child('nombre').value.toString());
      }
    });
    return aseguradoras;
  }

  Future<Map<Map<String, String>, Widget>> cargarAseguradoras() async {
    List<String> idAseguradoras = [];
    await _tallerRef.child('aseguradoras').once().then((event) {
      for (var entry in event.snapshot.children) {
        idAseguradoras.add(entry.value.toString());
      }
    });
    Map<Map<String, String>, Widget> aseguradoras = {};
    for (int i = 0; i < idAseguradoras.length; i++) {
      await FirebaseDatabase.instance
          .ref('Aseguradoras/${idAseguradoras[i]}')
          .once()
          .then((event) {
        aseguradoras.putIfAbsent(
            {
              event.snapshot.child('idAseguradora').value.toString():
                  event.snapshot.child('nombre').value.toString()
            },
            () => Aseguradora(event.snapshot.child('nombre').value.toString(),
                event.snapshot.child('idAseguradora').value.toString()));
      });
    }
    return aseguradoras;
  }

  List<Widget> extraerAseguradoras() {
    List<Widget> aseguradoras = [];
    mapaAseguradoras.forEach((key, value) {
      aseguradoras.add(value);
    });
    return aseguradoras;
  }

  Widget Aseguradora(String nombre, String idAseguradora) {
    return Row(
      children: [
        Expanded(
            child: Container(
                height: 40,
                decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.only(left: 15, top: 6),
                  child: Text(nombre,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ))),
        const SizedBox(width: 10),
        Container(
          width: 40,
          decoration:
              const ShapeDecoration(shape: CircleBorder(), color: Colors.red),
          child: IconButton(
            onPressed: () {
              setState(() {
                mapaAseguradoras.removeWhere(
                    (key, value) => key.keys.single == idAseguradora);
                listaAseguradoras.putIfAbsent(idAseguradora, () => nombre);
              });
            },
            icon: const Icon(Icons.delete),
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  void cargarServicios() async {
    List<Categoria> lista = [];
    await _serviciosRef.child(idTaller).once().then((event) {
      for (int i = 0; i < (event.snapshot.value as Map).length; i++) {
        var entry = event.snapshot.children.elementAt(i);
        if (entry.value == idTaller) continue;
        lista.add(Categoria.fromJson(entry.value as Map<Object?, Object?>));
      }
    });
    for (int i = 0; i < lista.length; i++) {
      Categoria entry = lista[i];
      setState(() {
        listaServicios.putIfAbsent({entry.nombre: entry.servicios},
            () => Servicio(entry.nombre, entry.servicios));
      });
    }
  }

  Widget Servicio(String nombre, String servicios) {
    TextEditingController _editCategoria =
        TextEditingController.fromValue(TextEditingValue(text: nombre));
    TextEditingController _editServicios =
        TextEditingController.fromValue(TextEditingValue(text: servicios));
    return Row(
      children: [
        Expanded(
            child: Column(
          children: [
            Container(
                height: 40,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.only(left: 15, top: 6),
                  child: TextField(
                    cursorColor: Colors.white,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                    controller: _editCategoria,
                    decoration: const InputDecoration(
                        hintText: "Nombre de categoría",
                        hintStyle: TextStyle(color: Colors.white)),
                    onEditingComplete: () {
                      String quitar = "";
                      setState(() {
                        listaServicios.forEach((key, value) {
                          if (key.keys.single == nombre) {
                            quitar = nombre;
                          }
                        });
                        listaServicios.removeWhere(
                            (key, value) => key.keys.single == quitar);
                        listaServicios.putIfAbsent(
                            {_editCategoria.text: _editServicios.text},
                            () => Servicio(
                                _editCategoria.text, _editServicios.text));
                      });
                    },
                  ),
                )),
            Container(
                height: 40,
                width: double.infinity,
                decoration:
                    BoxDecoration(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.only(left: 15, top: 6),
                  child: TextField(
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    controller: _editServicios,
                    decoration: const InputDecoration(
                        hintText: "Separe ítems con comas"),
                    onEditingComplete: () {
                      String quitar = "";
                      setState(() {
                        listaServicios.forEach((key, value) {
                          if (key.keys.single == nombre) {
                            quitar = nombre;
                          }
                        });
                        listaServicios.removeWhere(
                            (key, value) => key.keys.single == quitar);
                        listaServicios.putIfAbsent(
                            {_editCategoria.text: _editServicios.text},
                            () => Servicio(
                                _editCategoria.text, _editServicios.text));
                      });
                    },
                  ),
                )),
            const SizedBox(height: 15),
          ],
        )),
        const SizedBox(
          width: 5,
        ),
        Container(
          width: 40,
          decoration: ShapeDecoration(
              shape: const CircleBorder(),
              color: Theme.of(context).primaryColor),
          child: IconButton(
            onPressed: () {
              String quitar = "";
              setState(() {
                listaServicios.forEach((key, value) {
                  if (key.keys.single == nombre) {
                    quitar = nombre;
                  }
                });
                listaServicios
                    .removeWhere((key, value) => key.keys.single == quitar);
                listaServicios.putIfAbsent(
                    {_editCategoria.text: _editServicios.text},
                    () => Servicio(_editCategoria.text, _editServicios.text));
              });
            },
            icon: const Icon(Icons.edit),
            color: Colors.white,
          ),
        ),
        const SizedBox(
          width: 5,
        ),
        Container(
          width: 40,
          decoration:
              const ShapeDecoration(shape: CircleBorder(), color: Colors.red),
          child: IconButton(
            onPressed: () async {
              setState(() {
                listaServicios
                    .removeWhere((key, value) => key.keys.single == nombre);
              });
            },
            icon: const Icon(Icons.delete),
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.primary,
        appBar: const BarraSuperior(
          icono: Icons.edit,
          titulo: "Editar datos del taller",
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
                          "Nombre de taller:",
                          style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold),
                        )
                      ]),
                      TextField(
                        controller: _tallerController,
                        decoration: const InputDecoration(
                          hintText: 'Nombre de taller',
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
                      const SizedBox(height: 30),
                      const Row(children: [
                        Text(
                          "Descripción:",
                          style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold),
                        )
                      ]),
                      TextField(
                        controller: _descripcionController,
                        decoration: const InputDecoration(
                          hintText: 'Ingrese la descripción del taller',
                        ),
                        maxLines: 10,
                      ),
                      const SizedBox(height: 30),
                      const Row(children: [
                        Text(
                          "Ubicación:",
                          style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold),
                        )
                      ]),
                      TextField(
                        controller: _ubicacionController,
                        decoration: const InputDecoration(
                          hintText: 'Ingrese el Plus Code (Google Maps)',
                        ),
                      ),
                      const SizedBox(height: 30),
                      Row(children: [
                        DropdownButtonHideUnderline(
                            child: Container(
                                width: 230,
                                decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor,
                                    borderRadius: BorderRadius.circular(15)),
                                child: DropdownMenu(
                                  menuHeight: 300,
                                  controller: _departamentoController,
                                  menuStyle: MenuStyle(backgroundColor:
                                      WidgetStateProperty.resolveWith((states) {
                                    return Theme.of(context).primaryColor;
                                  })),
                                  inputDecorationTheme: InputDecorationTheme(
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(15))),
                                  dropdownMenuEntries: departamentos(),
                                  width: 230,
                                  textStyle: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                  onSelected: (value) {
                                    setState(() {
                                      selectedDepartamento = value;
                                    });
                                  },
                                ))),
                      ]),
                      const SizedBox(height: 30),
                      const Row(children: [
                        Text(
                          "Aseguradoras:",
                          style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold),
                        )
                      ]),
                      const SizedBox(height: 10),
                      Row(children: [
                        DropdownButtonHideUnderline(
                            child: Container(
                                width: 230,
                                decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor,
                                    borderRadius: BorderRadius.circular(15)),
                                child: DropdownMenu(
                                  controller: _valorMenu,
                                  menuStyle: MenuStyle(backgroundColor:
                                      WidgetStateProperty.resolveWith((states) {
                                    return Theme.of(context).primaryColor;
                                  })),
                                  inputDecorationTheme: InputDecorationTheme(
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(15))),
                                  dropdownMenuEntries: menuAseguradoras(),
                                  width: 230,
                                  textStyle: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                  onSelected: (value) {
                                    setState(() {
                                      selectedAseguradora = value;
                                    });
                                  },
                                ))),
                        IconButton(
                            onPressed: () {
                              setState(() {
                                mapaAseguradoras.putIfAbsent(
                                    {
                                      selectedAseguradora.keys.single:
                                          selectedAseguradora.values.single
                                    },
                                    () => Aseguradora(
                                        selectedAseguradora.values.single,
                                        selectedAseguradora.keys.single));
                                _valorMenu.clear();
                                selectedAseguradora = {};
                              });
                            },
                            icon: const Icon(Icons.add))
                      ]),
                      Column(
                        children: extraerAseguradoras(),
                      ),
                      const SizedBox(height: 30),
                      const Row(children: [
                        Text(
                          "Servicios:",
                          style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold),
                        )
                      ]),
                      const SizedBox(height: 10),
                      Row(children: [
                        Column(
                          children: [
                            SizedBox(
                                width: 230,
                                child: TextField(
                                    cursorColor: Colors.white,
                                    controller: _categoriaController,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                    decoration: InputDecoration(
                                        filled: true,
                                        hintText: "Nombre de categoría",
                                        hintStyle: const TextStyle(
                                            color: Colors.white),
                                        fillColor:
                                            Theme.of(context).primaryColor,
                                        focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(15)),
                                        enabledBorder: UnderlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(15))))),
                            SizedBox(
                                width: 230,
                                child: TextField(
                                    controller: _servicioController,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                    decoration: InputDecoration(
                                        filled: true,
                                        hintText: "Separe ítems con comas",
                                        focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(15)),
                                        enabledBorder: UnderlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(15))))),
                          ],
                        ),
                        IconButton(
                            onPressed: () {
                              setState(() {
                                listaServicios.putIfAbsent(
                                    {
                                      _categoriaController.text:
                                          _servicioController.text
                                    },
                                    () => Servicio(_categoriaController.text,
                                        _servicioController.text));
                                _categoriaController.clear();
                                _servicioController.clear();
                              });
                            },
                            icon: const Icon(Icons.add)),
                      ]),
                      const SizedBox(height: 15),
                      Column(children: [
                        ListView.builder(
                            shrinkWrap: true,
                            itemCount: listaServicios.length,
                            itemBuilder: (BuildContext context, int index) {
                              Map<String, String> key =
                                  listaServicios.keys.elementAt(index);
                              return listaServicios[key];
                            })
                      ]),
                      const SizedBox(height: 40),
                      BotonPequeno(
                        texto: "Editar datos",
                        accion: () {
                          editar();
                        },
                        ancho: 150,
                      ),
                      const SizedBox(height: 50),
                      BotonPequeno(
                        texto: "Cerrar Sesión",
                        accion: () async {
                          SharedPreferences _pref =
                              await SharedPreferences.getInstance();
                          _pref.setString('idTaller', '0');
                          Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const Login()));
                        },
                        color: Colors.red,
                        ancho: 150,
                      ),
                    ])),
              )
            ],
          ),
        )))));
  }
}
