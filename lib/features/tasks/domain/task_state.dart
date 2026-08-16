import 'package:my_frist_app/core/json.dart';

/// Representa el estado actual de una tarea.
///
/// Cada estado es un tipo diferente y contiene únicamente
/// los datos que tienen sentido para ese estado.
sealed class EstadoTarea {
  const EstadoTarea();

  /// Único punto donde el discriminador del JSON
  /// se convierte en un estado del dominio.
  factory EstadoTarea.fromJson(Map<String, dynamic> json) {
    final tipo = leerTexto(json, 'tipo');

    return switch (tipo) {
      'pendiente' => const Pendiente(),

      'en_progreso' => EnProgreso(leerFecha(json, 'iniciadaEn')),

      'completada' => Completada(leerFecha(json, 'completadaEn')),

      'cancelada' => Cancelada(
        leerFecha(json, 'canceladaEn'),
        leerTexto(json, 'motivo'),
      ),

      _ => throw CampoInvalido('estado.tipo', 'no es un estado conocido', tipo),
    };
  }

  /// Único punto donde un estado del dominio
  /// vuelve a convertirse en JSON.
  Map<String, dynamic> toJson() => switch (this) {
    Pendiente() => {'tipo': 'pendiente'},

    EnProgreso(:final iniciadaEn) => {
      'tipo': 'en_progreso',
      'iniciadaEn': iniciadaEn.toIso8601String(),
    },

    Completada(:final completadaEn) => {
      'tipo': 'completada',
      'completadaEn': completadaEn.toIso8601String(),
    },

    Cancelada(:final canceladaEn, :final motivo) => {
      'tipo': 'cancelada',
      'canceladaEn': canceladaEn.toIso8601String(),
      'motivo': motivo,
    },
  };

  /// Indica si la tarea puede modificarse
  /// cuando se encuentra en este estado.
  bool get sePuedeEditar => switch (this) {
    Pendiente() || EnProgreso() => true,
    Completada() || Cancelada() => false,
  };

  /// Texto descriptivo del estado.
  String get etiqueta => switch (this) {
    Pendiente() => 'Pendiente',
    EnProgreso() => 'En progreso',
    Completada() => 'Completada',
    Cancelada(:final motivo) => 'Cancelada: $motivo',
  };
}

/// La tarea existe, pero todavía no ha comenzado.
final class Pendiente extends EstadoTarea {
  const Pendiente();

  @override
  bool operator ==(Object other) => other is Pendiente;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'Pendiente()';
}

/// La tarea está siendo trabajada actualmente.
final class EnProgreso extends EstadoTarea {
  const EnProgreso(this.iniciadaEn);

  final DateTime iniciadaEn;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EnProgreso && other.iniciadaEn == iniciadaEn;

  @override
  int get hashCode => Object.hash(runtimeType, iniciadaEn);

  @override
  String toString() => 'EnProgreso($iniciadaEn)';
}

/// La tarea fue completada.
final class Completada extends EstadoTarea {
  const Completada(this.completadaEn);

  final DateTime completadaEn;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Completada && other.completadaEn == completadaEn;

  @override
  int get hashCode => Object.hash(runtimeType, completadaEn);

  @override
  String toString() => 'Completada($completadaEn)';
}

/// La tarea fue cancelada y debe indicar por qué.
final class Cancelada extends EstadoTarea {
  const Cancelada(this.canceladaEn, this.motivo)
    : assert(motivo != '', 'cancelar exige motivo');

  final DateTime canceladaEn;
  final String motivo;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Cancelada &&
          other.canceladaEn == canceladaEn &&
          other.motivo == motivo;

  @override
  int get hashCode => Object.hash(runtimeType, canceladaEn, motivo);

  @override
  String toString() => 'Cancelada($canceladaEn, $motivo)';
}
