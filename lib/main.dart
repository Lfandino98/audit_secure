import 'audit.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const AuditApp());
const keywords = [
  'Autenticación',
  'Autorización',
  'Inyección SQL',
  'XSS',
  'CSRF',
  'Contraseñas',
  'Sesiones',
  'Cifrado',
  'JWT',
  'API',
  'Control de acceso',
  'Validación de entradas',
  'Vulnerabilidades',
  'Configuración segura',
  'Dependencias',
  'SDLC',
  'DevSecOps',
  'Código seguro',
  'SAST',
  'DAST',
  'SCA',
  'Pruebas de seguridad',
  'Modelado de amenazas',
  'Revisión de código',
  'Gestión de secretos',
  'Registro de eventos',
  'Integridad',
  'Datos sensibles',
  'Diseño seguro',
  'Gestión de riesgos',
  'Requisitos',
  'Trazabilidad',
  'Gestión de cambios',
  'Control de versiones',
  'Calidad de software',
  'Verificación',
  'Validación',
  'Madurez',
  'Mejora continua',
  'Gestión de configuración',
  'Documentación',
  'Métricas',
  'ASC',
  'ONF',
  'ASMP'
];
String norm(String s) {
  s = s.toLowerCase();
  for (final p in ['áa', 'ée', 'íi', 'óo', 'úu', 'üu']) {
    s = s.replaceAll(p[0], p[1]);
  }
  return s;
}

class AuditApp extends StatefulWidget {
  const AuditApp({super.key});
  @override
  State<AuditApp> createState() => _AuditAppState();
}

class _AuditAppState extends State<AuditApp> {
  bool dark = true;
  int tab = 0;
  String filter = 'Todos', query = '';
  final search = TextEditingController();
  List<Map<String, dynamic>> data = [];
  Set<String> fav = {};
  SharedPreferences? prefs;
  String? error;
  bool loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = await rootBundle.loadString('assets/controls.json');
      if (!mounted) return;
      setState(() {
        prefs = p;
        dark = p.getBool('dark') ?? true;
        fav = (p.getStringList('fav') ?? []).toSet();
        data = List<Map<String, dynamic>>.from(jsonDecode(raw));
        loading = false;
      });
    } catch (e) {
      if (mounted)
        setState(() {
          error = '$e';
          loading = false;
        });
    }
  }

  void toggle(String id) {
    setState(() {
      if (!fav.add(id)) fav.remove(id);
    });
    prefs?.setStringList('fav', fav.toList());
  }

  void choose(String s) {
    search.text = s;
    setState(() {
      query = s;
      tab = 0;
    });
  }

  Future<void> link(String url, BuildContext c) async {
    try {
      if (!await launchUrl(Uri.parse(url), mode: LaunchMode.platformDefault))
        throw Exception();
    } catch (_) {
      if (c.mounted)
        ScaffoldMessenger.of(c).showSnackBar(
            const SnackBar(content: Text('No se pudo abrir la referencia.')));
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AuditSecure',
      theme: ThemeData(
          colorSchemeSeed: const Color(0xff2563eb),
          useMaterial3: true,
          brightness: Brightness.light),
      darkTheme: ThemeData(
          colorSchemeSeed: const Color(0xff60a5fa),
          useMaterial3: true,
          brightness: Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: Builder(
          builder: (c) => Scaffold(
              appBar: AppBar(
                  title: const Row(children: [
                    Icon(Icons.shield_outlined),
                    SizedBox(width: 10),
                    Text('AuditSecure')
                  ]),
                  actions: [
                    IconButton(
                        tooltip: 'Cambiar tema',
                        onPressed: () {
                          setState(() => dark = !dark);
                          prefs?.setBool('dark', dark);
                        },
                        icon: Icon(dark ? Icons.light_mode : Icons.dark_mode))
                  ]),
              body: loading
                  ? const Center(child: CircularProgressIndicator())
                  : error != null
                      ? Center(child: Text(error!))
                      : tab == 2
                          ? AuditHome(catalog: data)
                          : tab == 3
                              ? references(c)
                              : tab == 4
                                  ? team()
                                  : catalog(c),
              bottomNavigationBar: NavigationBar(
                  selectedIndex: tab,
                  onDestinationSelected: (i) => setState(() => tab = i),
                  destinations: const [
                    NavigationDestination(
                        icon: Icon(Icons.search), label: 'Consultar'),
                    NavigationDestination(
                        icon: Icon(Icons.bookmark_outline), label: 'Favoritos'),
                    NavigationDestination(
                        icon: Icon(Icons.fact_check_outlined),
                        label: 'Auditar'),
                    NavigationDestination(
                        icon: Icon(Icons.library_books_outlined),
                        label: 'Fuentes'),
                    NavigationDestination(
                        icon: Icon(Icons.groups_outlined), label: 'Equipo')
                  ]))));
  Widget catalog(BuildContext c) {
    final results = data
        .where((e) =>
            (tab == 1 ? fav.contains(e['id']) : true) &&
            (filter == 'Todos' || tab == 1 || e['framework'] == filter) &&
            (tab == 1 ||
                norm(query)
                    .split(RegExp(r'\s+'))
                    .every((w) => norm(e.values.join(' ')).contains(w))))
        .toList();
    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tab == 1 ? 'Tus referencias' : 'Desarrollo seguro',
                        style: Theme.of(c).textTheme.headlineMedium),
                    const Text('Biblioteca de auditoría de sistemas'),
                    if (tab == 0) ...[
                      const SizedBox(height: 20),
                      TextField(
                          controller: search,
                          onChanged: (v) => setState(() => query = v),
                          decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.search),
                              hintText: 'Buscar numeral o concepto',
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              suffixIcon: IconButton(
                                  onPressed: () => choose(''),
                                  icon: const Icon(Icons.clear)))),
                      const SizedBox(height: 12),
                      Wrap(
                          spacing: 8,
                          children: ['Todos', 'OWASP', 'ISO/IEC 27034', 'CMMI']
                              .map((s) => ChoiceChip(
                                  label: Text(s),
                                  selected: filter == s,
                                  onSelected: (_) =>
                                      setState(() => filter = s)))
                              .toList()),
                      const SizedBox(height: 12),
                      ExpansionTile(
                          title: const Text('Índice de palabras clave · 45'),
                          initiallyExpanded: query.isEmpty,
                          children: [
                            Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: keywords
                                    .map((s) => ActionChip(
                                        label: Text(s),
                                        onPressed: () => choose(s)))
                                    .toList())
                          ])
                    ],
                    const SizedBox(height: 12),
                    Text('${results.length} fichas encontradas')
                  ]))),
      SliverList(
          delegate: SliverChildBuilderDelegate((ctx, i) {
        final e = results[i];
        return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            child: ListTile(
                contentPadding: const EdgeInsets.all(14),
                title: Text(e['title']),
                subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${e['framework']} · ${e['id']}',
                          style: TextStyle(
                              color: Theme.of(c).colorScheme.primary)),
                      const SizedBox(height: 5),
                      Text(e['objective'])
                    ]),
                trailing: IconButton(
                    icon: Icon(fav.contains(e['id'])
                        ? Icons.bookmark
                        : Icons.bookmark_outline),
                    onPressed: () => toggle(e['id'])),
                onTap: () => Navigator.push(
                    c,
                    MaterialPageRoute(
                        builder: (d) => Scaffold(
                            appBar:
                                AppBar(title: const Text('Ficha de auditoría')),
                            body: ListView(
                                padding: const EdgeInsets.all(20),
                                children: [
                                  Text(e['framework'],
                                      style: TextStyle(
                                          color:
                                              Theme.of(d).colorScheme.primary)),
                                  Text(e['title'],
                                      style:
                                          Theme.of(d).textTheme.headlineMedium),
                                  section('Norma / apartado', e['id']),
                                  section(
                                      'Objetivo de control', e['objective']),
                                  section(
                                      'Evidencia esperada',
                                      (e['evidence'] as List)
                                          .map((x) => '• $x')
                                          .join('\n')),
                                  section('Técnica recomendada', e['test']),
                                  section('Riesgo asociado', e['risk']),
                                  section('Referencia', e['source']),
                                  OutlinedButton.icon(
                                      onPressed: () => link(e['url'], d),
                                      icon: const Icon(Icons.open_in_new),
                                      label: const Text('Fuente oficial')),
                                  const Text(
                                      'Pruebas únicamente en entornos autorizados. Síntesis académica, no certificación.')
                                ]))))));
      }, childCount: results.length)),
      if (results.isEmpty)
        const SliverToBoxAdapter(
            child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('No se encontraron fichas.')))
    ]);
  }

  Widget section(String title, String body) => Card(
      child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(body)
          ])));
  Widget references(BuildContext c) =>
      ListView(padding: const EdgeInsets.all(20), children: [
        Text('Referencias', style: Theme.of(c).textTheme.headlineMedium),
        for (final r in {
          'OWASP Testing Guide v4.0 (2014)':
              'https://owasp.org/www-project-web-security-testing-guide/',
          'OWASP ASVS':
              'https://owasp.org/www-project-application-security-verification-standard/',
          'OWASP Top 10': 'https://owasp.org/www-project-top-ten/',
          'ISO/IEC 27034': 'https://www.iso.org/',
          'CMMI Institute': 'https://cmmiinstitute.com/'
        }.entries)
          ListTile(
              title: Text(r.key),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => link(r.value, c)),
        const Text(
            'OWASP Foundation © 2014. Adaptación académica en español de Testing Guide v4.0, CC Attribution Share-Alike 2.5. ISO y CMMI: síntesis orientativas, no texto normativo oficial.')
      ]);
  Widget team() => ListView(padding: const EdgeInsets.all(24), children: [
        const Icon(Icons.shield_outlined, size: 80),
        const Center(child: Text('AuditSecure · 2.0.0')),
        const SizedBox(height: 24),
        const Text('Equipo de desarrollo',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        for (final n in [
          'Darvis Trillos Ariza',
          'Leonardo Fabio Fandiño',
          'Brayan Stiven Caballero',
          'Sneyder Josue Jaimes'
        ])
          ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
              title: Text(n)),
        const SizedBox(height: 20),
        const Text(
            'Auditoría de Sistemas · Ingeniería de Sistemas de Información\nUniSalamanca · 2026')
      ]);
}
