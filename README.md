# AuditSecure
Proyecto fuente Flutter para Android. Requiere Flutter SDK y Android SDK instalados.
Desde PowerShell en esta carpeta:

```powershell
flutter create --platforms=android --project-name audit_secure --org co.auditsecure .
flutter pub get
flutter analyze
flutter run
flutter build apk --release
```
El APK se genera en build/app/outputs/flutter-apk/app-release.apk.
La carpeta android se genera localmente con la primera instrucción. No se incluye APK ni se ha compilado aquí.
Contenido editable en assets/controls.json. OWASP: selección de pruebas del índice de la guía v4 y síntesis de técnicas. ISO/CMMI: referencias temáticas orientativas, no cláusulas verificadas. No es una certificación. Pruebas solo con autorización.
Atribución: OWASP Foundation (2014), OWASP Testing Guide v4.0, adaptación en español, CC BY-SA 2.5: https://creativecommons.org/licenses/by-sa/2.5/ .
