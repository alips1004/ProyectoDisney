import 'package:test/test.dart';
import '../bin/entities/usuario.dart';

void main() {
  group("Pruebas de ModelClass", () {
    group("Pruebas del metodo get", () {
      test("Devuelve un usuario", () async {
        //Me aseguro de que la bbdd es accesible
        //Me aseguro de conocer un id existente
        Usuario usuario = await Usuario.nulo().get(1);
        expect(usuario, isA<Usuario>());
        expect(usuario.id, equals(1));
        expect(usuario.nombre, equals("Ali"));
        expect(usuario.nick, equals("ali"));
        expect(usuario.password, equals("123456"));
      });
      test("Devuelve null si no hay usuario", () async {
        Usuario? usuario = await Usuario.nulo().get(-1);
        expect(usuario, isNull);
      });
    });
  });
  group("Pruebas del metodo exists", () {
    test("Devuelve true si el registro existe", () async {
      Usuario usuario = await Usuario.nulo().get(1);
      expect(await usuario.exists(), isTrue);
    });
    test("Devuelve false si no existe", () async {
      Usuario usuario = Usuario(-1, "", "", "");
      expect(await usuario.exists(), isFalse);
    });
  });
}
