/// Uma página de resultados vinda do back-end (usada no lazy-loading).
class Pagina<T> {
  final List<T> itens;
  final bool temMais;

  const Pagina({required this.itens, required this.temMais});
}
