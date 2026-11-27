/// Formata um valor em centavos como "US$ 12.50".
///
/// Usa apenas inteiros, sem arredondamentos de ponto flutuante.
String formatarCentavos(int centavos) {
  final sinal = centavos < 0 ? '-' : '';
  final absoluto = centavos.abs();
  final inteiros = absoluto ~/ 100;
  final resto = (absoluto % 100).toString().padLeft(2, '0');
  return '${sinal}US\$ $inteiros.$resto';
}
