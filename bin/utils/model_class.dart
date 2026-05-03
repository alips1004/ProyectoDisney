import 'package:mysql1/mysql1.dart';
import '../utils/utils.dart';

abstract class ModelClass {
  abstract String tableName;
  //abstract String primaryKey;

  dynamic fromDataBase(ResultRow row);
  Map campos();
  primaryKey();

  Future<List> all() async {
    MySqlConnection? conn;
    List listado = [];
    try {
      conn = await DataBase.obtenerConexion();
      var registros = await conn.query("SELECT * FROM $tableName");
      List listado = [];
      for (ResultRow registro in registros) {
        listado.add(fromDataBase(registro));
      }
      return listado;
    } catch (error) {
      print(error);
      return listado;
    } finally {
      if (conn != null) {
        // conn?.close();
        conn.close(); //
      } //
    }
  }

  Future get(int id) async {
    MySqlConnection? conn;
    try {
      conn = await DataBase.obtenerConexion();
      var registro = await conn.query(
        "SELECT * FROM $tableName WHERE ${primaryKey().keys.first} = ?",
        [id],
      );
      return fromDataBase(registro.first);
    } catch (error) {
      print(error);
      return null;
    } finally {
      conn?.close();
    }
  }

//Método para guardar el personaje en la bbdd
  Future<void> save() async {
    try {
      if (await exists()) {
        print("El personaje ya está en la base de datos");
      } else {
        await insert();
        print("Personaje guardado correctamente");
      }
    } catch (error) {
      print("Error al guardar: $error");
    }
  }
//Método para comprobar si el personaje existe en la bbdd
  Future<bool> exists() async {
    MySqlConnection conn = await DataBase.obtenerConexion();
    var respuesta = await conn.query(
      "SELECT * FROM $tableName WHERE ${primaryKey().keys.first} = ?",
      [primaryKey().values.first],
    );
    return respuesta.isNotEmpty;
  }

//Método para insertar el personaje en la bbdd
  Future<bool> insert() async {
    MySqlConnection conn = await DataBase.obtenerConexion();
    String listaCampos = campos().keys.join(",");
    List valores = campos().values.toList();
    String interrogantes = valores.map((e) => "?").join(",");
    await conn.query(
      'INSERT INTO $tableName ($listaCampos) VALUES ($interrogantes)',
      valores,
    );
    await conn.close();
    return true;
  }
}
