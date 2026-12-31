import 'dart:math';
import '../../ciclo_registro/domain/registro_diario.dart';
import '../domain/pesos_modelo.dart';

enum EstadoSangrado {sangradoActivo, pausaEstres, finProbable }

class MlLocalEngine {
  final PesosModelo pesos;
  
  MlLocalEngine(this.pesos);

  //funcion Sigmoide: convierte suma en probabilidad (0.0 |1.0)
  double _sigmoid(double z){
    //Formula de calulo para el perido
    return 1.0 / (1.0 + exp(-z));
  }


  //Mantiene los pesos dentro de un rango seguro (clipping)
  double _clip(double valor, double minVal, double maxVal) {
    return valor.clamp(minVal, maxVal).toDouble();
  }

  /// 1. Predice la probabilidad (0% a 100%) de que INICIE la menstruación hoy
  double predecirProbabilidadInicio(
    RegistroDiario hoy, {
    bool huboSexoSinProteccionAyer = false,
  }) {
    // Filtro de ruido: si hubo sexo sin protección ayer, ignoramos el flujo
    final double flujoEfectivo =
        huboSexoSinProteccionAyer ? 0.0 : hoy.flujoCervicalFertil;

    final double z = pesos.biasInicio +
        (pesos.wLh * (hoy.lhPositivo ? 1.0 : 0.0)) +
        (pesos.wBbt * (hoy.bbtSubidaConfirmada ? 1.0 : 0.0)) +
        (pesos.wFlujoCervical * flujoEfectivo) +
        (pesos.wFaseLutea * (hoy.enDiaEstimadoFaseLutea ? 1.0 : 0.0)) +
        (pesos.wOrgasmo * (hoy.huboOrgasmoReciente ? 1.0 : 0.0)) +
        (pesos.wEstres * hoy.nivelEstres);

    return _sigmoid(z);
  }

  /// 2. Evalúa si una ausencia de sangre en pleno ciclo es FIN o PAUSA por estrés
  Map<String, dynamic> evaluarCorteSangrado({
    required double estresHoy,
    required int diaDeSangrado,
  }) {
    final double z = pesos.biasCorte +
        (pesos.wCorteEstres * estresHoy) +
        (pesos.wCorteDiaCiclo * diaDeSangrado);

    final double probPausa = _sigmoid(z);
    final EstadoSangrado estado = probPausa >= 0.65
        ? EstadoSangrado.pausaEstres
        : EstadoSangrado.finProbable;

    return {
      'probabilidad_pausa_pct': (probPausa * 100).toStringAsFixed(1),
      'estado': estado,
    };
  }

  /// 3. Aprende del error real (Descenso de gradiente) y actualiza los pesos
  void aprenderDeResultadoReal(
    RegistroDiario dia, {
    required bool bajoRealmente,
    bool huboSexoSinProteccionAyer = false,
  }) {
    final double yReal = bajoRealmente ? 1.0 : 0.0;
    final double yPred = predecirProbabilidadInicio(
      dia,
      huboSexoSinProteccionAyer: huboSexoSinProteccionAyer,
    );
    final double error = yReal - yPred;
    final double lr = pesos.learningRate;

    // Actualización de pesos con límites de seguridad (permite cruzar a negativo)
    pesos.biasInicio = _clip(pesos.biasInicio + lr * error, -8.0, 2.0);
    pesos.wLh = _clip(pesos.wLh + lr * error * (dia.lhPositivo ? 1.0 : 0.0), 0.5, 6.0);
    pesos.wBbt = _clip(pesos.wBbt + lr * error * (dia.bbtSubidaConfirmada ? 1.0 : 0.0), 0.5, 5.0);
    
    // Estos pesos sí pueden invertirse libremente de positivo a negativo
    pesos.wOrgasmo = _clip(
      pesos.wOrgasmo + lr * error * (dia.huboOrgasmoReciente ? 1.0 : 0.0),
      -1.5,
      1.5,
    );
    pesos.wEstres = _clip(
      pesos.wEstres + lr * error * dia.nivelEstres,
      -4.0,
      4.0,
    );
  }
}