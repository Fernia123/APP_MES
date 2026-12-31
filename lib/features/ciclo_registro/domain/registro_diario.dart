class RegistroDiario {
  final DateTime fecha;
  final bool huboSangrado;
  final double nivelEstres;
  final bool lhPositivo;
  final bool bbtSubidaConfirmada;
  final double flujoCervicalFertil;  // 0.0 (seco) a 1.0 (clara de huevo)
  final bool enDiaEstimadoFaseLutea; // Está en el día exacto de su media lútea
  final bool sexoSinProteccion;
  final bool huboOrgasmoReciente;    // Últimas 24h

  RegistroDiario({
    required this.fecha,
    this.huboSangrado = false,
    this.nivelEstres = 0.0,
    this.lhPositivo = false,
    this.bbtSubidaConfirmada = false,
    this.flujoCervicalFertil = 0.0,
    this.enDiaEstimadoFaseLutea = false,
    this.sexoSinProteccion = false,
    this.huboOrgasmoReciente = false,
  });
}