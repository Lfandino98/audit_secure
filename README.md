<div align="center">

# 🛡️ AuditSecure 2.0

**Biblioteca y asistente de auditoría de seguridad de aplicaciones**

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white) ![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white) ![Android](https://img.shields.io/badge/Android-3DDC84?logo=android&logoColor=white) ![iOS](https://img.shields.io/badge/iOS-000000?logo=apple&logoColor=white) ![Web](https://img.shields.io/badge/Web-2563EB) ![Version](https://img.shields.io/badge/versión-2.0-blue)

[![Descargar APK](https://img.shields.io/badge/Descargar_APK-Android-2E7D32?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Lfandino98/audit_secure/raw/main/audit_secure.apk)

Descarga directa del instalador para Android (.apk).

49 fichas de consulta · 45 palabras clave · 120 controles · 6 etapas

---
</div>

## Equipo de desarrollo

- CABALLERO, BRAYAN STIVEN
- FANDIÑO CHARRIS, LEONARDO FABIO
- JAIMES, SNEYDER JOSUE
- TRILLOS ARIZA, DARVIS

**Institución:** Corporación Universitaria Empresarial de Salamanca (UniSalamanca)  
**Programa:** Ingeniería de Sistemas de Información  
**Asignatura:** Auditoría de Sistemas  
**Año:** 2026
---

## Descripción

AuditSecure es una aplicación académica desarrollada en Flutter para facilitar la consulta de controles de seguridad y orientar la ejecución de auditorías de sistemas, con énfasis en desarrollo seguro y seguridad de aplicaciones. Combina una biblioteca de referencia con un checklist interactivo, evaluación ponderada y generación de informes, sin necesidad de servidores ni cuentas de usuario.

## Capturas de pantalla

<!-- Agregar las capturas reales en docs/screenshots/ con los nombres indicados. -->
<table>
<tr><th>Biblioteca de consulta</th><th>Ficha de auditoría</th><th>Mis auditorías</th></tr>
<tr><td><img src="docs/screenshots/01-consulta.jpeg" width="250" alt="Biblioteca de consulta"></td><td><img src="docs/screenshots/02-ficha.jpeg" width="250" alt="Ficha de auditoría"></td><td><img src="docs/screenshots/03-auditorias.jpeg" width="250" alt="Mis auditorías"></td></tr>
<tr><th>Checklist guiado</th><th>Evaluación y evidencia</th><th>Resultados</th></tr>
<tr><td><img src="docs/screenshots/04-checklist.jpeg" width="250" alt="Checklist guiado"></td><td><img src="docs/screenshots/05-evaluacion.jpeg" width="250" alt="Evaluación y evidencia"></td><td><img src="docs/screenshots/06-resultados.jpeg" width="250" alt="Resultados"></td></tr>
</table>

## Funcionalidades

- Consulta dinámica por numeral, concepto o palabra clave; filtros por OWASP, ISO/IEC 27034 y CMMI.
- Fichas con objetivo, evidencia esperada, técnica de auditoría, riesgo y referencia.
- Favoritos y temas claro y oscuro.
- Creación y gestión de múltiples auditorías independientes.
- Checklist de 120 controles con registro de respuestas y evidencias textuales.
- Indicadores de cumplimiento, cobertura, hallazgos críticos y resultados por etapa.
- Exportación de informes PDF y Excel, respaldo e importación JSON.
- Persistencia local mediante SharedPreferences; sin autenticación ni servicios en la nube.

## Metodología de auditoría guiada

| Etapa | Controles |
|---|---:|
| Planificación | 10 |
| Recolección de información | 15 |
| Evaluación de seguridad | 50 |
| Desarrollo seguro | 25 |
| Evaluación de riesgos | 10 |
| Resultados y recomendaciones | 10 |
| **Total** | **120** |

### Sistema de evaluación

| Estado | Valor |
|---|---:|
| Cumple | 1 |
| Parcial | 0.5 |
| No cumple | 0 |
| No aplica | Excluido |
| Pendiente | Sin evaluar |

Cada control tiene un peso de 1 a 4 según su importancia. El cumplimiento se calcula como `100 × suma(valor × peso) / suma(pesos evaluados)`. La cobertura corresponde al porcentaje de controles aplicables evaluados. Los controles críticos (peso 4) parciales o incumplidos se identifican por separado. Si no hay controles evaluados, no se presenta una puntuación de cumplimiento.

La puntuación es provisional mientras existan pendientes y corresponde a una metodología académica propia, no a una certificación oficial.

## Tecnologías

| Tecnología | Uso |
|---|---|
| Flutter / Dart | Interfaz multiplataforma y lógica |
| Material 3 | Componentes visuales |
| SharedPreferences | Persistencia local de auditorías, favoritos y preferencias |
| JSON | Catálogo, checklist y respaldos |
| url_launcher | Apertura de referencias |
| file_picker / file_saver | Importación y exportación |
| pdf / excel | Generación de informes |

## Estructura del proyecto

```text
audit_secure/
├── android/
├── ios/
├── web/
├── assets/
│   ├── controls.json
│   └── audit_checklist.json
├── lib/
│   ├── main.dart
│   └── audit.dart
├── test/
│   ├── widget_test.dart
│   └── audit_scoring_test.dart
├── docs/screenshots/
├── pubspec.yaml
└── README.md
```

## Instalación y ejecución

Requisitos: Flutter SDK, Dart compatible con `pubspec.yaml`, Git y herramientas de la plataforma correspondiente.

Desde la raíz del repositorio clonado:

```bash
flutter pub get
flutter analyze
flutter test
```

Si el repositorio no contiene las carpetas de plataforma, generarlas con `flutter create --platforms=android,ios,web .` antes de ejecutar.

```bash
# Android (dispositivo o emulador conectado)
flutter run

# Web
flutter run -d chrome
# Alternativa en Windows
flutter run -d edge

# APK Android
flutter build apk --release

# Web de producción
flutter build web --release
```

Para iOS se requiere macOS con Xcode y la configuración de firma correspondiente. Ejecutar `flutter run` con el dispositivo seleccionado.

## Privacidad y alcance

Los datos se guardan en el dispositivo o navegador utilizado, sin sincronización. La persistencia local no está cifrada: no registrar contraseñas, tokens ni secretos. Se recomienda exportar respaldos JSON periódicamente. Las evidencias son textuales; no se adjuntan archivos. Las pruebas de seguridad deben realizarse exclusivamente en sistemas autorizados.

## Referencias

- [OWASP Web Security Testing Guide](https://owasp.org/www-project-web-security-testing-guide/)
- [OWASP ASVS](https://owasp.org/www-project-application-security-verification-standard/)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [ISO — ISO/IEC 27034](https://www.iso.org/)
- [CMMI Institute](https://cmmiinstitute.com/)

Las fichas basadas en OWASP Testing Guide v4.0 (2014) son adaptaciones académicas en español. © OWASP Foundation, [CC BY-SA 2.5](https://creativecommons.org/licenses/by-sa/2.5/). Las referencias ISO y CMMI son síntesis orientativas, no reproducciones oficiales. La licencia del código propio queda por definir por sus autores.

---
<div align="center">
Desarrollado con Flutter · AuditSecure
</div>
