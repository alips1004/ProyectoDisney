import 'dart:io';
import '../entities/entities.dart';
import 'utils.dart';

abstract class Navegacion {
  static String inicio = "principal";

  static String principal() {
    String opcion;
    do {
      stdout.writeln("""Elige una opción:
    1. Iniciar sesión
    2. Registrarse
    3. Salir""");
      opcion = stdin.readLineSync() ?? "Error";
      if (_opcionInvalida(opcion, 3)) {
        stdout.writeln("Opción no válida");
      }
    } while (_opcionInvalida(opcion, 3));
    if (opcion == "1") {
      return "login";
    } else if (opcion == "2") {
      return "registro";
    } else {
      return "salir";
    }
  }

  static Future<String> registro() async {
    String nombre;
    String nick;
    String password;
    Map<String, String> datos = {};
    do {
      stdout.writeln("""Registro:
  Introduce tu nombre""");
      nombre = stdin.readLineSync() ?? "Error";
      stdout.writeln("Introduce tu nick");
      nick = stdin.readLineSync() ?? "Error";
      stdout.writeln("Introduce tu contraseña");
      password = stdin.readLineSync() ?? "Error";
      if (nombre.isEmpty || nick.isEmpty || password.isEmpty) {
        stdout.writeln("Ningún campo puede estar vacío");
      }
      if (password.length < 6) {
        stdout.writeln("La contraseña no puede tener menos de 6 caracteres");
      }
    } while (nombre.isEmpty ||
        nick.isEmpty ||
        password.isEmpty ||
        password.length < 6);

    datos = {"nombre": nombre, "nick": nick, "password": password};
    bool registrado = await Usuario.registro(datos);
    if (registrado) {
      print("Te has registrado correctamente");
      return "principal";
    } else {
      print("El usuario ya existe, vuelve a intentarlo");
      return "registro";
    }
  }

  static Future<String> login() async {
    String nick;
    String password;
    do {
      stdout.writeln("""Login:
  Introduce tu nick""");
      nick = stdin.readLineSync() ?? "Error";
      stdout.writeln("Introduce tu contraseña");
      password = stdin.readLineSync() ?? "Error";
      if (nick.isEmpty || password.isEmpty) {
        stdout.writeln("Ningún campo puede estar vacío");
      }
      if (password.length < 6) {
        stdout.writeln("La contraseña no puede tener menos de 6 caracteres");
      }
    } while (nick.isEmpty || password.isEmpty || password.length < 6);

    bool logeado = await Sesion.login(nick, password);
    if (logeado) {
      print("Bienvenido ${Sesion.usuario!.nombre}");
      return "home";
    } else {
      print("Tu nick o contraseña son incorrectos, chao");
      return "principal";
    }
  }

  static String home() {
    String opcion;
    do {
      stdout.writeln("""Elige una opción:
    1. Buscar personaje
    2. Quiz personaje
    3. Salir""");
      opcion = stdin.readLineSync() ?? "Error";
      if (_opcionInvalida(opcion, 3)) {
        stdout.writeln("Opción no válida");
      }
    } while (_opcionInvalida(opcion, 3));

    switch (opcion) {
      case "1":
        return "buscar";
      case "2":
        return "inicioJuego";
      case "3":
        return "salir";
      default:
        return "principal";
    }
  }

  static Future<String> buscar() async {
    //PEDIMOS AL USER EL NOMBRE O ID DEL PERSONAJE QUE QUIERE
    print("Escribe el nombre o el id del personaje que quieres buscar");
    String respuesta = stdin.readLineSync() ?? "Error";
    Personaje? personaje = await Personaje.obtenerPersonaje(respuesta);
    if (personaje == null) {
      print("Error algo ha ido mal al obtener el personaje");
      return "buscar";
    }

    //IMPRIMIMOS LA INFO DEL PERSONAJE ENCONTRADO
    print("""¡Has encontrado un personaje!
    Nombre: ${personaje.nombre}
    Películas en las que aparece: ${personaje.peliculas} 
    Series en las que aparece: ${personaje.series}
    """);
    if (personaje.peliculas!.isEmpty && personaje.series!.isEmpty) {
      print("Este personaje no tiene películas ni series conocidas");
    }
    stdout.writeln("""¿Quieres guardarlo en favoritos? (s/n)""");
    String favorito = stdin.readLineSync() ?? "Error";
    if (favorito == "s") {
      print("Guardando en la base de datos...");
      await personaje.save();
    } else {
      print("De acuerdo, no se guardará el personaje");
    }

    String opcion;
    do {
      stdout.writeln("""¿Quieres salir o buscar otro personaje?:
    1. Buscar personaje
    2. Salir""");
      opcion = stdin.readLineSync() ?? "Error";
      if (_opcionInvalida(opcion, 2)) {
        stdout.writeln("Opción no válida");
      }
    } while (_opcionInvalida(opcion, 2));

    switch (opcion) {
      case "1":
        return "buscar";
      case "2":
        return "home";
      default:
        return "principal";
    }
  }

  static bool _opcionInvalida(String opcion, int numero) {
    return (int.tryParse(opcion) ?? 0) > numero ||
        (int.tryParse(opcion) ?? 0) < 1;
  }
}
