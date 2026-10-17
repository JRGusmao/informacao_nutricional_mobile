-- Esquema e dados iniciais do banco "nutricao".
-- Executado automaticamente pelo MySQL na PRIMEIRA criação do volume.
-- Para recriar do zero:  docker compose down -v && docker compose up -d --build
SET NAMES utf8mb4;

CREATE TABLE produtos (
  id            INT          NOT NULL AUTO_INCREMENT,
  nome          VARCHAR(120) NOT NULL,
  tipo          ENUM('Natural','Industrializado') NOT NULL,
  categoria     VARCHAR(60)  NOT NULL,
  imagem        VARCHAR(120) NOT NULL,
  descricao     VARCHAR(500) NOT NULL,
  calorias      DOUBLE       NOT NULL,
  carboidratos  DOUBLE       NOT NULL,
  proteinas     DOUBLE       NOT NULL,
  gorduras      DOUBLE       NOT NULL,
  fibras        DOUBLE       NOT NULL,
  sodio         DOUBLE       NOT NULL,
  vitaminas     JSON         NULL,
  PRIMARY KEY (id),
  KEY idx_produtos_tipo (tipo),
  KEY idx_produtos_nome (nome)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE receitas (
  id             INT          NOT NULL AUTO_INCREMENT,
  produto_id     INT          NOT NULL,
  titulo         VARCHAR(160) NOT NULL,
  tempo_preparo  VARCHAR(30)  NOT NULL,
  ingredientes   JSON         NOT NULL,
  instrucoes     JSON         NOT NULL,
  PRIMARY KEY (id),
  KEY idx_receitas_produto (produto_id),
  CONSTRAINT fk_receitas_produtos FOREIGN KEY (produto_id) REFERENCES produtos (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE comentarios (
  id            INT          NOT NULL AUTO_INCREMENT,
  produto_id    INT          NOT NULL,
  nome_usuario  VARCHAR(120) NOT NULL,
  conteudo      VARCHAR(500) NOT NULL,
  criado_em     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_comentarios_produto (produto_id, id),
  CONSTRAINT fk_comentarios_produtos FOREIGN KEY (produto_id) REFERENCES produtos (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE curtidas (
  id          INT          NOT NULL AUTO_INCREMENT,
  produto_id  INT          NOT NULL,
  usuario     VARCHAR(120) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_curtidas_produto_usuario (produto_id, usuario),
  CONSTRAINT fk_curtidas_produtos FOREIGN KEY (produto_id) REFERENCES produtos (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Valores nutricionais por 100 g (aproximados, com base em tabelas como TACO/USDA).

INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (1, 'Maçã Fuji', 'Natural', 'Frutas', 'maca.png', 'Fruta rica em fibras e antioxidantes.', 52.0, 14.0, 0.3, 0.2, 2.4, 1.0, '{"Vitamina C": "8.4 mg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (2, 'Banana Prata', 'Natural', 'Frutas', 'banana_prata.png', 'Ótima fonte de potássio e energia rápida.', 89.0, 22.8, 1.1, 0.3, 2.6, 1.0, '{"Vitamina B6": "0.4 mg", "Potássio": "358 mg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (3, 'Abacate', 'Natural', 'Frutas', 'abacate.png', 'Rico em gorduras saudáveis (monoinsaturadas), auxilia no controle do colesterol e promove saciedade.', 160.0, 8.5, 2.0, 14.7, 6.7, 7.0, '{"Vitamina E": "2.07 mg", "Potássio": "485 mg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (4, 'Morango', 'Natural', 'Frutas', 'morango.png', 'Fruta de baixo teor calórico, extremamente rica em Vitamina C e compostos anti-inflamatórios.', 32.0, 7.7, 0.7, 0.3, 2.0, 1.0, '{"Vitamina C": "58.8 mg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (5, 'Laranja Pera', 'Natural', 'Frutas', 'laranja.png', 'Famosa pela alta concentração de Vitamina C, fortalece o sistema imunológico e melhora a absorção de ferro.', 47.0, 11.8, 0.9, 0.1, 2.4, 0.0, '{"Vitamina C": "53.2 mg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (6, 'Aveia em Flocos', 'Natural', 'Cereais e leguminosas', 'aveia.png', 'Cereal integral rico em betaglucana, uma fibra solúvel que reduz o colesterol e melhora a digestão.', 389.0, 66.3, 16.9, 6.9, 10.6, 2.0, '{"Ferro": "4.7 mg", "Magnésio": "177 mg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (7, 'Brócolis Cozido', 'Natural', 'Verduras e legumes', 'brocolis.png', 'Hortaliça rica em fibras, vitamina C e vitamina K, com baixíssimo teor calórico.', 35.0, 7.2, 2.4, 0.4, 3.3, 41.0, '{"Vitamina C": "64.9 mg", "Vitamina K": "141 µg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (8, 'Cenoura Crua', 'Natural', 'Verduras e legumes', 'cenoura.png', 'Excelente fonte de betacaroteno, precursor da vitamina A, importante para a visão e a pele.', 41.0, 9.6, 0.9, 0.2, 2.8, 69.0, '{"Vitamina A": "835 µg", "Vitamina K": "13.2 µg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (9, 'Batata-doce Cozida', 'Natural', 'Verduras e legumes', 'batata_doce.png', 'Carboidrato de absorção mais lenta, fonte de fibras e betacaroteno. Muito usada por quem pratica atividade física.', 76.0, 17.7, 1.4, 0.1, 2.5, 27.0, '{"Vitamina A": "787 µg", "Vitamina C": "12.8 mg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (10, 'Tomate', 'Natural', 'Verduras e legumes', 'tomate.png', 'Fonte de licopeno, antioxidante associado à saúde cardiovascular, e de vitamina C.', 18.0, 3.9, 0.9, 0.2, 1.2, 5.0, '{"Vitamina C": "13.7 mg", "Licopeno": "2573 µg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (11, 'Mamão Papaia', 'Natural', 'Frutas', 'mamao.png', 'Fruta de fácil digestão, rica em vitamina C e com enzima papaína, que auxilia a digestão de proteínas.', 43.0, 10.8, 0.5, 0.3, 1.7, 8.0, '{"Vitamina C": "60.9 mg", "Vitamina A": "47 µg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (12, 'Manga', 'Natural', 'Frutas', 'manga.png', 'Fruta doce e aromática, com boa quantidade de vitamina C e fibras.', 60.0, 15.0, 0.8, 0.4, 1.6, 1.0, '{"Vitamina C": "36.4 mg", "Vitamina A": "54 µg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (13, 'Arroz Branco Cozido', 'Natural', 'Cereais e leguminosas', 'arroz.png', 'Base da alimentação brasileira, é uma importante fonte de carboidratos e energia, com baixo teor de gordura.', 130.0, 28.2, 2.7, 0.3, 0.4, 1.0, '{"Manganês": "0.47 mg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (14, 'Feijão Carioca Cozido', 'Natural', 'Cereais e leguminosas', 'feijao.png', 'Leguminosa rica em fibras, proteínas vegetais e ferro. Combinada com o arroz, forma uma proteína de bom valor biológico.', 76.0, 13.6, 4.8, 0.5, 8.5, 2.0, '{"Ferro": "1.3 mg", "Magnésio": "42 mg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (15, 'Ovo Cozido', 'Natural', 'Carnes e ovos', 'ovo.png', 'Proteína completa, com todos os aminoácidos essenciais, além de vitamina B12 e vitamina D.', 155.0, 1.1, 12.6, 10.6, 0.0, 124.0, '{"Vitamina B12": "1.11 µg", "Vitamina D": "2.2 µg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (16, 'Peito de Frango Grelhado', 'Natural', 'Carnes e ovos', 'frango.png', 'Carne magra com alto teor de proteínas e baixo teor de gorduras, muito usada em dietas de ganho de massa.', 165.0, 0.0, 31.0, 3.6, 0.0, 74.0, '{"Niacina (B3)": "13.7 mg", "Vitamina B6": "0.6 mg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (17, 'Leite Integral', 'Natural', 'Laticínios', 'leite.png', 'Fonte de cálcio, proteínas e vitamina B12, importante para ossos e dentes.', 61.0, 4.8, 3.2, 3.3, 0.0, 43.0, '{"Cálcio": "113 mg", "Vitamina B12": "0.45 µg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (18, 'Iogurte Natural Integral', 'Natural', 'Laticínios', 'iogurte.png', 'Fonte de proteínas, cálcio e probióticos, que contribuem para a saúde intestinal.', 61.0, 4.7, 3.5, 3.3, 0.0, 46.0, '{"Cálcio": "121 mg", "Vitamina B12": "0.37 µg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (19, 'Castanha-do-Pará', 'Natural', 'Oleaginosas e gorduras', 'castanha.png', 'Uma das maiores fontes naturais de selênio, mineral antioxidante. Uma ou duas unidades por dia já suprem a necessidade diária.', 643.0, 15.1, 14.5, 63.5, 7.9, 1.0, '{"Selênio": "1917 µg", "Magnésio": "376 mg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (20, 'Amendoim Torrado', 'Natural', 'Oleaginosas e gorduras', 'amendoim.png', 'Fonte de proteínas vegetais e gorduras insaturadas. Prefira a versão sem sal e sem açúcar.', 585.0, 21.5, 23.7, 49.7, 8.0, 6.0, '{"Niacina (B3)": "14.4 mg", "Magnésio": "176 mg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (21, 'Azeite de Oliva Extravirgem', 'Natural', 'Oleaginosas e gorduras', 'azeite.png', 'Principal gordura da dieta mediterrânea, rico em gorduras monoinsaturadas e vitamina E. Calórico: use com moderação.', 884.0, 0.0, 0.0, 100.0, 0.0, 2.0, '{"Vitamina E": "14.4 mg", "Vitamina K": "60.2 µg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (22, 'Pão Francês', 'Industrializado', 'Panificados', 'pao_frances.png', 'Pão de farinha de trigo refinada, de consumo diário no Brasil. Contém sódio em quantidade relevante.', 300.0, 58.6, 8.0, 3.1, 2.3, 648.0, '{"Cálcio": "16 mg"}');
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (23, 'Macarrão Instantâneo', 'Industrializado', 'Ultraprocessados', 'macarrao_instantaneo.png', 'Ultraprocessado com alto teor de sódio e gorduras. Valores médios aproximados para o produto seco: consulte o rótulo da sua marca.', 445.0, 60.0, 10.0, 18.0, 2.3, 1790.0, NULL);
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (24, 'Biscoito Recheado de Chocolate', 'Industrializado', 'Ultraprocessados', 'biscoito_recheado.png', 'Rico em açúcar e gorduras, com pouco valor nutricional. Valores médios aproximados: consulte o rótulo da sua marca.', 470.0, 70.0, 6.0, 19.0, 2.4, 280.0, NULL);
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (25, 'Refrigerante de Cola', 'Industrializado', 'Bebidas', 'refrigerante.png', 'Bebida açucarada sem fibras nem proteínas. O consumo frequente está associado ao ganho de peso.', 41.0, 10.6, 0.1, 0.0, 0.0, 4.0, NULL);
INSERT INTO produtos (id, nome, tipo, categoria, imagem, descricao, calorias, carboidratos, proteinas, gorduras, fibras, sodio, vitaminas) VALUES (26, 'Chocolate ao Leite', 'Industrializado', 'Doces', 'chocolate.png', 'Calórico e rico em açúcar e gordura saturada. Versões com mais cacau têm menos açúcar.', 535.0, 59.4, 7.7, 29.7, 3.4, 79.0, '{"Cálcio": "189 mg"}');

INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (1, 'Suco Natural de Maçã e Canela', '10 min', '["2 Maçãs Fuji", "200ml de Água", "1 pitada de Canela"]', '["Lave as maçãs", "Bata tudo no liquidificador", "Sirva gelado."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (2, 'Vitamina de Banana com Aveia', '5 min', '["2 Bananas Prata", "250ml de Leite", "2 colheres de Aveia"]', '["Descasque as bananas", "Bata tudo no liquidificador por 2 minutos", "Sirva imediatamente."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (3, 'Guacamole Simples', '15 min', '["1 Abacate maduro", "1 Tomate picado sem sementes", "1/2 Cebola roxa picada", "Suco de 1 Limão", "Azeite, sal e coentro a gosto"]', '["Amasse o abacate com um garfo numa tigela", "Adicione a cebola, o tomate e o coentro", "Tempere com o suco de limão, azeite e sal a gosto", "Misture bem e sirva com torradas ou chips."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (4, 'Smoothie Refrescante de Morango com Iogurte', '5 min', '["1 xícara de Morangos congelados", "1 copo (170g) de Iogurte natural", "1 colher de mel (opcional)"]', '["Coloque todos os ingredientes no liquidificador", "Bata até ficar homogêneo e cremoso", "Sirva em seguida em um copo bem gelado."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (5, 'Suco Detox de Laranja e Couve', '8 min', '["Suco de 2 Laranjas", "1 folha de Couve manteiga", "1/2 rodela de Gengibre", "150ml de Água"]', '["Bata todos os ingredientes no liquidificador", "Bata bem para triturar a couve e o gengibre", "Sirva sem coar para manter as fibras."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (6, 'Mingau de Aveia Cremoso', '10 min', '["4 colheres de sopa de Aveia em Flocos", "200ml de Leite", "1 colher de chá de Canela em pó", "Mel ou adoçante a gosto"]', '["Em uma panela, misture a aveia e o leite", "Cozinhe em fogo baixo mexendo sempre até engrossar", "Sirva em uma tigela, polvilhe a canela e adoce como preferir."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (7, 'Brócolis Salteado no Alho', '10 min', '["2 xícaras de Brócolis em buquês", "2 dentes de Alho fatiados", "1 colher de sopa de Azeite", "Sal a gosto"]', '["Cozinhe o brócolis no vapor por 4 minutos", "Doure o alho no azeite", "Junte o brócolis, salteie por 2 minutos e tempere com sal."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (8, 'Salada de Cenoura Ralada com Limão', '5 min', '["2 Cenouras médias raladas", "Suco de 1/2 Limão", "1 colher de chá de Azeite", "Sal a gosto"]', '["Rale as cenouras", "Misture o limão, o azeite e o sal", "Sirva em seguida."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (9, 'Batata-doce Assada com Páprica', '35 min', '["2 Batatas-doces médias", "1 colher de sopa de Azeite", "1 colher de chá de Páprica", "Sal a gosto"]', '["Corte as batatas em rodelas", "Misture com azeite, páprica e sal", "Asse a 200 °C por 25 minutos, virando na metade do tempo."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (10, 'Salada Caprese Simples', '5 min', '["2 Tomates maduros fatiados", "100g de Queijo muçarela", "Folhas de Manjericão", "Azeite e sal a gosto"]', '["Intercale tomate e queijo num prato", "Distribua o manjericão", "Regue com azeite e tempere com sal."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (11, 'Creme de Mamão com Aveia', '5 min', '["1/2 Mamão papaia", "3 colheres de sopa de Aveia", "100g de Iogurte natural"]', '["Retire as sementes do mamão", "Amasse a polpa com um garfo", "Misture o iogurte e a aveia e sirva."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (12, 'Suco de Manga com Hortelã', '5 min', '["1 Manga madura", "300ml de Água gelada", "Folhas de Hortelã"]', '["Retire a polpa da manga", "Bata com a água e a hortelã", "Sirva com gelo."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (13, 'Arroz Soltinho', '25 min', '["1 xícara de Arroz", "2 xícaras de Água", "1 dente de Alho", "1 colher de sopa de Óleo", "Sal a gosto"]', '["Refogue o alho no óleo", "Junte o arroz e mexa por 1 minuto", "Adicione a água quente e o sal", "Cozinhe com a panela tampada até secar a água."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (14, 'Feijão Temperado Simples', '40 min', '["2 xícaras de Feijão carioca cozido", "1/2 Cebola picada", "2 dentes de Alho", "1 folha de Louro", "Sal a gosto"]', '["Refogue a cebola e o alho", "Junte o feijão com o caldo e o louro", "Cozinhe em fogo baixo por 15 minutos e acerte o sal."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (15, 'Ovo Cozido Perfeito', '12 min', '["2 Ovos", "Água para cozinhar", "Gelo para o banho"]', '["Coloque os ovos na água fervente", "Cozinhe por 10 minutos", "Esfrie em água com gelo e descasque."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (16, 'Frango Grelhado com Limão', '20 min', '["2 Filés de peito de frango", "Suco de 1 Limão", "2 dentes de Alho amassados", "Sal e pimenta a gosto"]', '["Tempere o frango com limão, alho, sal e pimenta", "Deixe descansar por 10 minutos", "Grelhe em frigideira antiaderente por 5 minutos de cada lado."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (17, 'Leite Quente com Canela', '5 min', '["1 copo de Leite integral", "1 pau de Canela", "Mel a gosto"]', '["Aqueça o leite com a canela sem deixar ferver", "Retire a canela e adoce com mel."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (18, 'Bowl de Iogurte com Frutas', '5 min', '["1 pote de Iogurte natural", "1/2 Banana fatiada", "4 Morangos picados", "1 colher de sopa de Aveia"]', '["Coloque o iogurte numa tigela", "Distribua as frutas por cima", "Finalize com a aveia."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (20, 'Pasta de Amendoim Caseira', '10 min', '["2 xícaras de Amendoim torrado sem sal", "1 pitada de Sal", "1 colher de chá de Mel (opcional)"]', '["Bata o amendoim no processador por cerca de 8 minutos, raspando as laterais", "Adicione o sal e o mel", "Guarde em pote de vidro na geladeira."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (22, 'Pão na Chapa com Ovo', '10 min', '["1 Pão francês", "1 Ovo", "1 colher de chá de Manteiga", "Sal a gosto"]', '["Corte o pão ao meio e doure na chapa com manteiga", "Frite o ovo em frigideira antiaderente", "Monte o sanduíche e sirva quente."]');
INSERT INTO receitas (produto_id, titulo, tempo_preparo, ingredientes, instrucoes) VALUES (23, 'Macarrão Instantâneo Incrementado', '10 min', '["1 pacote de Macarrão instantâneo", "1 Ovo", "1 xícara de Brócolis picado", "1/2 do tempero do pacote"]', '["Cozinhe o macarrão com o brócolis conforme a embalagem", "Junte o ovo mexendo até cozinhar", "Use só metade do tempero para reduzir o sódio."]');

INSERT INTO comentarios (produto_id, nome_usuario, conteudo, criado_em) VALUES (1, 'João Pedro', 'Excelente fonte de energia para o pré-treino!', '2026-03-29 10:00:00');
INSERT INTO comentarios (produto_id, nome_usuario, conteudo, criado_em) VALUES (3, 'Camila Rocha', 'Adoro comer com ovos mexidos no café da manhã!', '2026-03-30 08:30:00');
INSERT INTO comentarios (produto_id, nome_usuario, conteudo, criado_em) VALUES (6, 'Lucas Mendes', 'Essencial no meu café da manhã todos os dias!', '2026-03-31 07:15:00');
INSERT INTO comentarios (produto_id, nome_usuario, conteudo, criado_em) VALUES (13, 'Ana Beatriz', 'Cozinho todo domingo para deixar pronto na semana.', '2026-04-02 19:40:00');
INSERT INTO comentarios (produto_id, nome_usuario, conteudo, criado_em) VALUES (16, 'Rafael Souza', 'Fonte de proteína barata e saborosa.', '2026-04-03 12:10:00');
INSERT INTO comentarios (produto_id, nome_usuario, conteudo, criado_em) VALUES (16, 'Marina Lima', 'Ótimo para a marmita!', '2026-04-03 13:05:00');
INSERT INTO comentarios (produto_id, nome_usuario, conteudo, criado_em) VALUES (16, 'Pedro Alves', 'Prefiro grelhado com limão e pouco sal.', '2026-04-04 09:20:00');
INSERT INTO comentarios (produto_id, nome_usuario, conteudo, criado_em) VALUES (16, 'Juliana Costa', 'Não sabia que tinha tanta proteína.', '2026-04-04 18:45:00');
INSERT INTO comentarios (produto_id, nome_usuario, conteudo, criado_em) VALUES (16, 'Carlos Eduardo', 'Uso na dieta de ganho de massa.', '2026-04-05 07:30:00');
INSERT INTO comentarios (produto_id, nome_usuario, conteudo, criado_em) VALUES (16, 'Fernanda Dias', 'Dica: marinar por 30 minutos faz diferença.', '2026-04-05 20:15:00');
INSERT INTO comentarios (produto_id, nome_usuario, conteudo, criado_em) VALUES (23, 'Thiago Nunes', 'Cuidado com o sódio, vale ler o rótulo.', '2026-04-06 21:00:00');

-- Curtidas iniciais (usuários fictícios 'semente_NN') para a lista não começar zerada.
INSERT INTO curtidas (produto_id, usuario) VALUES (1, 'semente_01'), (1, 'semente_02'), (1, 'semente_03'), (1, 'semente_04'), (1, 'semente_05'), (1, 'semente_06'), (1, 'semente_07'), (1, 'semente_08'), (1, 'semente_09'), (1, 'semente_10'), (1, 'semente_11'), (1, 'semente_12');
INSERT INTO curtidas (produto_id, usuario) VALUES (2, 'semente_01'), (2, 'semente_02'), (2, 'semente_03'), (2, 'semente_04'), (2, 'semente_05'), (2, 'semente_06'), (2, 'semente_07'), (2, 'semente_08'), (2, 'semente_09'), (2, 'semente_10'), (2, 'semente_11'), (2, 'semente_12'), (2, 'semente_13'), (2, 'semente_14'), (2, 'semente_15'), (2, 'semente_16'), (2, 'semente_17'), (2, 'semente_18'), (2, 'semente_19'), (2, 'semente_20'), (2, 'semente_21'), (2, 'semente_22'), (2, 'semente_23'), (2, 'semente_24'), (2, 'semente_25');
INSERT INTO curtidas (produto_id, usuario) VALUES (3, 'semente_01'), (3, 'semente_02'), (3, 'semente_03'), (3, 'semente_04'), (3, 'semente_05'), (3, 'semente_06'), (3, 'semente_07'), (3, 'semente_08'), (3, 'semente_09'), (3, 'semente_10'), (3, 'semente_11'), (3, 'semente_12'), (3, 'semente_13'), (3, 'semente_14'), (3, 'semente_15'), (3, 'semente_16'), (3, 'semente_17'), (3, 'semente_18');
INSERT INTO curtidas (produto_id, usuario) VALUES (4, 'semente_01'), (4, 'semente_02'), (4, 'semente_03'), (4, 'semente_04'), (4, 'semente_05'), (4, 'semente_06'), (4, 'semente_07'), (4, 'semente_08'), (4, 'semente_09'), (4, 'semente_10'), (4, 'semente_11'), (4, 'semente_12'), (4, 'semente_13'), (4, 'semente_14'), (4, 'semente_15'), (4, 'semente_16'), (4, 'semente_17'), (4, 'semente_18'), (4, 'semente_19'), (4, 'semente_20'), (4, 'semente_21'), (4, 'semente_22'), (4, 'semente_23'), (4, 'semente_24'), (4, 'semente_25'), (4, 'semente_26'), (4, 'semente_27'), (4, 'semente_28'), (4, 'semente_29'), (4, 'semente_30');
INSERT INTO curtidas (produto_id, usuario) VALUES (5, 'semente_01'), (5, 'semente_02'), (5, 'semente_03'), (5, 'semente_04'), (5, 'semente_05'), (5, 'semente_06'), (5, 'semente_07'), (5, 'semente_08'), (5, 'semente_09'), (5, 'semente_10'), (5, 'semente_11'), (5, 'semente_12'), (5, 'semente_13'), (5, 'semente_14'), (5, 'semente_15');
INSERT INTO curtidas (produto_id, usuario) VALUES (6, 'semente_01'), (6, 'semente_02'), (6, 'semente_03'), (6, 'semente_04'), (6, 'semente_05'), (6, 'semente_06'), (6, 'semente_07'), (6, 'semente_08'), (6, 'semente_09'), (6, 'semente_10'), (6, 'semente_11'), (6, 'semente_12'), (6, 'semente_13'), (6, 'semente_14'), (6, 'semente_15'), (6, 'semente_16'), (6, 'semente_17'), (6, 'semente_18'), (6, 'semente_19'), (6, 'semente_20');
INSERT INTO curtidas (produto_id, usuario) VALUES (7, 'semente_01'), (7, 'semente_02'), (7, 'semente_03'), (7, 'semente_04'), (7, 'semente_05');
INSERT INTO curtidas (produto_id, usuario) VALUES (8, 'semente_01'), (8, 'semente_02'), (8, 'semente_03'), (8, 'semente_04'), (8, 'semente_05'), (8, 'semente_06'), (8, 'semente_07');
INSERT INTO curtidas (produto_id, usuario) VALUES (9, 'semente_01'), (9, 'semente_02'), (9, 'semente_03'), (9, 'semente_04'), (9, 'semente_05'), (9, 'semente_06'), (9, 'semente_07'), (9, 'semente_08'), (9, 'semente_09');
INSERT INTO curtidas (produto_id, usuario) VALUES (10, 'semente_01'), (10, 'semente_02'), (10, 'semente_03'), (10, 'semente_04');
INSERT INTO curtidas (produto_id, usuario) VALUES (11, 'semente_01'), (11, 'semente_02'), (11, 'semente_03'), (11, 'semente_04'), (11, 'semente_05'), (11, 'semente_06');
INSERT INTO curtidas (produto_id, usuario) VALUES (12, 'semente_01'), (12, 'semente_02'), (12, 'semente_03'), (12, 'semente_04'), (12, 'semente_05'), (12, 'semente_06'), (12, 'semente_07'), (12, 'semente_08');
INSERT INTO curtidas (produto_id, usuario) VALUES (13, 'semente_01'), (13, 'semente_02'), (13, 'semente_03'), (13, 'semente_04'), (13, 'semente_05'), (13, 'semente_06'), (13, 'semente_07'), (13, 'semente_08'), (13, 'semente_09'), (13, 'semente_10'), (13, 'semente_11'), (13, 'semente_12'), (13, 'semente_13'), (13, 'semente_14');
INSERT INTO curtidas (produto_id, usuario) VALUES (14, 'semente_01'), (14, 'semente_02'), (14, 'semente_03'), (14, 'semente_04'), (14, 'semente_05'), (14, 'semente_06'), (14, 'semente_07');
INSERT INTO curtidas (produto_id, usuario) VALUES (15, 'semente_01'), (15, 'semente_02'), (15, 'semente_03'), (15, 'semente_04'), (15, 'semente_05'), (15, 'semente_06'), (15, 'semente_07'), (15, 'semente_08'), (15, 'semente_09'), (15, 'semente_10');
INSERT INTO curtidas (produto_id, usuario) VALUES (16, 'semente_01'), (16, 'semente_02'), (16, 'semente_03'), (16, 'semente_04'), (16, 'semente_05'), (16, 'semente_06'), (16, 'semente_07'), (16, 'semente_08'), (16, 'semente_09'), (16, 'semente_10'), (16, 'semente_11'), (16, 'semente_12'), (16, 'semente_13'), (16, 'semente_14'), (16, 'semente_15'), (16, 'semente_16');
INSERT INTO curtidas (produto_id, usuario) VALUES (17, 'semente_01'), (17, 'semente_02'), (17, 'semente_03'), (17, 'semente_04'), (17, 'semente_05');
INSERT INTO curtidas (produto_id, usuario) VALUES (18, 'semente_01'), (18, 'semente_02'), (18, 'semente_03'), (18, 'semente_04');
INSERT INTO curtidas (produto_id, usuario) VALUES (19, 'semente_01'), (19, 'semente_02'), (19, 'semente_03'), (19, 'semente_04'), (19, 'semente_05'), (19, 'semente_06'), (19, 'semente_07'), (19, 'semente_08'), (19, 'semente_09'), (19, 'semente_10'), (19, 'semente_11');
INSERT INTO curtidas (produto_id, usuario) VALUES (20, 'semente_01'), (20, 'semente_02'), (20, 'semente_03');
INSERT INTO curtidas (produto_id, usuario) VALUES (21, 'semente_01'), (21, 'semente_02');
INSERT INTO curtidas (produto_id, usuario) VALUES (22, 'semente_01'), (22, 'semente_02'), (22, 'semente_03'), (22, 'semente_04'), (22, 'semente_05'), (22, 'semente_06');
INSERT INTO curtidas (produto_id, usuario) VALUES (23, 'semente_01'), (23, 'semente_02'), (23, 'semente_03');
INSERT INTO curtidas (produto_id, usuario) VALUES (24, 'semente_01'), (24, 'semente_02'), (24, 'semente_03'), (24, 'semente_04'), (24, 'semente_05'), (24, 'semente_06'), (24, 'semente_07'), (24, 'semente_08'), (24, 'semente_09');
INSERT INTO curtidas (produto_id, usuario) VALUES (25, 'semente_01'), (25, 'semente_02');
INSERT INTO curtidas (produto_id, usuario) VALUES (26, 'semente_01'), (26, 'semente_02'), (26, 'semente_03'), (26, 'semente_04'), (26, 'semente_05'), (26, 'semente_06'), (26, 'semente_07'), (26, 'semente_08'), (26, 'semente_09'), (26, 'semente_10'), (26, 'semente_11'), (26, 'semente_12'), (26, 'semente_13');
