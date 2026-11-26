USE logistica_entregas;

SET @ref = (SELECT MAX(data_solicitacao) FROM ENTREGA);
SET @ini_mes = DATE_FORMAT(@ref, '%Y-%m-01');
SET @fim_mes = DATE_ADD(@ini_mes, INTERVAL 1 MONTH);
-- 1. Entregas Concluídas no Mês: Gerar relatório de entregas concluídas no mês,
-- exibindo Cliente, Motorista, Valor Total e Data (formatada), ordenado pelo maior
-- valor. Objetivo: Auditar o faturamento das entregas concluídas no mês corrente,
-- formatando datas e ordenando por valor para análise gerencial.
SELECT
    c.nome                                   AS Cliente,
    f.nome                                   AS Motorista,
    e.valor_frete                            AS Valor_Total,
    DATE_FORMAT(e.data_hora_entrega, '%d/%m/%Y') AS Data_Entrega
FROM ENTREGA e
JOIN CLIENTE c      ON c.id_cliente = e.id_cliente
JOIN MOTORISTA m    ON m.id_funcionario = e.id_motorista
JOIN FUNCIONARIO f  ON f.id_funcionario = m.id_funcionario
WHERE e.status_atual = 'Entregue'
  AND e.data_hora_entrega >= @ini_mes
  AND e.data_hora_entrega <  @fim_mes
ORDER BY e.valor_frete DESC;

-- 2. Desempenho dos Motoristas (Ranking): Gerar relatório de desempenho dos
-- motoristas (com mais de 5 entregas), exibindo Total de Entregas, Valor Médio
-- por Entrega e Média de Entregas. Objetivo: Avaliar a produtividade da equipe de
-- motoristas, filtrando apenas os mais ativos e calculando seus indicadores de
-- volume e valor.
SELECT
    f.nome                                   AS Motorista,
    COUNT(*)                                 AS Total_Entregas,
    ROUND(AVG(e.valor_frete), 2)             AS Valor_Medio_Entrega,
    ROUND(COUNT(*) / COUNT(DISTINCT DATE_FORMAT(e.data_solicitacao, '%Y-%m')), 2)
                                             AS Media_Entregas_Mes
FROM ENTREGA e
JOIN MOTORISTA m    ON m.id_funcionario = e.id_motorista
JOIN FUNCIONARIO f  ON f.id_funcionario = m.id_funcionario
GROUP BY f.id_funcionario, f.nome
HAVING COUNT(*) > 5
ORDER BY Total_Entregas DESC, Valor_Medio_Entrega DESC;

-- 3. Status de Entregas por Cliente: Gerar relatório de status por cliente, exibindo o
-- Nome, a Qtde de Entregas Pendentes e a Qtde Concluída, ordenado pelo total de
-- entregas. Objetivo: Analisar o volume de serviço por cliente, "pivotando" os
-- dados para exibir um resumo de entregas pendentes versus concluídas.
SELECT
    c.nome                                                       AS Cliente,
    SUM(CASE WHEN e.status_atual = 'Pendente'  THEN 1 ELSE 0 END) AS Qtde_Pendentes,
    SUM(CASE WHEN e.status_atual = 'Entregue'  THEN 1 ELSE 0 END) AS Qtde_Concluida,
    COUNT(*)                                                      AS Total_Entregas
FROM ENTREGA e
JOIN CLIENTE c ON c.id_cliente = e.id_cliente
GROUP BY c.id_cliente, c.nome
ORDER BY Total_Entregas DESC;

-- 4. Clientes Ativos (Último Trimestre): Identificar clientes com mais de 3 pedidos no
-- último trimestre, exibindo Nome, Total de Pedidos e Valor Médio Gasto.
-- Objetivo: Identificar clientes de alta frequência (retenção), aplicando filtros de
-- data e de volume para analisar o valor médio gasto.
SELECT
    c.nome                                AS Cliente,
    COUNT(*)                              AS Total_Pedidos,
    ROUND(AVG(e.valor_frete), 2)          AS Valor_Medio_Gasto
FROM ENTREGA e
JOIN CLIENTE c ON c.id_cliente = e.id_cliente
WHERE e.data_solicitacao >  DATE_SUB(@ref, INTERVAL 3 MONTH)
  AND e.data_solicitacao <= @ref
GROUP BY c.id_cliente, c.nome
HAVING COUNT(*) > 3
ORDER BY Total_Pedidos DESC, Valor_Medio_Gasto DESC;

-- 5. Top 5 Motoristas (Eficiência/Tempo) (Avançado): Gerar ranking dos 5 motoristas
-- mais rápidos, exibindo Nome e Tempo Médio de Entrega (em horas), ordenado
-- pelo menor tempo. Objetivo: Calcular a eficiência logística da equipe, utilizando
-- funções de data/hora para identificar os motoristas mais rápidos e limitar o
-- ranking (Top 5).
SELECT
    f.nome                                                      AS Motorista,
    ROUND(AVG(TIMESTAMPDIFF(MINUTE, e.data_hora_saida, e.data_hora_entrega)) / 60, 2)
                                                                AS Tempo_Medio_Horas
FROM ENTREGA e
JOIN MOTORISTA m    ON m.id_funcionario = e.id_motorista
JOIN FUNCIONARIO f  ON f.id_funcionario = m.id_funcionario
WHERE e.status_atual = 'Entregue'
  AND e.data_hora_saida IS NOT NULL
  AND e.data_hora_entrega IS NOT NULL
GROUP BY f.id_funcionario, f.nome
ORDER BY Tempo_Medio_Horas ASC
LIMIT 5;

-- 6. Lucratividade por Produto Transportado (Avançado): Gerar relatório de
-- lucratividade por produto, exibindo Nome do Produto, Valor Médio Venda, Custo
-- Médio Transporte e o Lucro Médio. Objetivo: Analisar a rentabilidade do
-- portfólio, agregando dados financeiros e realizando cálculos aritméticos
-- complexos
SELECT
    p.nome                                              AS Produto,
    ROUND(AVG(v.valor_venda), 2)                        AS Valor_Medio_Venda,
    ROUND(AVG(v.custo_transporte_alocado), 2)           AS Custo_Medio_Transporte,
    ROUND(AVG(v.valor_venda - v.custo_transporte_alocado), 2)
                                                        AS Lucro_Medio,
    ROUND(AVG(v.valor_venda - v.custo_transporte_alocado)
          / NULLIF(AVG(v.valor_venda), 0) * 100, 2)    AS Margem_Percentual
FROM VOLUME v
JOIN PRODUTO p ON p.id_produto = v.id_produto
GROUP BY p.id_produto, p.nome
ORDER BY Lucro_Medio DESC;