import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../controlador/controlador_autenticacao.dart';
import '../modelos/comentarios.dart';
import '../modelos/produto.dart';
import '../modelos/receita.dart';
import '../servicos/cliente_http.dart';
import '../servicos/configuracao_api.dart';
import '../servicos/servico_comentarios.dart';
import '../servicos/servico_curtidas.dart';
import '../servicos/servico_produtos.dart';

/// Quantidade de comentários pedida ao back-end a cada página (lazy-loading).
const int comentariosPorPagina = 5;

class TelaDetalheProduto extends StatefulWidget {
  final Produto produto;

  const TelaDetalheProduto({Key? key, required this.produto}) : super(key: key);

  @override
  State<TelaDetalheProduto> createState() => _TelaDetalheProdutoState();
}

class _TelaDetalheProdutoState extends State<TelaDetalheProduto> {
  final TextEditingController _controladorTextoComentario =
      TextEditingController();
  final ScrollController _controladorRolagem = ScrollController();

  // Detalhe (receitas) vindo do serviço "produtos"
  List<Receita> _receitas = [];
  bool _carregandoDetalhe = true;
  String? _erroDetalhe;

  // Comentários paginados vindos do serviço "comentarios"
  final List<Comentario> _comentarios = [];
  int _ultimoIdComentario = 0; // cursor: menor id já recebido
  bool _temMaisComentarios = true;
  bool _carregandoComentarios = false;
  bool _enviandoComentario = false;
  String? _erroComentarios;

  @override
  void initState() {
    super.initState();
    _controladorRolagem.addListener(_aoRolar);
    Future.microtask(() {
      _carregarDetalhe();
      _carregarMaisComentarios();
    });
  }

  @override
  void dispose() {
    _controladorTextoComentario.dispose();
    _controladorRolagem.dispose();
    super.dispose();
  }

  // --- CARREGAMENTO DE DADOS ---

  Future<void> _carregarDetalhe() async {
    setState(() {
      _carregandoDetalhe = true;
      _erroDetalhe = null;
    });

    try {
      final detalhe = await ServicoProdutos.detalhar(
        widget.produto.id,
        usuario: ControladorAutenticacao.usuarioLogado,
      );
      if (!mounted) return;
      setState(() {
        _receitas = detalhe.receitas;
        widget.produto.curtidas = detalhe.curtidas;
        widget.produto.estaCurtido = detalhe.estaCurtido;
        _carregandoDetalhe = false;
      });
    } catch (erro) {
      if (!mounted) return;
      setState(() {
        _erroDetalhe = descreverErro(erro);
        _carregandoDetalhe = false;
      });
    }
  }

  void _aoRolar() {
    if (_erroComentarios != null) return;
    final posicao = _controladorRolagem.position;
    if (posicao.pixels >= posicao.maxScrollExtent - 150) {
      _carregarMaisComentarios();
    }
  }

  Future<void> _carregarMaisComentarios() async {
    if (_carregandoComentarios || !_temMaisComentarios) return;

    setState(() {
      _carregandoComentarios = true;
      _erroComentarios = null;
    });

    try {
      final pagina = await ServicoComentarios.listar(
        widget.produto.id,
        ultimoId: _ultimoIdComentario,
        tamanho: comentariosPorPagina,
      );
      if (!mounted) return;
      setState(() {
        _comentarios.addAll(pagina.itens);
        if (pagina.itens.isNotEmpty) _ultimoIdComentario = pagina.itens.last.id;
        _temMaisComentarios = pagina.temMais;
        _carregandoComentarios = false;
      });
    } catch (erro) {
      if (!mounted) return;
      setState(() {
        _erroComentarios = descreverErro(erro);
        _carregandoComentarios = false;
      });
    }
  }

  // --- AÇÕES ---

  Future<void> _adicionarComentario() async {
    final texto = _controladorTextoComentario.text.trim();
    final usuario = ControladorAutenticacao.usuarioLogado;
    if (texto.isEmpty || usuario == null || _enviandoComentario) return;

    setState(() => _enviandoComentario = true);

    try {
      final novo = await ServicoComentarios.adicionar(
        widget.produto.id,
        usuario,
        texto,
      );
      if (!mounted) return;
      setState(() {
        _comentarios.insert(0, novo); // o mais recente aparece no topo
        _controladorTextoComentario.clear();
        _enviandoComentario = false;
      });
      FocusScope.of(context).unfocus();
      _mostrarMensagem('Comentário publicado com sucesso!');
    } catch (erro) {
      if (!mounted) return;
      setState(() => _enviandoComentario = false);
      _mostrarMensagem(descreverErro(erro));
    }
  }

  Future<void> _alternarCurtida() async {
    final usuario = ControladorAutenticacao.usuarioLogado;
    if (usuario == null) {
      _mostrarMensagem('Faça login para curtir um alimento.');
      return;
    }

    final produto = widget.produto;
    final jaCurtido = produto.estaCurtido;
    setState(() {
      produto.estaCurtido = !jaCurtido;
      produto.curtidas += jaCurtido ? -1 : 1;
    });

    try {
      final resultado = jaCurtido
          ? await ServicoCurtidas.descurtir(produto.id, usuario)
          : await ServicoCurtidas.curtir(produto.id, usuario);
      if (!mounted) return;
      setState(() {
        produto.curtidas = resultado.quantidade;
        produto.estaCurtido = resultado.curtido;
      });
    } catch (erro) {
      if (!mounted) return;
      setState(() {
        produto.estaCurtido = jaCurtido;
        produto.curtidas += jaCurtido ? 1 : -1;
      });
      _mostrarMensagem(descreverErro(erro));
    }
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), duration: const Duration(seconds: 2)),
    );
  }

  // --- INTERFACE ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.produto.nome)),
      body: SingleChildScrollView(
        controller: _controladorRolagem,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _construirCabecalho(context),
            const Divider(height: 32),
            _construirTabelaNutricional(),
            const Divider(height: 32),
            _construirSecaoReceitas(),
            const Divider(height: 32),
            _construirSecaoComentarios(),
          ],
        ),
      ),
    );
  }

  // --- MÉTODOS MODULARES DE CONSTRUÇÃO DE INTERFACE ---

  Widget _construirCabecalho(BuildContext contexto) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            ConfiguracaoApi.urlImagem(widget.produto.imagem),
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            cacheWidth: 900,
            loadingBuilder: (_, filho, progresso) {
              if (progresso == null) return filho;
              return Container(
                height: 200,
                color: Colors.grey.shade200,
                child: const Center(child: CircularProgressIndicator()),
              );
            },
            errorBuilder: (_, __, ___) => Container(
              height: 200,
              color: Colors.grey.shade300,
              child: const Icon(
                Icons.broken_image,
                size: 50,
                color: Colors.grey,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                widget.produto.nome,
                style: Theme.of(contexto).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    widget.produto.estaCurtido
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: widget.produto.estaCurtido
                        ? Colors.red
                        : Colors.grey,
                  ),
                  onPressed: _alternarCurtida,
                ),
                Text(
                  '${widget.produto.curtidas}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            Chip(
              label: Text(widget.produto.categoria),
              visualDensity: VisualDensity.compact,
            ),
            Chip(
              label: Text(widget.produto.tipo),
              visualDensity: VisualDensity.compact,
              backgroundColor: widget.produto.tipo == 'Natural'
                  ? Colors.green.shade100
                  : Colors.orange.shade100,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          widget.produto.descricao,
          style: TextStyle(fontSize: 15, color: Colors.grey.shade800),
        ),
      ],
    );
  }

  Widget _construirTabelaNutricional() {
    final info = widget.produto.informacaoNutricional;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tabela Nutricional Completa (por 100g)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Table(
          border: TableBorder.all(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(8),
          ),
          children: [
            _construirLinhaTabela('Calorias', '${info.calorias} kcal'),
            _construirLinhaTabela('Carboidratos', '${info.carboidratos} g'),
            _construirLinhaTabela('Proteínas', '${info.proteinas} g'),
            _construirLinhaTabela('Gorduras Totais', '${info.gorduras} g'),
            _construirLinhaTabela('Fibras Alimentares', '${info.fibras} g'),
            _construirLinhaTabela('Sódio', '${info.sodio} mg'),
            if (info.vitaminas != null)
              ...info.vitaminas!.entries.map(
                (item) => _construirLinhaTabela(item.key, item.value),
              ),
          ],
        ),
      ],
    );
  }

  TableRow _construirLinhaTabela(String rotulo, String valor) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: Text(
            rotulo,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: Text(valor, textAlign: TextAlign.right),
        ),
      ],
    );
  }

  Widget _construirSecaoReceitas() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Receitas Sugeridas',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (_carregandoDetalhe)
          const Center(child: CircularProgressIndicator())
        else if (_erroDetalhe != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_erroDetalhe!, style: const TextStyle(color: Colors.red)),
              TextButton(
                onPressed: _carregarDetalhe,
                child: const Text('Tentar novamente'),
              ),
            ],
          )
        else if (_receitas.isEmpty)
          const Text(
            'Nenhuma receita cadastrada para este produto.',
            style: TextStyle(color: Colors.grey),
          )
        else
          ..._receitas.map(
            (receita) => Card(
              color: Colors.green.shade50,
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            receita.titulo,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.timer_outlined,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              receita.tempoPreparo,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Ingredientes:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    ...receita.ingredientes.map(
                      (ingrediente) => Padding(
                        padding: const EdgeInsets.only(left: 8.0, bottom: 2.0),
                        child: Text('• $ingrediente'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Modo de Preparo:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    ...receita.instrucoes.asMap().entries.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(left: 8.0, bottom: 2.0),
                        child: Text('${item.key + 1}. ${item.value}'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _construirSecaoComentarios() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Comentários da Comunidade',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ControladorAutenticacao.estaLogado
            ? _construirCampoEnvioComentario()
            : _construirAvisoLogin(),
        const SizedBox(height: 16),
        _construirListaComentarios(),
        _construirRodapeComentarios(),
      ],
    );
  }

  Widget _construirCampoEnvioComentario() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controladorTextoComentario,
            maxLength: 500,
            decoration: InputDecoration(
              labelText: 'Escreva um comentário...',
              hintText: 'O que achou deste alimento?',
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _enviandoComentario
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.green),
                onPressed: _adicionarComentario,
              ),
      ],
    );
  }

  Widget _construirAvisoLogin() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        border: Border.all(color: Colors.amber.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        children: [
          Icon(Icons.lock_outline, color: Colors.amber),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Faça login na tela inicial para publicar um comentário.',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirListaComentarios() {
    if (_comentarios.isEmpty) {
      // Enquanto carrega ou em caso de erro, o rodapé já informa a situação.
      if (_carregandoComentarios || _erroComentarios != null) {
        return const SizedBox.shrink();
      }
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          'Nenhum comentário ainda. Seja o primeiro a comentar!',
          style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
        ),
      );
    }

    final formatoData = DateFormat('dd/MM/yyyy HH:mm');

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _comentarios.length,
      separatorBuilder: (_, __) => const Divider(height: 16),
      itemBuilder: (contexto, indice) {
        final comentario = _comentarios[indice];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: Colors.green.shade100,
            child: Text(
              comentario.nomeUsuario.isNotEmpty
                  ? comentario.nomeUsuario[0].toUpperCase()
                  : 'U',
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(
            comentario.nomeUsuario,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comentario.conteudo,
                  style: const TextStyle(color: Colors.black),
                ),
                const SizedBox(height: 2),
                Text(
                  formatoData.format(comentario.criadoEm),
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Estado do carregamento paginado dos comentários (lazy-loading).
  Widget _construirRodapeComentarios() {
    if (_carregandoComentarios) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_erroComentarios != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_erroComentarios!, style: const TextStyle(color: Colors.red)),
          TextButton(
            onPressed: _carregarMaisComentarios,
            child: const Text('Tentar novamente'),
          ),
        ],
      );
    }

    if (_temMaisComentarios) {
      return Center(
        child: TextButton(
          onPressed: _carregarMaisComentarios,
          child: const Text('Carregar mais comentários'),
        ),
      );
    }

    return const SizedBox(height: 8);
  }
}
