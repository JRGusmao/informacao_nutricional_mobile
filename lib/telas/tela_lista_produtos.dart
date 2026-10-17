import 'package:flutter/material.dart';

import '../controlador/controlador_autenticacao.dart';
import '../modelos/produto.dart';
import '../servicos/cliente_http.dart';
import '../servicos/configuracao_api.dart';
import '../servicos/servico_curtidas.dart';
import '../servicos/servico_produtos.dart';
import 'tela_detalhe_produtos.dart';

/// Quantidade de produtos pedida ao back-end a cada página (lazy-loading).
const int tamanhoPagina = 4;

class TelaListaProdutos extends StatefulWidget {
  const TelaListaProdutos({Key? key}) : super(key: key);

  @override
  State<TelaListaProdutos> createState() => _TelaListaProdutosState();
}

class _TelaListaProdutosState extends State<TelaListaProdutos> {
  final List<Produto> _produtos = [];
  final ScrollController _controladorRolagem = ScrollController();
  final TextEditingController _controladorBusca = TextEditingController();

  int _ultimoId = 0; // cursor: último id recebido do back-end
  bool _temMais = true;
  bool _carregando = false;
  String? _erro;
  String _busca = '';
  String _tipo = ''; // '' = todos | 'Natural' | 'Industrializado'

  // Muda a cada recarga; respostas de uma busca anterior são descartadas.
  int _geracao = 0;

  @override
  void initState() {
    super.initState();
    _controladorRolagem.addListener(_aoRolar);
    Future.microtask(_carregarMais);
  }

  @override
  void dispose() {
    _controladorRolagem.dispose();
    _controladorBusca.dispose();
    super.dispose();
  }

  // --- LAZY-LOADING ---

  void _aoRolar() {
    if (_erro != null) return; // após um erro, só o botão "Tentar novamente" recarrega
    final posicao = _controladorRolagem.position;
    if (posicao.pixels >= posicao.maxScrollExtent - 200) {
      _carregarMais();
    }
  }

  Future<void> _carregarMais() async {
    if (_carregando || !_temMais) return;

    final geracao = _geracao;
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final pagina = await ServicoProdutos.listar(
        ultimoId: _ultimoId,
        tamanho: tamanhoPagina,
        busca: _busca,
        tipo: _tipo,
        usuario: ControladorAutenticacao.usuarioLogado,
      );
      if (!mounted || geracao != _geracao) return;

      setState(() {
        _produtos.addAll(pagina.itens);
        if (pagina.itens.isNotEmpty) _ultimoId = pagina.itens.last.id;
        _temMais = pagina.temMais;
        _carregando = false;
      });
      _preencherTelaSeNecessario();
    } catch (erro) {
      if (!mounted || geracao != _geracao) return;
      setState(() {
        _erro = descreverErro(erro);
        _carregando = false;
      });
    }
  }

  /// Se a lista ainda não ocupa a tela inteira não há o que rolar,
  /// então o próximo trecho precisa ser pedido sem depender do scroll.
  void _preencherTelaSeNecessario() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controladorRolagem.hasClients) return;
      if (_temMais &&
          !_carregando &&
          _erro == null &&
          _controladorRolagem.position.maxScrollExtent <= 0) {
        _carregarMais();
      }
    });
  }

  /// Volta ao início da lista, mantendo busca e filtro atuais.
  Future<void> _recarregar() async {
    _geracao++;
    setState(() {
      _produtos.clear();
      _ultimoId = 0;
      _temMais = true;
      _carregando = false;
      _erro = null;
    });
    await _carregarMais();
  }

  void _aplicarBusca(String texto) {
    _busca = texto.trim();
    _recarregar();
  }

  void _selecionarTipo(String tipo) {
    if (_tipo == tipo) return;
    _tipo = tipo;
    _recarregar();
  }

  // --- CURTIDAS ---

  Future<void> _alternarCurtida(Produto produto) async {
    final usuario = ControladorAutenticacao.usuarioLogado;
    if (usuario == null) {
      _mostrarMensagem('Faça login para curtir um alimento.');
      return;
    }

    final jaCurtido = produto.estaCurtido;
    // Atualiza a tela na hora e confirma (ou desfaz) conforme a resposta do back-end.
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
      appBar: AppBar(
        title: const Text('Informações Nutricionais'),
        actions: [
          // Botão de Login / Logout na Tela Principal
          TextButton.icon(
            onPressed: () {
              setState(() {
                ControladorAutenticacao.alternarLogin();
              });

              _mostrarMensagem(
                ControladorAutenticacao.estaLogado
                    ? 'Sessão iniciada como ${ControladorAutenticacao.nomeUsuarioAtual}!'
                    : 'Sessão encerrada.',
              );

              // As curtidas exibidas dependem do usuário: busca de novo no back-end.
              _recarregar();
            },
            icon: Icon(
              ControladorAutenticacao.estaLogado ? Icons.logout : Icons.login,
              color: Colors.white,
            ),
            label: Text(
              ControladorAutenticacao.estaLogado ? 'Sair' : 'Entrar',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _construirBusca(),
          _construirFiltros(),
          Expanded(child: _construirLista()),
        ],
      ),
    );
  }

  Widget _construirBusca() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: TextField(
        controller: _controladorBusca,
        textInputAction: TextInputAction.search,
        onSubmitted: _aplicarBusca,
        decoration: InputDecoration(
          hintText: 'Buscar alimento pelo nome...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _busca.isEmpty && _controladorBusca.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controladorBusca.clear();
                    _aplicarBusca('');
                  },
                ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
      ),
    );
  }

  Widget _construirFiltros() {
    const opcoes = {
      '': 'Todos',
      'Natural': 'Naturais',
      'Industrializado': 'Industrializados',
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: opcoes.entries.map((opcao) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(opcao.value),
              selected: _tipo == opcao.key,
              onSelected: (_) => _selecionarTipo(opcao.key),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _construirLista() {
    if (_produtos.isEmpty && _carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_produtos.isEmpty && _erro != null) {
      return _construirErro();
    }

    if (_produtos.isEmpty && !_temMais) {
      return const Center(child: Text('Nenhum produto encontrado.'));
    }

    return RefreshIndicator(
      onRefresh: _recarregar,
      child: ListView.builder(
        controller: _controladorRolagem,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: _produtos.length + 1, // +1: rodapé com o estado do carregamento
        itemBuilder: (contexto, indice) {
          if (indice < _produtos.length) {
            return _construirCartao(contexto, _produtos[indice]);
          }
          return _construirRodape();
        },
      ),
    );
  }

  Widget _construirErro() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(_erro ?? '', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _carregarMais,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirRodape() {
    if (_carregando) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_erro != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Text(_erro!, textAlign: TextAlign.center),
            TextButton(onPressed: _carregarMais, child: const Text('Tentar novamente')),
          ],
        ),
      );
    }

    if (!_temMais) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            'Você chegou ao fim da lista.',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return const SizedBox(height: 24);
  }

  Widget _construirCartao(BuildContext contexto, Produto produto) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            contexto,
            MaterialPageRoute(
              builder: (_) => TelaDetalheProduto(produto: produto),
            ),
          );
          // O detalhe pode ter alterado as curtidas deste produto.
          if (mounted) setState(() {});
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  ConfiguracaoApi.urlImagem(produto.imagem),
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  cacheWidth: 240, // decodifica em tamanho reduzido: economiza memória
                  loadingBuilder: (_, filho, progresso) {
                    if (progresso == null) return filho;
                    return Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => Container(
                    width: 80,
                    height: 80,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      produto.nome,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${produto.categoria} • ${produto.tipo}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _construirItemResumo(
                            '${produto.informacaoNutricional.calorias} kcal',
                            'Calorias',
                          ),
                          _construirItemResumo(
                            '${produto.informacaoNutricional.carboidratos}g',
                            'Carb',
                          ),
                          _construirItemResumo(
                            '${produto.informacaoNutricional.proteinas}g',
                            'Prot',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      produto.estaCurtido
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: produto.estaCurtido ? Colors.red : Colors.grey,
                    ),
                    onPressed: () => _alternarCurtida(produto),
                  ),
                  Text(
                    '${produto.curtidas}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirItemResumo(String valor, String rotulo) {
    return Column(
      children: [
        Text(
          valor,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
        Text(rotulo, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}
