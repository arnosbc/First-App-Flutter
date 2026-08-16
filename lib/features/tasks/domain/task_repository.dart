import 'task.dart';

/// Lo que la aplicación necesita saber de las tareas.
///
/// `abstract interface class` = solo contrato: nadie puede heredar de aquí,
/// solo implementarlo. En la semana 9 la fuente local se reemplaza por
/// Firestore sin tocar nada más.
abstract interface class TareasRepository {
  Future<List<Tarea>> obtenerTodos();

  Future<Tarea?> obtenerPorId(String id);

  /// Solo las que todavía se pueden hacer: pendientes o en progreso.
  Future<List<Tarea>> obtenerPendientes();
}
