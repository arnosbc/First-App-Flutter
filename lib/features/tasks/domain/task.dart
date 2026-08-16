import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:my_frist_app/core/json.dart';
import 'package:my_frist_app/features/tasks/domain/reward.dart';
import 'package:my_frist_app/features/tasks/domain/task_state.dart';

part 'task.freezed.dart';

@freezed
abstract class Tarea with _$Tarea {
  const factory Tarea({
    required String id,
    required String titulo,
    String? descripcion,
    required DateTime creadoEn,
    required DateTime fechaLimite,
    required Reward recompensa,
    required EstadoTarea estado,
  }) = _Tarea;

  /// Sin este constructor privado, freezed NO deja añadir métodos propios.
  const Tarea._();

  factory Tarea.fromJson(Map<String, dynamic> json) {
    return Tarea(
      id: leerTexto(json, 'id'),
      titulo: leerTexto(json, 'titulo'),
      descripcion: leerTextoOpcional(json, 'descripcion'),
      creadoEn: leerFecha(json, 'creadoEn'),
      fechaLimite: leerFecha(json, 'fechaLimite'),
      recompensa: Reward.fromJson(leerMapa(json, 'recompensa')),
      estado: EstadoTarea.fromJson(leerMapa(json, 'estado')),
    );
  }

  // Las reglas de negocio siguen siendo tuyas: freezed no las toca.

  /// Una tarea solo puede entregar su recompensa cuando está completada.
  bool get puedeReclamarRecompensa => estado is Completada;

  /// Indica si la fecha límite ya pasó y la tarea todavía no está completada.
  bool estaVencida(DateTime ahora) =>
      ahora.isAfter(fechaLimite) && estado is! Completada;

  /// Una tarea puede modificarse mientras su estado lo permita.
  bool get sePuedeEditar => estado.sePuedeEditar;

  Map<String, dynamic> toJson() => {
    'id': id,
    'titulo': titulo,
    'descripcion': descripcion,
    'creadoEn': creadoEn.toUtc().toIso8601String(),
    'fechaLimite': fechaLimite.toUtc().toIso8601String(),
    'recompensa': recompensa.toJson(),
    'estado': estado.toJson(),
  };
}
