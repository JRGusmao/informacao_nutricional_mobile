class Comentario {
  final int id;
  final String nomeUsuario;
  final String conteudo;
  final DateTime criadoEm;

  Comentario({
    required this.id,
    required this.nomeUsuario,
    required this.conteudo,
    required this.criadoEm,
  });

  factory Comentario.fromJson(Map<String, dynamic> json) {
    return Comentario(
      id: json['id'] as int,
      nomeUsuario: json['nomeUsuario'] as String,
      conteudo: json['conteudo'] as String,
      criadoEm: DateTime.parse(json['criadoEm'] as String),
    );
  }
}
