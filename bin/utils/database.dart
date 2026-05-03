import 'package:mysql1/mysql1.dart';

abstract class DataBase {
  static final String _host = "localhost"; //127.0.0.1
  static final int _port = 3306;
  static final String _user = "root";
  static final String _dbName = "disney_db";

  static Future<void> instalacion() async {
    ConnectionSettings settings = ConnectionSettings(
      host: _host,
      port: _port,
      user: _user,
    );

    MySqlConnection conn = await MySqlConnection.connect(settings);
    await conn.query("CREATE DATABASE IF NOT EXISTS $_dbName");
    await conn.query("USE $_dbName");
    await crearTablaUsers(conn);
    await crearTablaPersonajes(conn);
    await conn.close();
  }

  static Future<MySqlConnection> obtenerConexion() async {
    var settings = ConnectionSettings(
      host: _host,
      port: _port,
      user: _user,
      db: _dbName,
    );

    MySqlConnection conn = await MySqlConnection.connect(settings);
    return conn;
  }

  static Future<void> crearTablaUsers(MySqlConnection conn) async {
    await conn.query("""CREATE TABLE IF NOT EXISTS users(
    id INT PRIMARY KEY AUTO_INCREMENT, 
    nombre VARCHAR(20) NOT NULL, 
    nick VARCHAR(20) NOT NULL UNIQUE, 
    password VARCHAR(20) NOT NULL
    )""");
  }

  static Future<void> crearTablaPersonajes(MySqlConnection conn) async {
    await conn.query("""CREATE TABLE IF NOT EXISTS personajes(
    idpersonaje INT PRIMARY KEY AUTO_INCREMENT, 
    nombre VARCHAR(50) NOT NULL, 
    peliculas VARCHAR(100) NOT NULL, 
    series VARCHAR(100))""");
  }
}
