import 'dart:convert';
import '../utils/utils.dart';
import 'package:http/http.dart' as http;
import 'package:mysql1/mysql1.dart';

class Personaje extends ModelClass {
  int? idpersonaje;
  String? nombre;
  String? peliculas;
  String? series;

  @override
  String tableName = "personajes";
  @override
  Map? primaryKey() => {"idpersonaje": idpersonaje};
  @override
  Map campos() => {
    'idpersonaje': idpersonaje,
    'nombre': nombre,
    'peliculas': peliculas,
    'series': series,
  };
  Personaje({
    required this.idpersonaje,
    required this.nombre,
    required this.peliculas,
    this.series,
  });

  Personaje.fromApi(Map<String, dynamic> data) {
    idpersonaje = data['_id'] ?? -1;
    nombre = data['name'] ?? "Desconocido";
    List peliculasLista = data['films'] ?? [];
    List seriesLista = data['tvShows'] ?? [];
    peliculas = peliculasLista.join(", ");
    series = seriesLista.join(", ");
  }

  Personaje.fromDataBase(ResultRow row) {
    idpersonaje = row['idpersonaje'] ?? -1;
    nombre = row['nombre'] ?? "";
    peliculas = row['peliculas'] ?? "";
    series = row['series'] ?? "";
  }

  @override
  Personaje fromDataBase(ResultRow row) => Personaje.fromDataBase(row);

  static Future<Personaje?> obtenerPersonaje(String identificador) async {
    Uri url;

    //Como el identificador puede ser un string o un id, intentamos parsearlo
    int? idNumerico = int.tryParse(identificador);

    if (idNumerico != null) {
      //Si es un int, buscamos por id
      url = Uri.parse("https://api.disneyapi.dev/character/$identificador");
    } else {
      //Si no es un int, buscamos por nombre
      url = Uri.parse(
        "https://api.disneyapi.dev/character?name=$identificador",
      );
    }
    var response = await http.get(url);

    if (response.statusCode == 200) {
      var json = jsonDecode(response.body);
      var data = json['data'];

      if (data == null) {
        print("No se encontró ningún personaje con ese identificador");
        return null;
      }

      /*Nos aseguramos de que la respuesta de la api no venga vacía 
y en caso de que tenga varios resultados solo cogemos el primero de la lista*/
      if (data is List) {
        if (data.isEmpty) return null;
        return Personaje.fromApi(data[0]);
      } else {
        return Personaje.fromApi(data);
      }
    }
    return null;
  }

  @override
  Future<List<Personaje>> all() async {
    MySqlConnection conn = await DataBase.obtenerConexion();
    var registros = await conn.query("SELECT * FROM personaje");

    List<Personaje> listado = [];
    for (ResultRow registro in registros) {
      Personaje personaje = Personaje.fromDataBase(registro);
      listado.add(personaje);
    }

    return listado;
  }
}
