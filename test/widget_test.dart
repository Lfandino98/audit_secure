import 'package:flutter_test/flutter_test.dart';
import 'package:audit_secure/main.dart';

void main() {
  test('Normaliza texto para búsqueda', () {
    expect(norm('Autenticación'), 'autenticacion');
  });
  test('Índice de palabras clave', () {
    expect(keywords.length, 45);
  });
}
