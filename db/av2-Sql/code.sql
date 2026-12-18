-- Active: 1797611381463@@127.0.0.1@3306

--- Questão 1: Onde estou criando o banco de dados, tabelas e seus relacionamentos. (Espero que fique organizado para o senhor avaliar).

--- (a) CRIAÇÃO DO BANCO DE DADOS

PRAGMA foreign_keys = ON;
DROP TABLE IF EXISTS venda;
DROP TABLE IF EXISTS produto;
CREATE TABLE produto (
  id_produto INTEGER PRIMARY KEY,
  nome       TEXT NOT NULL,
  categoria  TEXT NOT NULL,
  preco      REAL NOT NULL
);

CREATE TABLE venda (
  id_venda       INTEGER PRIMARY KEY,
  id_produto     INTEGER NOT NULL,
  data_venda     TEXT NOT NULL,
  cidade         TEXT NOT NULL,
  quantidade     INTEGER NOT NULL,
  valor_unitario REAL NOT NULL,
  desconto       REAL,
  FOREIGN KEY (id_produto) REFERENCES produto(id_produto)
);

--- (b) (INSERT) INSERINDO OS DADOS ACIMA NA TABELA

INSERT INTO produto VALUES
(1, 'Notebook', 'Informática', 3500.00),
(2, 'Mouse', 'Acessórios', 80.00),
(3, 'Teclado', 'Acessórios', 150.00),
(4, 'Monitor', 'Informática', 900.00),
(5, 'Smartphone', 'Telefonia', 1800.00),
(6, 'Fone de ouvido', 'Acessórios', 120.00);

INSERT INTO venda VALUES
(1,1,'2026-11-01','Campina Grande',2,3500,10),
(2,2,'2026-11-02','João Pessoa',5,80,NULL),
(3,3,'2026-11-03','Campina Grande',3,150,5),
(4,4,'2026-11-04','Patos',2,900,NULL),
(5,5,'2026-11-05','João Pessoa',3,1800,10),
(6,6,'2026-11-06','Campina Grande',4,120,5),
(7,2,'2026-11-07','Patos',10,80,NULL),
(8,1,'2026-11-08','João Pessoa',1,3500,15),
(9,4,'2026-11-09','Campina Grande',3,900,10),
(10,5,'2026-11-10','Patos',2,1800,NULL),
(11,3,'2026-11-11','João Pessoa',6,150,5),
(12,6,'2026-11-12','Campina Grande',8,120,NULL);


--- QUESTÃO 2: CONSULTAS SQL

--- (a)

SELECT nome, categoria, preco
FROM produto
WHERE preco BETWEEN 100 AND 2000
ORDER BY preco DESC;

--- (b)

SELECT * FROM venda
WHERE cidade IN ('Campina Grande', 'João Pessoa')
  AND quantidade >= 3;

--- (c)

SELECT DISTINCT cidade FROM venda ORDER BY cidade ASC;

--- (d)

SELECT id_venda, data_venda, cidade
FROM venda
WHERE desconto IS NULL;

--- QUESTÃO 3: FUNÇÕES ESCALARES E AGRUPAMENTO DE DADOS

--- (a)

SELECT id_venda, cidade
  ROUND(quantidade * valor_unitario, 2) AS valor_bruto,
  ROUND(quantidade * valor_unitario * (1 - COALESCE(desconto, 0) / 100.0), 2) AS valor_liquido
FROM venda;

--- (b)


SELECT COUNT(*)                                   AS total_vendas,
       SUM(quantidade)                            AS total_unidades,
       SUM(quantidade * valor_unitario)           AS faturamento_bruto,
       SUM(quantidade * valor_unitario * (1 - COALESCE(desconto,0)/100.0)) AS faturamento_liquido,
       AVG(valor_unitario)                        AS media_valor_unitario,
       MAX(valor_unitario)                        AS maior_valor_unitario,
       MIN(valor_unitario)                        AS menor_valor_unitario
FROM venda;

--- (c)

--COUNT(*) conta todas as linhas, independentemente de NULL. Resultado: 12.
--COUNT(desconto) conta só as linhas em que desconto não é NULL. Resultado: 7 (as vendas 1, 3, 5, 6, 8, 9 e 11).
--A diferença, 5, é o número de vendas sem desconto.



--- QUESTÃO 4: AGRUPAMENTO E FILTRAGEM DE GRUPOS

--- (a)

SELECT cidade,
       COUNT(*) AS num_vendas,
       SUM(quantidade) AS total_unidades,
       SUM(quantidade * valor_unitario) AS faturamento_bruto
FROM venda
GROUP BY cidade
ORDER BY faturamento_bruto DESC;

--- (b)

SELECT cidade,
       COUNT(*) AS num_vendas,
       SUM(quantidade) AS total_unidades,
       SUM(quantidade * valor_unitario) AS faturamento_bruto
FROM venda
GROUP BY cidade
HAVING SUM(quantidade * valor_unitario) > 8000
ORDER BY faturamento_bruto DESC;

--- (c)
 
SELECT cidade, id_produto, SUM(quantidade) AS total_unidades
FROM venda
GROUP BY cidade, id_produto;

--- (d)

--- WHERE × HAVING.

---WHERE filtra linhas individuais, antes do agrupamento, e não pode usar funções de agregação.
---HAVING filtra grupos, depois do GROUP BY, e pode usar agregados.
---No item b, o faturamento total da cidade (SUM) só existe depois que as linhas são agrupadas. Por isso a condição precisa ir no HAVING.



--- QUESTÃO 5: EXPRESSÕES CONDICIONAIS E INTERPRETAÇÃO DE DADOS 

--- (a)

SELECT id_venda, cidade,
       quantidade * valor_unitario AS valor_bruto,
       CASE
         WHEN quantidade * valor_unitario < 500  THEN 'Pequena'
         WHEN quantidade * valor_unitario < 2000 THEN 'Média'
         ELSE 'Grande'
       END AS classificacao
FROM venda;

--- (b)
SELECT
  SUM(CASE WHEN quantidade*valor_unitario < 500 THEN 1 ELSE 0 END) AS pequenas,
  SUM(CASE WHEN quantidade*valor_unitario >= 500
            AND quantidade*valor_unitario < 2000 THEN 1 ELSE 0 END) AS medias,
  SUM(CASE WHEN quantidade*valor_unitario >= 2000 THEN 1 ELSE 0 END) AS grandes
FROM venda;


--- (c) Ordem lógica de processamento:

--FROM venda: define a tabela.
--WHERE quantidade >= 3: filtra as linhas.
--GROUP BY cidade: forma os grupos.
--HAVING SUM(...) > 1000: filtra os grupos.
--SELECT: calcula as colunas e os agregados.
---ORDER BY faturamento DESC: ordena o resultado.

