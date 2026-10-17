import 'dart:convert';

import 'package:http/http.dart' as http;

import '../modelos/comentarios.dart';
import '../modelos/pagina.dart';
import 'cliente_http.dart';
import 'configuracao_api.dart';

/// Acesso ao serviço "comentarios" (container Docker + banco MySQL).
class ServicoComentarios {
  /// Busca uma página de comentários (mais recentes primeiro).
  /// [ultimoId] é o menor id já recebido; 0 pede a primeira página.
  static Future<Pagina<Comentario>> listar(
    int produtoId, {
    int ultimoId = 0,
    int tamanho = 5,
  }) async {
    final uri = Uri.parse('${ConfiguracaoApi.urlComentarios}/comentarios').replace(
      queryParameters: {
        'produto_id': '$produtoId',
        'ultimo_id': '$ultimoId',
        'tamanho': '$tamanho',
      },
    );

    final json = lerJson(await http.get(uri).timeout(ConfiguracaoApi.limiteTempo));

    return Pagina<Comentario>(
      itens: (json['itens'] as List)
          .map((item) => Comentario.fromJson(item as Map<String, dynamic>))
          .toList(),
      temMais: json['tem_mais'] as bool,
    );
  }

  /// Publica um comentário e devolve o registro criado no banco.
  static Future<Comentario> adicionar(
    int produtoId,
    String nomeUsuario,
    String conteudo,
  ) async {
    final resposta = await http
        .post(
          Uri.parse('${ConfiguracaoApi.urlComentarios}/comentarios'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'produto_id': produtoId,
            'nome_usuario': nomeUsuario,
            'conteudo': conteudo,
          }),
        )
        .timeout(ConfiguracaoApi.limiteTempo);

    return Comentario.fromJson(lerJson(resposta, statusAceitos: const [201]));
  }
}
