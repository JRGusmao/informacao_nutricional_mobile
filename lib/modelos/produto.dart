import 'informacao_nutricional.dart';
import 'receita.dart';

class Produto {
  final int id;
  final String nome;
  final String tipo; // Natural | Industrializado
  final String categoria;
  final String imagem; // nome do arquivo, servido pelo container "arquivos"
  final String descricao;
  final InformacaoNutricional informacaoNutricional;
  final List<Receita> receitas; // só vem preenchida no detalhe do produto
  int curtidas;
  bool estaCurtido;

  Produto({
    required this.id,
    required this.nome,
    required this.tipo,
    required this.categoria,
    required this.imagem,
    required this.descricao,
    required this.informacaoNutricional,
    this.receitas = const [],
    this.curtidas = 0,
    this.estaCurtido = false,
  });

  factory Produto.fromJson(Map<String, dynamic> json) {
    final receitasJson = (json['receitas'] as List?) ?? const [];

    return Produto(
      id: json['id'] as int,
      nome: json['nome'] as String,
      tipo: json['tipo'] as String,
      categoria: json['categoria'] as String,
      imagem: json['imagem'] as String,
      descricao: json['descricao'] as String,
      curtidas: (json['curtidas'] as int?) ?? 0,
      estaCurtido: (json['estaCurtido'] as bool?) ?? false,
      informacaoNutricional: InformacaoNutricional.fromJson(
        json['informacaoNutricional'] as Map<String, dynamic>,
      ),
      receitas: receitasJson
          .map((item) => Receita.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
