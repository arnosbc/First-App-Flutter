/// Error de dominio cuando un campo del JSON falta o es inválido.
///
/// Carga [campo] para que quien depure sepa QUÉ se rompió,
/// no solo que algo se rompió.
class CampoInvalido implements Exception {
  const CampoInvalido(this.campo, this.mensaje, [this.valor]);

  final String campo;
  final String mensaje;
  final Object? valor;

  @override
  String toString() => 'CampoInvalido($campo): $mensaje';
}

String leerTexto(Map<String, dynamic> json, String campo) {
  final valor = json[campo];
  if (valor is! String) {
    throw CampoInvalido(campo, 'se esperaba un texto', valor);
  }
  return valor;
}

String? leerTextoOpcional(Map<String, dynamic> json, String campo) {
  final valor = json[campo];
  if (valor == null) return null;
  return leerTexto(json, campo);
}

int leerEntero(Map<String, dynamic> json, String campo) {
  final valor = json[campo];
  if (valor is! int) {
    throw CampoInvalido(campo, 'se esperaba un entero', valor);
  }
  return valor;
}

Map<String, dynamic> leerMapa(Map<String, dynamic> json, String campo) {
  final valor = json[campo];
  if (valor is! Map<String, dynamic>) {
    throw CampoInvalido(campo, 'se esperaba un objeto', valor);
  }
  return valor;
}

DateTime leerFecha(Map<String, dynamic> json, String campo) {
  final valor = json[campo];
  if (valor is! String) {
    throw CampoInvalido(campo, 'se esperaba una fecha', valor);
  }
  final fecha = DateTime.tryParse(valor);
  if (fecha == null) {
    throw CampoInvalido(campo, '"$valor" no es una fecha ISO 8601', valor);
  }
  return fecha;
}
