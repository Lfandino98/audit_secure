# AuditSecure 2.0
Actualización para el proyecto existente. Extraer en la raíz (junto a pubspec.yaml), reemplazar archivos. No sustituye android/, ios/ ni web/.

```powershell
flutter clean
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run -d chrome
```
Android: `flutter run`; iOS: macOS/Xcode. Mantener la configuración Kotlin que ya funciona.

120 controles académicos: 10/15/50/25/10/10. 49 vinculados a fichas existentes; restantes orientativos. No es una certificación ni una reproducción normativa. Pruebas solo autorizadas.

Persistencia local SharedPreferences (JSON), sin servidor; no cifrada, no guardar secretos. En web se limita al navegador/origen. Exportar respaldo JSON periódicamente. Importación agrega copias. PDF y XLSX mediante paquetes multiplataforma; ubicación de exportación depende del sistema. No se ha ejecutado Flutter en el entorno de generación. Los informes PDF usan fuentes estándar, pueden no representar todos los caracteres Unicode. No se adjuntan archivos de evidencia, solo texto. No hay sincronización.
