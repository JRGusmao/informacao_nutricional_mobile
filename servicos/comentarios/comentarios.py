"""Serviço de comentários do app Informação Nutricional.

Endpoints:
  GET  /                    informações do serviço
  GET  /comentarios         lista paginada por cursor (mais recentes primeiro)
         ?produto_id=1      produto cujos comentários serão listados (obrigatório)
         &ultimo_id=0       menor id já recebido (0 = primeira página)
         &tamanho=5         itens por página (1 a 50)
  POST /comentarios         cadastra um comentário (corpo JSON)
         {"produto_id": 1, "nome_usuario": "Fulano", "conteudo": "texto"}
"""
import os

import mysql.connector
from flask import Flask, jsonify, request

servico = Flask("comentarios")

DESCRICAO = "serviço de listagem e cadastro de comentários"
VERSAO = "1.0"
TAMANHO_MAXIMO = 50
LIMITE_CONTEUDO = 500
LIMITE_NOME = 120


def conexao_bd():
    return mysql.connector.connect(
        host=os.environ.get("BANCO_HOST", "banco"),
        user=os.environ.get("BANCO_USUARIO", "root"),
        password=os.environ["BANCO_SENHA"],
        database=os.environ.get("BANCO_NOME", "nutricao"),
    )


@servico.after_request
def liberar_cors(resposta):
    resposta.headers["Access-Control-Allow-Origin"] = "*"
    resposta.headers["Access-Control-Allow-Headers"] = "Content-Type"
    resposta.headers["Access-Control-Allow-Methods"] = "GET, POST, OPTIONS"
    return resposta


def _montar_comentario(linha):
    return {
        "id": linha["id"],
        "produtoId": linha["produto_id"],
        "nomeUsuario": linha["nome_usuario"],
        "conteudo": linha["conteudo"],
        "criadoEm": linha["criado_em"].isoformat(),
    }


@servico.get("/")
def info():
    return jsonify(descricao=DESCRICAO, versao=VERSAO)


@servico.get("/comentarios")
def listar_comentarios():
    try:
        produto_id = int(request.args["produto_id"])
        ultimo_id = int(request.args.get("ultimo_id", 0))
        tamanho = int(request.args.get("tamanho", 5))
    except (KeyError, ValueError):
        return jsonify(erro="parâmetros inválidos"), 400
    tamanho = max(1, min(TAMANHO_MAXIMO, tamanho))

    # Cursor decrescente: ultimo_id = 0 significa "sem limite superior".
    limite_superior = ultimo_id if ultimo_id > 0 else 2**31 - 1

    conexao = conexao_bd()
    try:
        cursor = conexao.cursor(dictionary=True)
        cursor.execute(
            "SELECT id, produto_id, nome_usuario, conteudo, criado_em "
            "FROM comentarios WHERE produto_id = %s AND id < %s "
            "ORDER BY id DESC LIMIT %s",
            (produto_id, limite_superior, tamanho + 1),
        )
        linhas = cursor.fetchall()
        cursor.close()
    finally:
        conexao.close()

    tem_mais = len(linhas) > tamanho
    itens = [_montar_comentario(l) for l in linhas[:tamanho]]
    return jsonify(itens=itens, tem_mais=tem_mais)


@servico.post("/comentarios")
def adicionar_comentario():
    dados = request.get_json(silent=True) or {}
    nome = str(dados.get("nome_usuario", "")).strip()
    conteudo = str(dados.get("conteudo", "")).strip()

    try:
        produto_id = int(dados.get("produto_id"))
    except (TypeError, ValueError):
        return jsonify(erro="produto_id inválido"), 400

    if not nome or len(nome) > LIMITE_NOME:
        return jsonify(erro="nome_usuario inválido"), 400
    if not conteudo or len(conteudo) > LIMITE_CONTEUDO:
        return jsonify(erro=f"conteudo deve ter de 1 a {LIMITE_CONTEUDO} caracteres"), 400

    conexao = conexao_bd()
    try:
        cursor = conexao.cursor(dictionary=True)
        cursor.execute("SELECT 1 FROM produtos WHERE id = %s", (produto_id,))
        if cursor.fetchone() is None:
            cursor.close()
            return jsonify(erro="produto não encontrado"), 404

        cursor.execute(
            "INSERT INTO comentarios (produto_id, nome_usuario, conteudo) VALUES (%s, %s, %s)",
            (produto_id, nome, conteudo),
        )
        conexao.commit()
        novo_id = cursor.lastrowid

        cursor.execute(
            "SELECT id, produto_id, nome_usuario, conteudo, criado_em FROM comentarios WHERE id = %s",
            (novo_id,),
        )
        comentario = _montar_comentario(cursor.fetchone())
        cursor.close()
    except mysql.connector.Error as erro:
        conexao.rollback()
        servico.logger.error(erro)
        return jsonify(erro="erro ao salvar o comentário"), 500
    finally:
        conexao.close()

    return jsonify(comentario), 201


if __name__ == "__main__":
    servico.run(host="0.0.0.0", port=5000)
