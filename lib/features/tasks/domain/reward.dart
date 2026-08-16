import 'package:my_frist_app/core/json.dart';

/// Recompensa que recibe el usuario al completar una tarea.
///
/// Es un objeto de valor: dos recompensas con los mismos puntos de XP
/// y monedas representan el mismo valor.
class Reward {
  const Reward({required this.xp, required this.monedas});

  factory Reward.fromJson(Map<String, dynamic> json) =>
      Reward(xp: leerEntero(json, 'xp'), monedas: leerEntero(json, 'monedas'));

  final int xp;
  final int monedas;

  Map<String, dynamic> toJson() => {'xp': xp, 'monedas': monedas};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Reward && other.xp == xp && other.monedas == monedas;

  @override
  int get hashCode => Object.hash(xp, monedas);

  @override
  String toString() => 'Recompensa($xp XP, $monedas monedas)';
}
