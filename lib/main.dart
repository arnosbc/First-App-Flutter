import 'package:flutter/material.dart';

import 'package:my_frist_app/features/tasks/data/tareas_locales.dart';
import 'package:my_frist_app/features/tasks/domain/task.dart';

void main() => runApp(const MiApp());

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Tareas',
    theme: ThemeData(colorSchemeSeed: Colors.indigo),
    home: const PantallaTareas(),
  );
}

class PantallaTareas extends StatefulWidget {
  const PantallaTareas({super.key});

  @override
  State<PantallaTareas> createState() => _PantallaTareasState();
}

class _PantallaTareasState extends State<PantallaTareas> {
  // `late final` en el campo: el Future se crea UNA vez.
  // Crearlo dentro de build() lo relanza en cada reconstrucción, y esa es la
  // causa del 90 % de los FutureBuilder que parpadean sin parar.
  late final Future<List<Tarea>> _tareas = TareasLocales().obtenerTodos();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tareas')),
    body: FutureBuilder<List<Tarea>>(
      future: _tareas,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          // El mensaje de CampoInvalido dice el campo. Aquí se ve por qué
          // valió la pena escribirlo.
          return Center(child: Text('No se pudo leer:\n${snapshot.error}'));
        }

        final tareas = snapshot.data ?? const <Tarea>[];
        return ListView.separated(
          itemCount: tareas.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final tarea = tareas[i];
            return ListTile(
              title: Text(tarea.titulo),
              subtitle: Text(
                '${tarea.estado.etiqueta} · ${tarea.recompensa.xp} XP',
              ),
              trailing: tarea.puedeReclamarRecompensa
                  ? const Icon(Icons.check_circle_outline)
                  : null,
            );
          },
        );
      },
    ),
  );
}
