# App de tareas de estudio gamificada

Aplicación que convierte tus tareas de estudio en un juego: cada tarea
completada entrega una recompensa (XP y monedas). Resuelve el problema real de
olvidar pendientes y perder la constancia.

## El dominio

- `Tarea` — entidad principal. Identidad: `id`.
- `Reward` — objeto de valor: XP y monedas que se comparan por contenido.
- `EstadoTarea` — sellada: Pendiente · EnProgreso · Completada · Cancelada.

Decisión: freezed para `==`, `hashCode`, `toString` y `copyWith`, pero
`fromJson`/`toJson` escritos a mano con `CampoInvalido`, porque el generador
perdería el mensaje que dice el campo exacto del error.

## Cómo correrlo

Los archivos generados (`*.freezed.dart`) están en `.gitignore`, así que hay
que generarlos antes de probar:

    flutter pub get
    dart run build_runner build
    flutter test
    flutter run

## CI

GitHub Actions corre formato, análisis y las 18 pruebas en cada push.
