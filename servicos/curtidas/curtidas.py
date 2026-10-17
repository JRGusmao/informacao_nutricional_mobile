"""Serviço de curtidas do app Informação Nutricional.

Endpoints:
  GET    /                         informações do serviço
  GET    /curtidas/<produto_id>    quantidade de curtidas do produto
  POST   /curtidas                 curte (corpo JSON: {"produto_id": 1, "usuario": "Fulano"})
  DELETE /curtidas/<produto_id>?usuario=Fulano   remove a curtida do usuário
Todas as respostas de escrita devolvem a contagem atualizada.
"""
import os

import mysql.connector
from flask import Flask, jsonify, request

servico = Flask("curtidas")

DESCRICAO = "serviço de cadastro e contagem de curtidas"
VERSAO = "1.0"
LIMITE_USUARIO = 120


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
    resposta.headers["Access-Control-Allow-Methods"] = "GET, POST, DELETE, OPTIONS"
    return resposta


def _contar(cursor, produto_id):
    cursor.execute("SELECT COUNT(*) AS quantidade FROM curtidas WHERE produto_id = %s", (produto_id,))
    return cursor.fetchone()["quantidade"]


@servico.get("/")
def info():
    return jsonify(descricao=DESCRICAO, versao=VERSAO)


@servico.get("/curtidas/<int:produto_id>")
def quantidade_curtidas(produto_id):
    conexao = conexao_bd()
    try:
        cursor = conexao.cursor(dictionary=True)
        quantidade = _contar(cursor, produto_id)
        cursor.close()
    finally:
        conexao.close()
    return jsonify(quantidade=quantidade)


@servico.post("/curtidas")
def curtir():
    dados = request.get_json(silent=True) or {}
    usuario = str(dados.get("usuario", "")).strip()
    try:
        produto_id = int(dados.get("produto_id"))
    except (TypeError, ValueError):
        return jsonify(erro="produto_id inválido"), 400
    if not usuario or len(usuario) > LIMITE_USUARIO:
        return jsonify(erro="usuario inválido"), 400

    conexao = conexao_bd()
    try:
        cursor = conexao.cursor(dictionary=True)
        cursor.execute("SELECT 1 FROM produtos WHERE id = %s", (produto_id,))
        if cursor.fetchone() is None:
            cursor.close()
            return jsonify(erro="produto não encontrado"), 404

        # INSERT IGNORE: curtir duas vezes não duplica (chave única produto+usuário).
        cursor.execute(
            "INSERT IGNORE INTO curtidas (produto_id, usuario) VALUES (%s, %s)",
            (produto_id, usuario),
        )
        conexao.commit()
        quantidade = _contar(cursor, produto_id)
        cursor.close()
    except mysql.connector.Error as erro:
        conexao.rollback()
        servico.logger.error(erro)
        return jsonify(erro="erro ao curtir"), 500
    finally:
        conexao.close()

    return jsonify(quantidade=quantidade, curtido=True), 201


@servico.delete("/curtidas/<int:produto_id>")
def descurtir(produto_id):
    usuario = request.args.get("usuario", "").strip()
    if not usuario or len(usuario) > LIMITE_USUARIO:
        return jsonify(erro="usuario inválido"), 400

    conexao = conexao_bd()
    try:
        cursor = conexao.cursor(dictionary=True)
        cursor.execute(
            "DELETE FROM curtidas WHERE produto_id = %s AND usuario = %s",
            (produto_id, usuario),
        )
        conexao.commit()
        quantidade = _contar(cursor, produto_id)
        cursor.close()
    except mysql.connector.Error as erro:
        conexao.rollback()
        servico.logger.error(erro)
        return jsonify(erro="erro ao descurtir"), 500
    finally:
        conexao.close()

    return jsonify(quantidade=quantidade, curtido=False)


if __name__ == "__main__":
    servico.run(host="0.0.0.0", port=5000)
