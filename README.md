# Informações Nutricionais (Programação Móvel – IFBA)

App Flutter com informações nutricionais de alimentos **naturais** e **industrializados**
(frutas, verduras, cereais, carnes, laticínios, ultraprocessados etc.).

Nesta versão (Avaliação II) os dados deixaram de vir de arquivos JSON locais e passaram a vir de
**serviços web em containers Docker**.

## Arquitetura

```
 App Flutter ──HTTP──▶ produtos    :5001  (Flask)  ─┐
             ──HTTP──▶ comentarios :5002  (Flask)  ─┼─▶ banco (MySQL 8)
             ──HTTP──▶ curtidas    :5003  (Flask)  ─┘
             ──HTTP──▶ arquivos    :5005  (nginx, imagens)
```

Um serviço = um container. Banco de dados e servidor de arquivos também são containers.

| Container | Tecnologia | Função |
|---|---|---|
| `produtos` | Python/Flask | lista paginada, busca, filtro por tipo e detalhe (com receitas) |
| `comentarios` | Python/Flask | lista paginada e cadastro de comentários |
| `curtidas` | Python/Flask | curtir, descurtir e contar |
| `banco` | MySQL 8.0 | dados (criados por `servicos/banco/init.sql`) |
| `arquivos` | nginx | imagens dos alimentos |

### Lazy-loading
A lista de alimentos e os comentários são carregados **por páginas, com paginação por cursor**:
o app envia `ultimo_id` e `tamanho`, o serviço devolve os próximos itens e `tem_mais`.
A próxima página é pedida automaticamente quando o usuário rola até perto do fim da lista.

### Endpoints
| Método | URL | Descrição |
|---|---|---|
| GET | `:5001/produtos?ultimo_id=0&tamanho=4&busca=&tipo=&usuario=` | página de alimentos |
| GET | `:5001/produtos/<id>?usuario=` | detalhe com receitas |
| GET | `:5002/comentarios?produto_id=1&ultimo_id=0&tamanho=5` | página de comentários |
| POST | `:5002/comentarios` | `{"produto_id","nome_usuario","conteudo"}` |
| GET | `:5003/curtidas/<produto_id>` | quantidade de curtidas |
| POST | `:5003/curtidas` | `{"produto_id","usuario"}` |
| DELETE | `:5003/curtidas/<produto_id>?usuario=` | remove a curtida |

## Como executar

### 1. Back-end (precisa do Docker Desktop)
```bash
cd servicos
cp .env.example .env        # no Windows (PowerShell): Copy-Item .env.example .env
docker compose up -d --build
```
Aguarde o `banco` ficar *healthy* (`docker compose ps`). Teste no navegador:
`http://localhost:5001/produtos?tamanho=4`

Para recriar o banco do zero (o `init.sql` só roda quando o volume é criado):
```bash
docker compose down -v
docker compose up -d --build
```

### 2. Imagens
Copie as imagens originais do projeto para a pasta servida pelo nginx:
`assets/imagens/*.png` → `servicos/imagens/`
(`abacate, aveia, banana_prata, laranja, maca, morango`). Os demais alimentos já vêm com
imagens ilustrativas geradas; troque pelos arquivos que preferir mantendo o mesmo nome.
Prefira imagens leves (até ~300 KB): `morango.png` original tem mais de 3 MB.

### 3. App
```bash
flutter pub get
flutter run                                                  # emulador Android (usa 10.0.2.2)
flutter run --dart-define=API_HOST=http://192.168.0.10       # celular físico (IP do seu PC)
flutter run -d chrome --dart-define=API_HOST=http://localhost
```
Celular físico e computador devem estar na mesma rede, e o firewall deve liberar as portas 5001–5003 e 5005.
Se você recriar a pasta `android` com `flutter create`, builds **release** precisam da permissão
`<uses-permission android:name="android.permission.INTERNET"/>` no `AndroidManifest.xml`
(em debug ela já existe).

### Usando o app
- **Entrar** (canto superior direito): necessário para curtir e comentar.
- **Busca** pelo nome e filtro **Naturais / Industrializados**.
- Role a lista: novos alimentos são carregados sob demanda.
- Entre em um alimento para ver tabela nutricional, receitas e comentários (também paginados).

## Estrutura
```
servicos/
  docker-compose.yml
  banco/init.sql            esquema + dados iniciais
  produtos/ comentarios/ curtidas/   código dos serviços Flask
  dockerfiles/python/       imagem usada pelos três serviços
  nginx/default.conf        configuração do servidor de imagens
  imagens/                  arquivos servidos pelo nginx
lib/
  modelos/  servicos/  controlador/  telas/
```

## Observações
- Valores nutricionais são aproximados (por 100 g), com base em tabelas como TACO/USDA. Para os
  industrializados, consulte sempre o rótulo do produto.
- A senha do banco fica em `servicos/.env` (fora do Git).
