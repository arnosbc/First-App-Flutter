import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:my_frist_app/core/json.dart';
import 'package:my_frist_app/features/tasks/domain/reward.dart';
import 'package:my_frist_app/features/tasks/domain/task.dart';
import 'package:my_frist_app/features/tasks/domain/task_state.dart';

Tarea ejemplo({
  EstadoTarea? estado,
  DateTime? creadoEn,
  DateTime? fechaLimite,
}) => Tarea(
  id: 't-001',
  titulo: 'Estudiar estructuras de datos',
  descripcion: 'Capítulos 1 al 3 con ejercicios.',
  creadoEn: creadoEn ?? DateTime.utc(2026, 8, 10, 19, 5),
  fechaLimite: fechaLimite ?? DateTime.utc(2026, 8, 18, 23, 59),
  recompensa: const Reward(xp: 50, monedas: 10),
  estado: estado ?? const Pendiente(),
);

void main() {
  group('serialización', () {
    test('una tarea sobrevive la ida y la vuelta a JSON sin perder nada', () {
      final original = ejemplo(
        estado: Completada(DateTime.utc(2026, 8, 12, 20)),
      );

      final texto = jsonEncode(original.toJson());
      final vuelta = Tarea.fromJson(jsonDecode(texto) as Map<String, dynamic>);

      expect(vuelta, equals(original));
    });

    test('una tarea sin la clave descripcion se lee sin descripción', () {
      final json = ejemplo().toJson()..remove('descripcion');
      expect(Tarea.fromJson(json).descripcion, isNull);
    });

    test('una tarea sin título dice QUÉ campo falló', () {
      final json = ejemplo().toJson()..remove('titulo');

      expect(
        () => Tarea.fromJson(json),
        throwsA(isA<CampoInvalido>().having((e) => e.campo, 'campo', 'titulo')),
      );
    });

    test('una fecha que no es ISO 8601 se rechaza', () {
      final json = ejemplo().toJson()..['creadoEn'] = '10 de agosto';
      expect(() => Tarea.fromJson(json), throwsA(isA<CampoInvalido>()));
    });

    test('la hora se conserva en UTC y no se corre cinco horas', () {
      final json = ejemplo().toJson();
      expect(json['creadoEn'], '2026-08-10T19:05:00.000Z');
    });
  });

  group('igualdad', () {
    test('dos tareas con los mismos datos son iguales', () {
      expect(ejemplo(), equals(ejemplo()));
    });

    test('dos tareas con los mismos datos comparten hashCode', () {
      expect(ejemplo().hashCode, equals(ejemplo().hashCode));
      expect({ejemplo(), ejemplo()}.length, 1);
    });

    test('dos tareas con estados distintos NO son iguales', () {
      expect(
        ejemplo(estado: const Pendiente()),
        isNot(equals(ejemplo(estado: EnProgreso(DateTime.utc(2026, 8, 11))))),
      );
    });

    test('copyWith cambia solo lo que se le pasa', () {
      final original = ejemplo();
      final copia = original.copyWith(titulo: 'Otro título');

      expect(copia.titulo, 'Otro título');
      expect(copia.id, original.id);
      expect(copia.creadoEn, original.creadoEn);
    });
  });

  group('reglas de negocio', () {
    test('una tarea completada no se puede editar', () {
      expect(
        ejemplo(
          estado: Completada(DateTime.utc(2026, 8, 12, 20)),
        ).sePuedeEditar,
        isFalse,
      );
    });

    test('una tarea cancelada no entrega su recompensa', () {
      expect(
        ejemplo(
          estado: Cancelada(DateTime.utc(2026, 8, 11), 'cambió de prioridad'),
        ).puedeReclamarRecompensa,
        isFalse,
      );
    });

    test('una tarea cuya fecha límite ya pasó está vencida', () {
      final ahora = DateTime.utc(2026, 8, 20);
      expect(ejemplo().estaVencida(ahora), isTrue);
    });
  });
}
