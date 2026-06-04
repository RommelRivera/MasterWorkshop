class Categoria {
  late String nombre;
  late String servicios;

  Categoria(this.nombre, this.servicios);

  Categoria.fromJson(Map<Object?, Object?> json) {
    nombre = json['nombre'].toString();
    servicios = json['servicios'].toString();
  }
}
