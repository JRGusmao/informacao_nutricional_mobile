import 'dart:convert';

import 'package:http/http.dart' as http;

/// Erro de comunicação com o back-end, com mensagem própria para o usuário.
class ErroApi implements Exception {
  final String mensagem;

  ErroApi(this.mensagem);

  @override
  String toString() => mensagem;
}

/// Converte a resposta HTTP em um mapa JSON, validando o código de status.
/// Os bytes são decodificados explicitamente como UTF-8 para preservar acentos.
Map<String, dynamic> lerJson(
  http.Response resposta, {
  List<int> statusAceitos = const [200],
}) {
  if (!statusAceitos.contains(resposta.statusCode)) {
    throw ErroApi('O servidor respondeu com erro ${resposta.statusCode}.');
  }
  return jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
}

/// Mensagem amigável para qualquer erro ocorrido ao chamar o back-end.
String descreverErro(Object erro) {
  if (erro is ErroApi) return erro.mensagem;
  return 'Sem conexão com o servidor. Verifique se os containers estão em execução.';
}
