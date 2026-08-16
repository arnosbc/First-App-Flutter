import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:my_frist_app/core/json.dart';
import 'package:my_frist_app/features/tasks/data/tareas_locales.dart';

const _json = '''
[
  {
    "id": "task-001",
    "titulo": "Terminar sección de React sobre hooks",
    "descripcion": "Lecciones de useEffect y useRef.",
    "creadoEn": "2026-08-12T19:30:00Z",
    "fechaLimite": "2026-08-16T04:00:00Z",
    "recompensa": { "xp": 100, "monedas": 20 },
    "estado": { "tipo": "pendiente" }
  },
  {
    "id": "task-002",
    "titulo": "Estudiar fundamentos de Flutter",
    "creadoEn": "2026-08-15T00:20:00Z",
    "fechaLimite": "2026-08-18T04:00:00Z",
    "recompensa": { "xp": 80, "monedas": 15 },
    "estado": { "tipo": "en_progreso", "iniciadaEn": "2026-08-15T01:30:00Z" }
  },
  {
    "id": "task-003",
    "titulo": "Crear resumen de bases de datos",
    "descripcion": "Claves primarias, foráneas y relaciones.",
    "creadoEn": "2026-08-10T21:00:00Z",
    "fechaLimite": "2026-08-13T04:00:00Z",
    "recompensa": { "xp": 60, "monedas": 10 },
    "estado": {
      "tipo": "completada",
      "completadaEn": "2026-08-12T02:15:00Z"
    }
  },
  {
    "id": "task-004",
    "titulo": "Ver tutorial de gráficas",
    "creadoEn": "2026-08-09T14:00:00Z",
    "fechaLimite": "2026-08-11T04:00:00Z",
    "recompensa": { "xp": 40, "monedas": 5 },
    "estado": {
      "tipo": "cancelada",
      "canceladaEn": "2026-08-10T22:00:00Z",
      "motivo": "Cambió la prioridad."
    }
  }
]
''';

void main() {
  test('lee la lista completa del archivo', () async {
    final repo = TareasLocales(lector: (_) async => _json);
    expect((await repo.obtenerTodos()).length, 4);
  });

  test('busca por id y devuelve null cuando no está', () async {
    final repo = TareasLocales(lector: (_) async => _json);

    expect((await repo.obtenerPorId('task-001'))?.titulo, contains('React'));
    expect(await repo.obtenerPorId('no-existe'), isNull);
  });

  test('un archivo que no es una lista se rechaza', () async {
    final repo = TareasLocales(lector: (_) async => '{"a": 1}');
    expect(repo.obtenerTodos(), throwsA(isA<CampoInvalido>()));
  });

  test(
    'obtenerPendientes devuelve solo las tareas que aún se pueden hacer',
    () async {
      final repo = TareasLocales(lector: (_) async => _json);

      final pendientes = await repo.obtenerPendientes();
      expect(pendientes.map((t) => t.id), ['task-001', 'task-002']);
      expect(pendientes.every((t) => t.sePuedeEditar), isTrue);
    },
  );

  test(
    'el asset declarado en pubspec existe y el modelo lo entiende',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();

      final repo = TareasLocales(lector: rootBundle.loadString);
      expect((await repo.obtenerTodos()).length, greaterThanOrEqualTo(3));
    },
  );
}
