/// Endereços dos serviços do back-end (cada um roda em um container Docker).
///
/// O valor padrão funciona no emulador Android, onde 10.0.2.2 é a máquina que
/// executa os containers. Em outros ambientes, informe o endereço ao executar:
///
///   Celular físico:  flutter run --dart-define=API_HOST=http://192.168.0.10
///   Navegador:       flutter run -d chrome --dart-define=API_HOST=http://localhost
class ConfiguracaoApi {
  static const String host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'http://10.0.2.2',
  );

  static const String urlProdutos = '$host:5001';
  static const String urlComentarios = '$host:5002';
  static const String urlCurtidas = '$host:5003';
  static const String urlArquivos = '$host:5005';

  static const Duration limiteTempo = Duration(seconds: 10);

  /// URL de uma imagem servida pelo container "arquivos" (nginx).
  static String urlImagem(String arquivo) => '$urlArquivos/$arquivo';
}
