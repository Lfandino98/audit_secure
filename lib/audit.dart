import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart' as xl;

const stages = [
  'Planificación',
  'Recolección de información',
  'Evaluación de seguridad',
  'Desarrollo seguro',
  'Evaluación de riesgos',
  'Resultados y recomendaciones'
];
const statuses = {
  '': 'Pendiente',
  'yes': 'Cumple',
  'partial': 'Parcial',
  'no': 'No cumple',
  'na': 'No aplica'
};
typedef Obj = Map<String, dynamic>;

class AuditHome extends StatefulWidget {
  final List<Obj> catalog;
  const AuditHome({super.key, required this.catalog});
  @override
  State<AuditHome> createState() => _AuditHomeState();
}

class _AuditHomeState extends State<AuditHome> {
  List<Obj> projects = [], questions = [];
  SharedPreferences? prefs;
  String? error;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final q = List<Obj>.from(jsonDecode(
          await rootBundle.loadString('assets/audit_checklist.json')));
      final a =
          List<Obj>.from(jsonDecode(p.getString('audit_projects_v2') ?? '[]'));
      if (mounted)
        setState(() {
          prefs = p;
          questions = q;
          projects = a;
        });
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    }
  }

  Future<void> save() async {
    if (!await prefs!.setString('audit_projects_v2', jsonEncode(projects)))
      throw StateError('No se pudo guardar');
  }

  void message(Object e) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
  }

  Future<void> create() async {
    final form = GlobalKey<FormState>();
    final values = <String, String>{};
    final result = await showDialog<Obj>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Nueva auditoría'),
                content: SingleChildScrollView(
                    child: Form(
                        key: form,
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          for (final field in ['Sistema', 'Auditor', 'Alcance'])
                            TextFormField(
                                decoration: InputDecoration(labelText: field),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? 'Campo obligatorio'
                                    : null,
                                onSaved: (v) => values[field] = v!.trim())
                        ]))),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Cancelar')),
                  FilledButton(
                      onPressed: () {
                        if (form.currentState!.validate()) {
                          form.currentState!.save();
                          Navigator.pop(c, <String, dynamic>{
                            'id': DateTime.now()
                                .microsecondsSinceEpoch
                                .toString(),
                            'name': values['Sistema'],
                            'auditor': values['Auditor'],
                            'scope': values['Alcance'],
                            'date': DateTime.now().toIso8601String(),
                            'answers': <String, dynamic>{}
                          });
                        }
                      },
                      child: const Text('Crear'))
                ]));
    if (result == null || !mounted) return;
    setState(() => projects.add(result));
    try {
      await save();
      if (mounted) await open(result);
    } catch (e) {
      message(e);
    }
  }

  Future<void> open(Obj p) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => AuditDetail(
            project: p,
            questions: questions,
            catalog: widget.catalog,
            save: save)));
    if (mounted) setState(() {});
  }

  Future<void> remove(Obj p) async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Eliminar auditoría'),
                content: Text(
                    '¿Eliminar ${p['name']}? Esta acción no se puede deshacer.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancelar')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Eliminar'))
                ]));
    if (ok == true && mounted) {
      setState(() => projects.remove(p));
      try {
        await save();
      } catch (e) {
        message(e);
      }
    }
  }

  Future<void> backup() async {
    try {
      await FileSaver.instance.saveFile(
          name: 'auditsecure_respaldo',
          bytes: Uint8List.fromList(
              utf8.encode(jsonEncode({'version': 2, 'projects': projects}))),
          ext: 'json',
          mimeType: MimeType.other);
    } catch (e) {
      message(e);
    }
  }

  Future<void> restore() async {
    setState(() => busy = true);
    try {
      final f = await FilePicker.platform.pickFiles(
          type: FileType.custom, allowedExtensions: ['json'], withData: true);
      if (f == null) return;
      final raw = jsonDecode(utf8.decode(f.files.single.bytes!));
      if (raw is! Map || raw['version'] != 2 || raw['projects'] is! List)
        throw const FormatException('Respaldo inválido');
      final incoming = List<Obj>.from(raw['projects']);
      final ids = questions.map((q) => q['id']).toSet();
      for (final p in incoming) {
        if (['id', 'name', 'auditor', 'scope', 'date']
                .any((k) => p[k] is! String) ||
            p['answers'] is! Map)
          throw const FormatException('Auditoría inválida');
        for (final e in (p['answers'] as Map).entries) {
          final v = e.value;
          if (!ids.contains(e.key) ||
              v is! Map ||
              !statuses.containsKey(v['status']) ||
              v['note'] is! String)
            throw const FormatException('Respuesta inválida');
        }
      }
      if (!mounted) return;
      final ok = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
                  title: const Text('Importar respaldo'),
                  content: const Text(
                      'Se agregarán copias nuevas sin reemplazar auditorías existentes.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('Cancelar')),
                    FilledButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('Importar'))
                  ]));
      if (ok != true || !mounted) return;
      setState(() {
        for (var i = 0; i < incoming.length; i++) {
          incoming[i]['id'] = '${DateTime.now().microsecondsSinceEpoch}-$i';
          projects.add(incoming[i]);
        }
      });
      await save();
    } catch (e) {
      message(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (error != null) return Center(child: Text(error!));
    if (prefs == null) return const Center(child: CircularProgressIndicator());
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Auditoría guiada',
          style: Theme.of(context).textTheme.headlineMedium),
      const Text('120 controles · almacenamiento local'),
      const SizedBox(height: 16),
      Wrap(spacing: 8, runSpacing: 8, children: [
        FilledButton.icon(
            onPressed: busy ? null : create,
            icon: const Icon(Icons.add),
            label: const Text('Nueva auditoría')),
        OutlinedButton(
            onPressed: busy ? null : backup,
            child: const Text('Respaldar JSON')),
        OutlinedButton(
            onPressed: busy ? null : restore,
            child: const Text('Importar JSON'))
      ]),
      const SizedBox(height: 16),
      const Text('Mis auditorías',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      if (projects.isEmpty)
        const Padding(
            padding: EdgeInsets.all(20),
            child: Text('Crea una auditoría para comenzar.')),
      for (final p in projects.reversed)
        Card(
            child: ListTile(
                title: Text(p['name']),
                subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p['auditor']),
                      Text(
                          'Avance: ${Metrics(questions, p).coverage.toStringAsFixed(0)}%'),
                      LinearProgressIndicator(
                          value: Metrics(questions, p).coverage / 100)
                    ]),
                onTap: () => open(p),
                trailing: IconButton(
                    onPressed: () => remove(p),
                    icon: const Icon(Icons.delete_outline))))
    ]);
  }
}

Obj response(Obj p, Obj q) => Map<String, dynamic>.from(
    (p['answers'] as Map)[q['id']] ?? {'status': '', 'note': ''});

class Metrics {
  int applicable = 0, evaluated = 0, closed = 0, critical = 0;
  double weight = 0, points = 0;
  final counts = <String, int>{for (final s in statuses.keys) s: 0};
  Metrics(List<Obj> qs, Obj p) {
    for (final q in qs) {
      final s = response(p, q)['status'] as String;
      final w = q['weight'] as int;
      counts[s] = (counts[s] ?? 0) + 1;
      if (s != '') closed++;
      if (s == 'na') continue;
      applicable++;
      if (s == '') continue;
      evaluated++;
      weight += w;
      points += w *
          (s == 'yes'
              ? 1
              : s == 'partial'
                  ? 0.5
                  : 0);
      if (w == 4 && s != 'yes') critical++;
    }
  }
  double? get score => weight == 0 ? null : 100 * points / weight;
  double get coverage => applicable == 0 ? 0 : 100 * evaluated / applicable;
  String get label =>
      score == null ? 'Sin evaluar' : '${score!.toStringAsFixed(1)}%';
}

class AuditDetail extends StatefulWidget {
  final Obj project;
  final List<Obj> questions, catalog;
  final Future<void> Function() save;
  const AuditDetail(
      {super.key,
      required this.project,
      required this.questions,
      required this.catalog,
      required this.save});
  @override
  State<AuditDetail> createState() => _AuditDetailState();
}

class _AuditDetailState extends State<AuditDetail> {
  int stage = 0;
  String filter = 'all';
  bool results = false, saving = false;
  Obj get p => widget.project;
  List<Obj> get qs => widget.questions;
  Future<void> edit(Obj q) async {
    final old = response(p, q);
    String status = old['status'];
    String note = old['note'] as String;
    final form = GlobalKey<FormState>();
    final next = await showDialog<Obj>(
        context: context,
        builder: (c) => StatefulBuilder(
            builder: (c, update) => AlertDialog(
                    title: Text(q['title']),
                    content: SingleChildScrollView(
                        child: Form(
                            key: form,
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Evidencia: ${q['evidence']}'),
                                  const SizedBox(height: 8),
                                  Text('Cómo verificar: ${q['technique']}'),
                                  const SizedBox(height: 12),
                                  DropdownButtonFormField<String>(
                                      value: status,
                                      items: statuses.entries
                                          .map((e) => DropdownMenuItem(
                                              value: e.key,
                                              child: Text(e.value)))
                                          .toList(),
                                      onChanged: (v) =>
                                          update(() => status = v!)),
                                  TextFormField(
                                      initialValue: note,
                                      onSaved: (v) => note = (v ?? '').trim(),
                                      maxLines: 4,
                                      decoration: const InputDecoration(
                                          labelText:
                                              'Evidencia / justificación',
                                          hintText:
                                              'No incluyas contraseñas ni secretos'),
                                      validator: (v) => status != '' &&
                                              (v ?? '').trim().isEmpty
                                          ? 'Registra evidencia o justificación'
                                          : null)
                                ]))),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(c),
                          child: const Text('Cancelar')),
                      FilledButton(
                          onPressed: () {
                            if (form.currentState!.validate()) {
                              form.currentState!.save();
                              Navigator.pop(c, <String, dynamic>{
                                'status': status,
                                'note': note
                              });
                            }
                          },
                          child: const Text('Guardar'))
                    ])));
    if (next == null || !mounted) return;
    setState(() {
      saving = true;
      (p['answers'] as Map)[q['id']] = next;
    });
    try {
      await widget.save();
    } catch (e) {
      if (mounted) {
        setState(() => (p['answers'] as Map)[q['id']] = old);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void reference(Obj q) {
    final matches = widget.catalog.where((x) => x['id'] == q['ref']);
    if (matches.isEmpty) return;
    final x = matches.first;
    showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
                title: Text(x['title']),
                content: SingleChildScrollView(
                    child: Text(
                        '${x['id']}\n\n${x['objective']}\n\n${(x['evidence'] as List).join('\n')}\n\n${x['test']}\n\n${x['risk']}\n\n${x['source']}')),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Cerrar'))
                ]));
  }

  Future<void> export(bool pdf) async {
    try {
      final m = Metrics(qs, p);
      final rows = <List<String>>[
        [
          'Control',
          'Etapa',
          'Pregunta',
          'Peso',
          'Estado',
          'Evidencia',
          'Referencia',
          'Riesgo'
        ],
        for (final q in qs)
          [
            q['id'],
            stages[q['stage']],
            q['title'],
            '${q['weight']}',
            statuses[response(p, q)['status']]!,
            response(p, q)['note'],
            q['ref'],
            q['risk']
          ]
      ];
      Uint8List bytes;
      if (pdf) {
        final doc = pw.Document();
        doc.addPage(pw.MultiPage(
            maxPages: 100,
            build: (_) => [
                  pw.Header(level: 0, text: 'AuditSecure - Informe'),
                  pw.Text('${p['name']} | ${p['auditor']} | ${p['date']}'),
                  pw.Text('Alcance: ${p['scope']}'),
                  pw.Text(
                      'Cumplimiento: ${m.label} | Cobertura: ${m.coverage.toStringAsFixed(1)}% | Críticos: ${m.critical}'),
                  pw.Text(
                      'Escala interna, no certificación. Pendientes excluidos de la puntuación.'),
                  for (final r in rows.skip(1))
                    pw.Padding(
                        padding: const pw.EdgeInsets.only(top: 8),
                        child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('${r[0]} - ${r[2]} | ${r[4]}',
                                  style: pw.TextStyle(
                                      fontWeight: pw.FontWeight.bold)),
                              pw.Text('${r[1]} | Peso ${r[3]} | ${r[6]}'),
                              pw.Text('Evidencia: ${r[5]}'),
                              pw.Text('Riesgo: ${r[7]}')
                            ]))
                ]));
        bytes = await doc.save();
      } else {
        final book = xl.Excel.createExcel();
        final sheet = book['Auditoría'];
        for (final r in [
          ['Sistema', 'Auditor', 'Alcance', 'Cumplimiento', 'Cobertura'],
          [
            '${p['name']}',
            '${p['auditor']}',
            '${p['scope']}',
            m.label,
            '${m.coverage}%'
          ],
          ...rows
        ]) {
          sheet.appendRow(r.map((v) => xl.TextCellValue(v)).toList());
        }
        bytes = Uint8List.fromList(book.encode()!);
      }
      await FileSaver.instance.saveFile(
          name: 'audit_${p['id']}',
          bytes: bytes,
          ext: pdf ? 'pdf' : 'xlsx',
          mimeType: MimeType.other);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error de exportación: $e')));
    }
  }

  Widget summary(List<Obj> list) {
    final m = Metrics(list, p);
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Cumplimiento: ${m.label}',
                  style: Theme.of(context).textTheme.headlineSmall),
              Text(
                  'Cobertura: ${m.coverage.toStringAsFixed(1)}% · ${m.closed}/${list.length} resueltos'),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: m.coverage / 100),
              const SizedBox(height: 8),
              Text('Críticos incumplidos o parciales: ${m.critical}'),
              Text(
                  'Pendientes: ${m.counts['']} · No aplica: ${m.counts['na']}'),
              const Text(
                  'Puntuación provisional mientras existan pendientes. Escala interna, no certificación.')
            ])));
  }

  @override
  Widget build(BuildContext context) {
    final list = qs.where((q) => q['stage'] == stage).toList();
    final shown = list
        .where((q) => filter == 'all' || response(p, q)['status'] == filter);
    return Scaffold(
        appBar: AppBar(title: Text(p['name']), actions: [
          IconButton(
              tooltip: 'Resultados',
              onPressed: () => setState(() => results = !results),
              icon: Icon(results ? Icons.checklist : Icons.analytics_outlined))
        ]),
        body: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  Text('${p['auditor']} · ${p['scope']}'),
                  summary(qs),
                  if (results) ...[
                    Text('Resultados por etapa',
                        style: Theme.of(context).textTheme.headlineSmall),
                    for (var i = 0; i < stages.length; i++) ...[
                      Text(stages[i]),
                      summary(qs.where((q) => q['stage'] == i).toList())
                    ],
                    Wrap(spacing: 8, children: [
                      FilledButton(
                          onPressed: () => export(true),
                          child: const Text('Exportar PDF')),
                      OutlinedButton(
                          onPressed: () => export(false),
                          child: const Text('Exportar Excel'))
                    ]),
                    const SizedBox(height: 12),
                    const Text('Hallazgos y acciones recomendadas',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    for (final q in qs.where((q) =>
                        ['no', 'partial'].contains(response(p, q)['status'])))
                      Card(
                          child: ListTile(
                              title: Text(q['title']),
                              subtitle: Text(
                                  'Riesgo: ${q['risk']}\nAcción: corregir el control y volver a verificar: ${q['technique']}\nEvidencia: ${response(p, q)['note']}'),
                              leading: Icon(Icons.warning_amber,
                                  color: q['weight'] == 4 ? Colors.red : null)))
                  ] else ...[
                    DropdownButton<int>(
                        isExpanded: true,
                        value: stage,
                        items: List.generate(
                            stages.length,
                            (i) => DropdownMenuItem(
                                value: i,
                                child: Text('${i + 1}. ${stages[i]}',
                                    overflow: TextOverflow.ellipsis))),
                        onChanged: (v) => setState(() => stage = v!)),
                    summary(list),
                    DropdownButton<String>(
                        value: filter,
                        items: [
                          const DropdownMenuItem(
                              value: 'all', child: Text('Todos los estados')),
                          ...statuses.entries.map((e) => DropdownMenuItem(
                              value: e.key, child: Text(e.value)))
                        ],
                        onChanged: (v) => setState(() => filter = v!)),
                    for (final q in shown)
                      Card(
                          child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${q['id']} · Peso ${q['weight']}'),
                                    Text(q['title'],
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium),
                                    Text('Verificar: ${q['technique']}'),
                                    Text('Evidencia: ${q['evidence']}'),
                                    Text(
                                        'Estado: ${statuses[response(p, q)['status']]}'),
                                    if (response(p, q)['note'] != '')
                                      Text(response(p, q)['note']),
                                    Wrap(spacing: 8, children: [
                                      FilledButton.tonal(
                                          onPressed:
                                              saving ? null : () => edit(q),
                                          child: const Text('Evaluar')),
                                      if (q['ref'] != '')
                                        TextButton(
                                            onPressed: () => reference(q),
                                            child:
                                                const Text('Consultar ficha'))
                                    ])
                                  ]))),
                    Row(children: [
                      OutlinedButton(
                          onPressed:
                              stage == 0 ? null : () => setState(() => stage--),
                          child: const Text('Anterior')),
                      const Spacer(),
                      FilledButton(
                          onPressed: () => setState(() {
                                if (stage == 5) {
                                  results = true;
                                } else {
                                  stage++;
                                }
                                filter = 'all';
                              }),
                          child: Text(stage == 5 ? 'Resultados' : 'Siguiente'))
                    ])
                  ]
                ]))));
  }
}
