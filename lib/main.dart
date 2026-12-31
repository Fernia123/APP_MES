import 'features/ciclo_registro/domain/registro_diario.dart';
import 'features/prediccion_ml/data/ml_local_engine.dart';
import 'features/prediccion_ml/domain/pesos_modelo.dart';

void main() {
  final pesos = PesosModelo();
  final motor = MlLocalEngine(pesos);

  // Escenario 1: Día esperado con biomarcadores positivos
  final hoy = RegistroDiario(
    fecha: DateTime.now(),
    lhPositivo: true,
    bbtSubidaConfirmada: true,
    flujoCervicalFertil: 0.8,
    enDiaEstimadoFaseLutea: true,
    huboOrgasmoReciente: true,
    nivelEstres: 0.0,
  );

  final prob = motor.predecirProbabilidadInicio(hoy);
  print('Probabilidad de inicio hoy: ${(prob * 100).toStringAsFixed(2)}%');

  // Escenario 2: Día 2 de sangrado, se corta y hay estrés extremo
  final corte = motor.evaluarCorteSangrado(estresHoy: 1.0, diaDeSangrado: 2);
  print('Análisis de corte: $corte');
}
