//Como se me estaba haciendo muy largo el código del juego en navegación lo he separado a otro archivo

import 'dart:io';
import 'dart:math';
import '../entities/entities.dart';

abstract class JuegoTrivia {
  static bool _opcionInvalida(String opcion, int numero) {
    return (int.tryParse(opcion) ?? 0) > numero ||
        (int.tryParse(opcion) ?? 0) < 1;
  }

//Menú de inicio del juego
  static Future inicioJuego() async {
    stdout.writeln("¡Bienvenido al trivia!");
    String opcion;

    do {
      stdout.writeln(
        """Tendrás que adivinar el personaje Disney a través de una serie de pistas.
  ¿Listo?
  1. Sí
  2. No""",
      );
      opcion = stdin.readLineSync() ?? "Error";
      if (_opcionInvalida(opcion, 2)) {
        stdout.writeln("Opción no válida");
      }
    } while (_opcionInvalida(opcion, 2));

    switch (opcion) {
      case "1":
        return "adivinaElPersonaje";
      case "2":
        return "home";
      default:
        return "principal";
    }
  }

  static Future<String> adivinaElPersonaje() async {
    print("Genial, ¡empezamos!");
    Personaje? personaje;
    bool personajeValido = false;
    int intentos = 5;
    bool acierto = false;

    //Método para asegurarnos de que el personaje que va a buscar sea válido
    bool personajeRequisitos(Personaje? personaje) {
      if (personaje == null) {
        return false;
      }
      return personaje.peliculas != null &&
          personaje.peliculas!.isNotEmpty &&
          personaje.nombre != null &&
          personaje.nombre!.isNotEmpty;
    }

    //Bucle para que busque personajes hasta encontrar uno válido
    while (!personajeValido) {
      int idAleatorio = Random().nextInt(7000) + 1;
      personaje = await Personaje.obtenerPersonaje(idAleatorio.toString());

      if (personajeRequisitos(personaje!)) {
        personajeValido = true;
      }
    }
    stdout.write("""¡Hemos encontrado un personaje!
    Pista número 1: Aparece en ${personaje!.peliculas}""");

    do {
      stdout.writeln(""" ¿Quién crees que es? (Tienes $intentos intentos)""");
      String respuesta = stdin.readLineSync() ?? "Error";

      if (respuesta.toLowerCase() == personaje.nombre!.toLowerCase().trim()) {
        print("¡Has acertado! El personaje era ${personaje.nombre}");
        acierto = true;
      } else {
        intentos--;
        if (intentos > 0) {
          int pistaLetras = 5 - intentos;

          if (pistaLetras > personaje.nombre!.length) {
            pistaLetras = personaje.nombre!.length;
          }

          String pista = personaje.nombre!.substring(0, pistaLetras);
          stdout.writeln(
            "¡Incorrecto! El nombre del personaje empieza por: $pista",
          );
        }
      }
    } while (!acierto && intentos > 0);

    if (acierto) {
      stdout.writeln("""¡Felicidades, has ganado el trivia!
    ¿Quieres jugar otra vez?
    1. Sí
    2. No""");
      String opcion;
      do {
        opcion = stdin.readLineSync() ?? "Error";
        if (_opcionInvalida(opcion, 2)) {
          stdout.writeln("Opción no válida");
        }
      } while (_opcionInvalida(opcion, 2));
      switch (opcion) {
        case "1":
          return "adivinaElPersonaje";
        case "2":
          return "home";
        default:
          return "principal";
      }
    } else {
      stdout.writeln(
        "Lo siento, has perdido. El personaje era ${personaje.nombre}",
      );
      return "home";
    }
  }
}
