import 'dart:convert';

import 'package:http/http.dart' as http;

import 'cliente_http.dart';
import 'configuracao_api.dart';

/// Resultado de curtir/descurtir: contagem atualizada vinda do banco.
class ResultadoCurtida {
  final int quantidade;
  final bool curtido;

  const ResultadoCurtida({required this.quantidade, required this.curtido});

  factory ResultadoCurtida.fromJson(Map<String, dynamic> json) {
    return ResultadoCurtida(
      quantidade: json['quantidade'] as int,
      curtido: json['curtido'] as bool,
    );
  }
}

/// Acesso ao serviço "curtidas" (container Docker + banco MySQL).
class ServicoCurtidas {
  static Future<ResultadoCurtida> curtir(int produtoId, String usuario) async {
    final resposta = await http
        .post(
          Uri.parse('${ConfiguracaoApi.urlCurtidas}/curtidas'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'produto_id': produtoId, 'usuario': usuario}),
        )
        .timeout(ConfiguracaoApi.limiteTempo);

    return ResultadoCurtida.fromJson(lerJson(resposta, statusAceitos: const [201]));
  }

  static Future<ResultadoCurtida> descurtir(int produtoId, String usuario) async {
    final uri = Uri.parse('${ConfiguracaoApi.urlCurtidas}/curtidas/$produtoId')
        .replace(queryParameters: {'usuario': usuario});

    final resposta = await http.delete(uri).timeout(ConfiguracaoApi.limiteTempo);
    return ResultadoCurtida.fromJson(lerJson(resposta));
  }
}
