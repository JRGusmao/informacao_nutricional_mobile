class ControladorAutenticacao {
  // Simulação do estado de autenticação do usuário
  static bool estaLogado = false;
  static String nomeUsuarioAtual = "Usuario Teste";

  static void alternarLogin() {
    estaLogado = !estaLogado;
  }

  /// Identificador enviado ao back-end (curtidas e comentários).
  /// É nulo quando não há sessão iniciada.
  static String? get usuarioLogado => estaLogado ? nomeUsuarioAtual : null;
}
