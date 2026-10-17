"""Serviço de produtos (alimentos) do app Informação Nutricional.

Endpoints:
  GET /                     informações do serviço
  GET /produtos             lista paginada por cursor (lazy-loading)
        ?ultimo_id=0        último id já recebido pelo app (0 = primeira página)
        &tamanho=4          itens por página (1 a 50)
        &busca=maca         filtro opcional por nome
        &tipo=Natural       filtro opcional: Natural | Industrializado
        &usuario=Fulano     opcional: informa se esse usuário já curtiu cada item
  GET /produtos/<id>        detalhe completo (inclui receitas)
"""
import json
import os

import mysql.connector
from flask import Flask, jsonify, request

servico = Flask("produtos")

DESCRICAO = "serviço de consulta de alimentos e informações nutricionais"
VERSAO = "1.0"
TIPOS_VALIDOS = ("Natural", "Industrializado")
TAMANHO_MAXIMO = 50


def conexao_bd():
    return mysql.connector.connect(
        host=os.environ.get("BANCO_HOST", "banco"),
        user=os.environ.get("BANCO_USUARIO", "root"),
        password=os.environ["BANCO_SENHA"],
        database=os.environ.get("BANCO_NOME", "nutricao"),
    )


@servico.after_request
def liberar_cors(resposta):
    # Necessário apenas para rodar o app no navegador (flutter run -d chrome).
    resposta.headers["Access-Control-Allow-Origin"] = "*"
    resposta.headers["Access-Control-Allow-Headers"] = "Content-Type"
    resposta.headers["Access-Control-Allow-Methods"] = "GET, OPTIONS"
    return resposta


def _json(valor):
    """Colunas JSON chegam como texto; converte para objeto Python."""
    if valor is None:
        return None
    if isinstance(valor, (bytes, bytearray)):
        valor = valor.decode("utf-8")
    return json.loads(valor) if isinstance(valor, str) else valor


def _inteiro(nome, padrao, minimo, maximo):
    try:
        valor = int(request.args.get(nome, padrao))
    except ValueError:
        valor = padrao
    return max(minimo, min(maximo, valor))


def _montar_produto(linha):
    return {
        "id": linha["id"],
        "nome": linha["nome"],
        "tipo": linha["tipo"],
        "categoria": linha["categoria"],
        "imagem": linha["imagem"],
        "descricao": linha["descricao"],
        "curtidas": linha["curtidas"],
        "estaCurtido": bool(linha["curtido"]),
        "informacaoNutricional": {
            "calorias": linha["calorias"],
            "carboidratos": linha["carboidratos"],
            "proteinas": linha["proteinas"],
            "gorduras": linha["gorduras"],
            "fibras": linha["fibras"],
            "sodio": linha["sodio"],
            "vitaminas": _json(linha["vitaminas"]),
        },
    }


# O parâmetro de usuário vem primeiro porque aparece no SELECT (coluna "curtido").
SELECT_PRODUTO = """
SELECT p.id, p.nome, p.tipo, p.categoria, p.imagem, p.descricao,
       p.calorias, p.carboidratos, p.proteinas, p.gorduras, p.fibras, p.sodio, p.vitaminas,
       (SELECT COUNT(*) FROM curtidas c WHERE c.produto_id = p.id) AS curtidas,
       EXISTS(SELECT 1 FROM curtidas c WHERE c.produto_id = p.id AND c.usuario = %s) AS curtido
FROM produtos p
"""


@servico.get("/")
def info():
    return jsonify(descricao=DESCRICAO, versao=VERSAO)


@servico.get("/produtos")
def listar_produtos():
    ultimo_id = _inteiro("ultimo_id", 0, 0, 2**31 - 1)
    tamanho = _inteiro("tamanho", 4, 1, TAMANHO_MAXIMO)
    busca = request.args.get("busca", "").strip()
    tipo = request.args.get("tipo", "").strip()
    usuario = request.args.get("usuario", "").strip()

    condicoes = ["p.id > %s"]
    parametros = [usuario, ultimo_id]

    if busca:
        busca_escapada = busca.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
        condicoes.append("p.nome LIKE %s")
        parametros.append(f"%{busca_escapada}%")
    if tipo in TIPOS_VALIDOS:
        condicoes.append("p.tipo = %s")
        parametros.append(tipo)

    # Busca um item a mais para saber se existe próxima página sem precisar de outra consulta.
    sql = SELECT_PRODUTO + " WHERE " + " AND ".join(condicoes) + " ORDER BY p.id ASC LIMIT %s"
    parametros.append(tamanho + 1)

    conexao = conexao_bd()
    try:
        cursor = conexao.cursor(dictionary=True)
        cursor.execute(sql, parametros)
        linhas = cursor.fetchall()
        cursor.close()
    finally:
        conexao.close()

    tem_mais = len(linhas) > tamanho
    itens = [_montar_produto(l) for l in linhas[:tamanho]]
    return jsonify(itens=itens, tem_mais=tem_mais)


@servico.get("/produtos/<int:produto_id>")
def detalhar_produto(produto_id):
    usuario = request.args.get("usuario", "").strip()

    conexao = conexao_bd()
    try:
        cursor = conexao.cursor(dictionary=True)
        cursor.execute(SELECT_PRODUTO + " WHERE p.id = %s", (usuario, produto_id))
        linha = cursor.fetchone()
        if linha is None:
            cursor.close()
            return jsonify(erro="produto não encontrado"), 404

        produto = _montar_produto(linha)

        cursor.execute(
            "SELECT titulo, tempo_preparo, ingredientes, instrucoes "
            "FROM receitas WHERE produto_id = %s ORDER BY id",
            (produto_id,),
        )
        produto["receitas"] = [
            {
                "titulo": r["titulo"],
                "tempoPreparo": r["tempo_preparo"],
                "ingredientes": _json(r["ingredientes"]),
                "instrucoes": _json(r["instrucoes"]),
            }
            for r in cursor.fetchall()
        ]
        cursor.close()
    finally:
        conexao.close()

    return jsonify(produto)


if __name__ == "__main__":
    servico.run(host="0.0.0.0", port=5000)
