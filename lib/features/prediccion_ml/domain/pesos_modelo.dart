class PesosModelo {
  // Pesos para predicir el INICIO de mentruación (pueden volverse negativos con los datos ingresados)
  double biasInicio;
  double wLh;
  double wBbt;
  double wFlujoCervical;
  double wFaseLutea;
  double wOrgasmo; // Positivos = adelanta | Negativo = retrasar
  double wEstres; // Negativo = retraso | Positivo = adelnta (si aplica)

  // PESOS PARA PREDCIR CORTE / PAUSA durante el sangrado
  double biasCorte;
  double wCorteEstres;
  double wCorteDiaCiclo;

  final double learningRate;

  PesosModelo ({
    this.biasInicio = -0.4,
    this.wLh = 3.5,
    this.wBbt = 2.8,
    this.wFlujoCervical = 1.2,
    this.wFaseLutea = 1.5,
    this.wOrgasmo = 0.6,
    this.wEstres = -2.0,
    this.biasCorte = -1.5,
    this.wCorteEstres = 4.2,
    this.wCorteDiaCiclo = -0.5,
    this.learningRate = 0.08,
  });

  // Convierte los pesos a JSON para guardarlos o enviarlos al backend
  Map<String, dynamic> toJson() => {
    'bias_inicio' : biasInicio,
    'w_lh': wLh,
    'w_bbt': wBbt,
    'w_flujo_cervical': wFlujoCervical,
    'w_fase_lutea': wFaseLutea,
    'w_orgasmo': wOrgasmo,
    'w_estres': wEstres,
    'bias_corte': biasCorte,
    'w_corte_estres': wCorteEstres,
    'w_corte_dia_ciclo': wCorteDiaCiclo,
  };
}
