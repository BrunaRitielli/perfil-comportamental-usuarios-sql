/* =========================================================
   PROJETO FINAL – PERFIL COMPORTAMENTAL DE USUÁRIOS
   Objetivo: Construir uma tabela analítica por cliente
   com métricas de transações, pontos, produto e engajamento
   ========================================================= */

/* =========================================================
   1. BASE DE TRANSAÇÕES
   - Normaliza datas
   - Calcula dias desde a transação
   - Extrai hora da transação
   ========================================================= */
WITH tb_transacoes AS (
    SELECT
        IdTransacao,
        IdCliente,
        qtdePontos,
        datetime(substr(DtCriacao, 1, 19)) AS dtCriacao,
        julianday('now') - julianday(substr(DtCriacao, 1, 10)) AS difData,
        CAST(strftime('%H', substr(DtCriacao, 1, 19)) AS INTEGER) AS dtHora
    FROM transacoes
),

/* =========================================================
   2. BASE DE CLIENTES
   - Calcula a idade do cliente na base
   ========================================================= */
tb_cliente AS (
    SELECT
        IdCliente,
        datetime(substr(DtCriacao, 1, 19)) AS dtCriacao,
        julianday('now') - julianday(substr(DtCriacao, 1, 10)) AS idadeBase
    FROM clientes
),

/* =========================================================
   3. MÉTRICAS DE TRANSAÇÕES E PONTOS
   - Volume de transações por janelas de tempo
   - Saldo de pontos
   - Pontos positivos e negativos
   - Dias desde a última interação
   ========================================================= */
tb_sumario_transacoes AS (
    SELECT
        IdCliente,

        COUNT(IdTransacao) AS qtdeTransacaoVida,
        COUNT(CASE WHEN difData <= 56 THEN IdTransacao END) AS qtdeTransacao56,
        COUNT(CASE WHEN difData <= 28 THEN IdTransacao END) AS qtdeTransacao28,
        COUNT(CASE WHEN difData <= 14 THEN IdTransacao END) AS qtdeTransacao14,
        COUNT(CASE WHEN difData <= 7  THEN IdTransacao END) AS qtdeTransacao7,

        SUM(qtdePontos) AS saldoPontos,
        MIN(difData) AS diasUltimaInteracao,

        SUM(CASE WHEN qtdePontos > 0 THEN qtdePontos ELSE 0 END) AS qtdePontosPosVida,
        SUM(CASE WHEN qtdePontos > 0 AND difData <= 56 THEN qtdePontos ELSE 0 END) AS qtdePontosPos56,
        SUM(CASE WHEN qtdePontos > 0 AND difData <= 28 THEN qtdePontos ELSE 0 END) AS qtdePontosPos28,
        SUM(CASE WHEN qtdePontos > 0 AND difData <= 14 THEN qtdePontos ELSE 0 END) AS qtdePontosPos14,
        SUM(CASE WHEN qtdePontos > 0 AND difData <= 7  THEN qtdePontos ELSE 0 END) AS qtdePontosPos7,

        SUM(CASE WHEN qtdePontos < 0 THEN qtdePontos ELSE 0 END) AS qtdePontosNegVida,
        SUM(CASE WHEN qtdePontos < 0 AND difData <= 56 THEN qtdePontos ELSE 0 END) AS qtdePontosNeg56,
        SUM(CASE WHEN qtdePontos < 0 AND difData <= 28 THEN qtdePontos ELSE 0 END) AS qtdePontosNeg28,
        SUM(CASE WHEN qtdePontos < 0 AND difData <= 14 THEN qtdePontos ELSE 0 END) AS qtdePontosNeg14,
        SUM(CASE WHEN qtdePontos < 0 AND difData <= 7  THEN qtdePontos ELSE 0 END) AS qtdePontosNeg7

    FROM tb_transacoes
    GROUP BY IdCliente
),

/* =========================================================
   4. TRANSAÇÕES COM PRODUTO
   - Enriquecimento das transações com dados de produto
   ========================================================= */
tb_transacao_produto AS (
    SELECT
        t1.*,
        t3.DescNomeProduto,
        t3.DescCategoriaProduto
    FROM tb_transacoes t1
    LEFT JOIN transacao_produto t2
        ON t1.IdTransacao = t2.IdTransacao
    LEFT JOIN produtos t3
        ON t2.IdProduto = t3.IdProduto
),

/* =========================================================
   5. CONTAGEM DE USO DE PRODUTO POR CLIENTE
   ========================================================= */
tb_cliente_produto AS (
    SELECT
        IdCliente,
        DescNomeProduto,
        COUNT(*) AS qtdeVida,
        COUNT(CASE WHEN difData <= 56 THEN 1 END) AS qtde56,
        COUNT(CASE WHEN difData <= 28 THEN 1 END) AS qtde28,
        COUNT(CASE WHEN difData <= 14 THEN 1 END) AS qtde14,
        COUNT(CASE WHEN difData <= 7  THEN 1 END) AS qtde7
    FROM tb_transacao_produto
    GROUP BY IdCliente, DescNomeProduto
),

/* =========================================================
   6. IDENTIFICAÇÃO DO PRODUTO MAIS UTILIZADO
   - Uso de ROW_NUMBER para ranking por período
   ========================================================= */
tb_cliente_produto_rn AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtdeVida DESC) AS rnVida,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtde56 DESC)   AS rn56,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtde28 DESC)   AS rn28,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtde14 DESC)   AS rn14,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtde7 DESC)    AS rn7
    FROM tb_cliente_produto
),

/* =========================================================
   7. DIA DA SEMANA MAIS ATIVO (D28)
   ========================================================= */
tb_cliente_dia_28 AS (
    SELECT
        IdCliente,
        strftime('%w', dtCriacao) AS dtDia,
        COUNT(*) AS qtdeTransacao
    FROM tb_transacoes
    WHERE difData <= 28
    GROUP BY IdCliente, dtDia
),

tb_cliente_dia_28_rn AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtdeTransacao DESC) AS rnDia
    FROM tb_cliente_dia_28
),

/* =========================================================
   8. PERÍODO DO DIA MAIS ATIVO (D28)
   ========================================================= */
tb_cliente_periodo AS (
    SELECT
        IdCliente,
        CASE
            WHEN dtHora BETWEEN 7  AND 12 THEN 'MANHÃ'
            WHEN dtHora BETWEEN 13 AND 18 THEN 'TARDE'
            WHEN dtHora BETWEEN 19 AND 23 THEN 'NOITE'
            ELSE 'MADRUGADA'
        END AS Periodo,
        COUNT(*) AS qtdeTransacao
    FROM tb_transacoes
    WHERE difData <= 28
    GROUP BY IdCliente, Periodo
),

tb_cliente_periodo_rn AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtdeTransacao DESC) AS rnPeriodo
    FROM tb_cliente_periodo
),

/* =========================================================
   9. TABELA FINAL CONSOLIDADA
   ========================================================= */
tb_join AS (
    SELECT
        t1.*,
        t2.idadeBase,

        t3.DescNomeProduto AS produtoVida,
        t4.DescNomeProduto AS produto56,
        t5.DescNomeProduto AS produto28,
        t6.DescNomeProduto AS produto14,
        t7.DescNomeProduto AS produto7,

        t8.dtDia AS diaMaisAtivo28,
        COALESCE(t10.Periodo, 'SEM INFORMACAO') AS periodoMaisAtivo28

    FROM tb_sumario_transacoes t1

    LEFT JOIN tb_cliente t2
        ON t1.IdCliente = t2.IdCliente

    LEFT JOIN tb_cliente_produto_rn t3
        ON t1.IdCliente = t3.IdCliente AND t3.rnVida = 1

    LEFT JOIN tb_cliente_produto_rn t4
        ON t1.IdCliente = t4.IdCliente AND t4.rn56 = 1

    LEFT JOIN tb_cliente_produto_rn t5
        ON t1.IdCliente = t5.IdCliente AND t5.rn28 = 1

    LEFT JOIN tb_cliente_produto_rn t6
        ON t1.IdCliente = t6.IdCliente AND t6.rn14 = 1

    LEFT JOIN tb_cliente_produto_rn t7
        ON t1.IdCliente = t7.IdCliente AND t7.rn7 = 1

    LEFT JOIN tb_cliente_dia_28_rn t8
        ON t1.IdCliente = t8.IdCliente AND t8.rnDia = 1

    LEFT JOIN tb_cliente_periodo_rn t10
        ON t1.IdCliente = t10.IdCliente AND t10.rnPeriodo = 1
)

/* =========================================================
   10. MÉTRICA FINAL DE ENGAJAMENTO
   ========================================================= */
SELECT *,
    CASE
        WHEN qtdeTransacaoVida > 0
        THEN 1.0 * qtdeTransacao28 / qtdeTransacaoVida
        ELSE 0
    END AS engajamento28Vida
FROM tb_join;
