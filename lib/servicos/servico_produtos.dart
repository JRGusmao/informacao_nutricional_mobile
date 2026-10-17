import 'package:http/http.dart' as http;

import '../modelos/pagina.dart';
import '../modelos/produto.dart';
import 'cliente_http.dart';
import 'configuracao_api.dart';

/// Acesso ao serviço "produtos" (container Docker + banco MySQL).
class ServicoProdutos {
  /// Busca uma página de produtos a partir do cursor [ultimoId] (lazy-loading).
  static Future<Pagina<Produto>> listar({
    int ultimoId = 0,
    int tamanho = 4,
    String busca = '',
    String tipo = '',
    String? usuario,
  }) async {
    final uri = Uri.parse('${ConfiguracaoApi.urlProdutos}/produtos').replace(
      queryParameters: {
        'ultimo_id': '$ultimoId',
        'tamanho': '$tamanho',
        if (busca.isNotEmpty) 'busca': busca,
        if (tipo.isNotEmpty) 'tipo': tipo,
        if (usuario != null) 'usuario': usuario,
      },
    );

    final json = lerJson(await http.get(uri).timeout(ConfiguracaoApi.limiteTempo));

    return Pagina<Produto>(
      itens: (json['itens'] as List)
          .map((item) => Produto.fromJson(item as Map<String, dynamic>))
          .toList(),
      temMais: json['tem_mais'] as bool,
    );
  }

  /// Busca o detalhe completo de um produto (inclui as receitas).
  static Future<Produto> detalhar(int id, {String? usuario}) async {
    final uri = Uri.parse('${ConfiguracaoApi.urlProdutos}/produtos/$id').replace(
      queryParameters: {if (usuario != null) 'usuario': usuario},
    );

    final json = lerJson(await http.get(uri).timeout(ConfiguracaoApi.limiteTempo));
    return Produto.fromJson(json);
  }
}
