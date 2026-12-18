# loja-sql-createtech

Banco de dados em **SQLite** para uma loja fictícia de equipamentos eletrônicos, a LimiteTech. O projeto cobre a criação do esquema, a carga de dados e um conjunto de consultas que respondem a perguntas reais de negócio: quanto a loja faturou, onde vende mais, quais vendas são de maior valor e como os descontos afetam a receita.

## Modelo de dados

```
PRODUTO (id_produto PK, nome, categoria, preco)
VENDA   (id_venda PK, id_produto FK, data_venda, cidade,
         quantidade, valor_unitario, desconto)
```

- Cada venda referencia um produto (`venda.id_produto` → `produto.id_produto`).
- `desconto` é um percentual e é opcional. `NULL` significa venda sem desconto.
- A integridade referencial é ativada com `PRAGMA foreign_keys = ON`.

## Estrutura do projeto

| Arquivo | Descrição |
|---|---|
| `prova.sql` | Cria as tabelas, define chaves e restrições e insere os dados |
| `consultas.sql` | Consultas de análise organizadas por tema |

> Se preferir, renomeie `prova.sql` para `schema.sql` antes de publicar.

## O que as consultas respondem

- Quais produtos estão em determinada faixa de preço?
- Em quais cidades a loja vende?
- Quais vendas não tiveram desconto?
- Qual é o valor bruto e o valor líquido de cada venda?
- Qual é o faturamento total, a média e os extremos de preço?
- Qual cidade fatura mais? Quais ultrapassam um valor mínimo?
- Quantas unidades foram vendidas por cidade e por produto?
- Como classificar as vendas em pequena, média e grande?

## Conceitos de SQL praticados

- `CREATE TABLE`, chaves primárias e estrangeiras, `NOT NULL`
- `INSERT`, `WHERE`, `BETWEEN`, `IN`, `IS NULL`, `DISTINCT`, `ORDER BY`
- Funções escalares: `COALESCE`, `ROUND`
- Agregações: `COUNT`, `SUM`, `AVG`, `MAX`, `MIN`
- `GROUP BY` e `HAVING`
- `CASE WHEN`, inclusive dentro de agregações

## Exemplos

**Faturamento por cidade**

```sql
SELECT cidade,
       COUNT(*) AS num_vendas,
       SUM(quantidade) AS total_unidades,
       SUM(quantidade * valor_unitario) AS faturamento_bruto
FROM venda
GROUP BY cidade
ORDER BY faturamento_bruto DESC;
```

| cidade | num_vendas | total_unidades | faturamento_bruto |
|---|---|---|---|
| Campina Grande | 5 | 20 | 11590.0 |
| João Pessoa | 4 | 15 | 10200.0 |
| Patos | 3 | 14 | 6200.0 |

**Classificação das vendas por valor**

```sql
SELECT id_venda, cidade,
       quantidade * valor_unitario AS valor_bruto,
       CASE
         WHEN quantidade * valor_unitario < 500  THEN 'Pequena'
         WHEN quantidade * valor_unitario < 2000 THEN 'Média'
         ELSE 'Grande'
       END AS classificacao
FROM venda;
```

## Como executar

Requer o [SQLite](https://www.sqlite.org/download.html) instalado.

```bash
# cria o banco e carrega o esquema e os dados
sqlite3 loja.db ".read prova.sql"

# executa as consultas
sqlite3 loja.db ".headers on" ".mode column" ".read consultas.sql"
```

Também funciona no VS Code com a extensão **SQLite**: abra o `loja.db`, selecione uma consulta e use `Ctrl+Shift+Q`.

## Autor

**Welligton Rafael do Nascimento Silva**
Estudante de Análise e Desenvolvimento de Sistemas
