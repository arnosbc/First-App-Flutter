import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'package:my_frist_app/core/json.dart';
import 'package:my_frist_app/features/tasks/domain/task.dart';
import 'package:my_frist_app/features/tasks/domain/task_repository.dart';
import 'package:my_frist_app/features/tasks/domain/task_state.dart';

/// Cómo se lee un archivo de texto. Se inyecta para poder probar sin assets.
typedef LectorDeAssets = Future<String> Function(String ruta);

class TareasLocales implements TareasRepository {
  /// El lector entra por el constructor. En producción es `rootBundle`; en las
  /// pruebas, una función que devuelve una cadena. Esa costura de dos líneas
  /// es lo que hace que las pruebas no necesiten ni Flutter ni el bundle.
  TareasLocales({LectorDeAssets? lector, this.ruta = 'assets/data/tasks.json'})
    : _lector = lector ?? rootBundle.loadString;

  final LectorDeAssets _lector;
  final String ruta;

  /// El archivo no cambia mientras la app corre: leerlo y parsearlo en cada
  /// pantalla sería tirar trabajo a la basura.
  List<Tarea>? _cache;

  @override
  Future<List<Tarea>> obtenerTodos() async {
    final guardado = _cache;
    if (guardado != null) return guardado;

    final crudo = await _lector(ruta);
    final decodificado = jsonDecode(crudo);

    if (decodificado is! List) {
      throw const CampoInvalido(
        '(raíz)',
        'el archivo debe contener una lista',
        null,
      );
    }

    return _cache = decodificado
        .map((e) => Tarea.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<Tarea?> obtenerPorId(String id) async {
    for (final tarea in await obtenerTodos()) {
      if (tarea.id == id) return tarea;
    }
    return null;
  }

  @override
  Future<List<Tarea>> obtenerPendientes() async {
    final todas = await obtenerTodos();
    return todas
        .where((t) => t.estado is Pendiente || t.estado is EnProgreso)
        .toList(growable: false);
  }
}
