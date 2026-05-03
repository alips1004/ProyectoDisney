import 'utils/utils.dart';

void main() async {
  await DataBase.instalacion();
  String menu = Navegacion.inicio;
  while (true) {
    switch (menu) {
      case "principal":
        menu = Navegacion.principal();
        break;
      case "registro":
        menu = await Navegacion.registro();
        break;
      case "login":
        menu = await Navegacion.login();
        break;
      case "home":
        menu = Navegacion.home();
        break;
      case "buscar":
        menu = await Navegacion.buscar();
        break;
      case "inicioJuego":
        menu = await JuegoTrivia.inicioJuego();
        break;
      case "adivinaElPersonaje":
        menu = await JuegoTrivia.adivinaElPersonaje();
        break;
    }
    if (menu == "salir") {
      print("Hasta luego mari");
      break;
    }
  }
}
