USE logistica_entregas;
SET NAMES utf8mb4;
SET SESSION cte_max_recursion_depth = 5000;

-- =====================================================
-- 1) TABELAS CRUD (8 a 10 registros)
-- =====================================================

INSERT INTO TIPO_CARGA (descricao) VALUES
('Carga seca'),
('Carga refrigerada'),
('Carga congelada'),
('Carga frágil'),
('Carga perigosa (ADR)'),
('Alto valor'),
('Carga volumosa'),
('Carga líquida'),
('Granel');

INSERT INTO PRODUTO (nome) VALUES
('Eletrônicos'),
('Móveis'),
('Medicamentos'),
('Alimentos não perecíveis'),
('Vestuário'),
('Autopeças'),
('Materiais de construção'),
('Bebidas'),
('Cosméticos');

INSERT INTO TIPO_MANUTENCAO (descricao) VALUES
('Troca de óleo'),
('Revisão preventiva'),
('Troca de pneus'),
('Sistema de freios'),
('Suspensão'),
('Sistema elétrico'),
('Motor'),
('Alinhamento e balanceamento');

INSERT INTO TIPO_VEICULO (descricao) VALUES
('Motocicleta'),
('Utilitário leve'),
('Van'),
('Veículo Urbano de Carga (VUC)'),
('Caminhão toco'),
('Caminhão truck'),
('Bitrem'),
('Carreta'),
('Rodotrem');

INSERT INTO CATEGORIA_CNH (codigo, descricao) VALUES
('A',  'Motocicletas, motonetas e ciclomotores'),
('B',  'Automóveis, utilitários e veículos até 3.500 kg'),
('C',  'Veículos de carga acima de 3.500 kg'),
('D',  'Veículos de transporte de passageiros'),
('E',  'Combinações de veículos (cavalo-mecânico, bitrem etc.)'),
('AB', 'Categorias A e B'),
('AC', 'Categorias A e C'),
('AD', 'Categorias A e D'),
('AE', 'Categorias A e E');

-- =====================================================
-- 2) TABELA DERIVADA: TIPO_VEICULO_CATEGORIA_CNH (10 registros)
-- =====================================================

INSERT INTO TIPO_VEICULO_CATEGORIA_CNH (id_tipo_veiculo, id_categoria) VALUES
(1, 1),  -- Motocicleta      -> A
(2, 2),  -- Utilitário leve  -> B
(3, 2),  -- Van              -> B
(3, 4),  -- Van              -> D
(4, 3),  -- VUC              -> C
(5, 3),  -- Caminhão toco    -> C
(6, 3),  -- Caminhão truck   -> C
(7, 5),  -- Bitrem           -> E
(8, 5),  -- Carreta          -> E
(9, 5);  -- Rodotrem         -> E

-- =====================================================
-- 3) MÃES PRINCIPAIS (40 a 50 registros)
-- =====================================================

-- ENDERECO (50)
INSERT INTO ENDERECO (numero, cidade, estado, cep, logradouro, complemento, bairro)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 50
)
SELECT
    CAST(10 + MOD(n * 37, 900) AS CHAR),
    ELT(MOD(n, 5) + 1, 'Fortaleza', 'Caucaia', 'Maracanaú', 'Eusébio', 'Aquiraz'),
    'CE',
    LPAD(CAST(60000000 + n * 1371 AS CHAR), 8, '0'),
    CONCAT(
        ELT(MOD(n, 4) + 1, 'Rua', 'Avenida', 'Travessa', 'Alameda'), ' ',
        ELT(MOD(n * 3, 8) + 1, 'das Flores', 'Dom Luís', 'José de Alencar', 'Santos Dumont',
            'Monsenhor Tabosa', 'Barão do Rio Branco', 'Pedro I', 'Sete de Setembro')
    ),
    IF(MOD(n, 3) = 0, CONCAT('Apto ', 100 + n), NULL),
    ELT(MOD(n * 7, 6) + 1, 'Centro', 'Aldeota', 'Messejana', 'Papicu', 'Passaré', 'Parangaba')
FROM seq;

-- FUNCIONARIO (50)
INSERT INTO FUNCIONARIO (nome, data_de_nascimento)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 50
)
SELECT
    CONCAT(
        ELT(MOD(n, 10) + 1, 'Ana','Bruno','Carla','Diego','Elaine','Felipe','Gabriela','Heitor','Irene','João'), ' ',
        ELT(MOD(n * 7, 10) + 1, 'Silva','Souza','Oliveira','Santos','Pereira','Lima','Ferreira','Rodrigues','Almeida','Nascimento')
    ),
    DATE_SUB('1985-12-31', INTERVAL MOD(n * 211, 10000) DAY)
FROM seq;

-- MOTORISTA (45) - subconjunto dos funcionários 1 a 45
INSERT INTO MOTORISTA (id_funcionario, id_categoria, cnh, data_de_validade)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 45
)
SELECT
    n,
    ELT(MOD(n, 3) + 1, 2, 3, 5),                              -- B, C ou E
    LPAD(CAST(10000000000 + n * 7919 AS CHAR), 11, '0'),
    DATE_ADD('2026-03-01', INTERVAL MOD(n * 53, 1000) DAY)
FROM seq;

-- CLIENTE (50)
INSERT INTO CLIENTE (nome, email, id_endereco)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 50
)
SELECT
    IF(MOD(n, 5) = 0,
       CONCAT('Comercial ', ELT(MOD(n, 4) + 1, 'Nordeste', 'Sol', 'Litoral', 'Sertão'), ' Ltda'),
       CONCAT(
           ELT(MOD(n, 10) + 1, 'Ana','Bruno','Carla','Diego','Elaine','Felipe','Gabriela','Heitor','Irene','João'), ' ',
           ELT(MOD(n * 7, 10) + 1, 'Silva','Souza','Oliveira','Santos','Pereira','Lima','Ferreira','Rodrigues','Almeida','Nascimento')
       )),
    CONCAT('cliente', n, '@email.com.br'),
    n                                                       -- cada cliente tem seu endereço
FROM seq;

-- VEICULO (45)
INSERT INTO VEICULO (id_tipo_veiculo, km_atual, quantidade_eixos, peso, quantidade_combustivel,
                     placa, autonomia_km, dimensoes, capacidade_carga)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 45
)
SELECT
    MOD(n, 9) + 1,
    ROUND(15000 + MOD(n * 4321, 380000) + 0.5, 2),
    MOD(n, 4) + 2,
    ROUND(1200 + MOD(n * 97, 9000), 2),
    ROUND(40 + MOD(n * 17, 260), 2),
    CONCAT(CHAR(65 + MOD(n, 26)), CHAR(65 + MOD(n * 3, 26)), CHAR(65 + MOD(n * 7, 26)),
           MOD(n, 10), CHAR(65 + MOD(n * 11, 26)), LPAD(CAST(MOD(n * 13, 100) AS CHAR), 2, '0')),
    ROUND(300 + MOD(n * 41, 900), 2),
    CONCAT(ELT(MOD(n, 4) + 1, '4,20', '6,20', '7,40', '12,00'), 'm x 2,40m x 2,60m'),
    ROUND(1000 + MOD(n * 263, 24000), 2)
FROM seq;

-- ROTA (45)
INSERT INTO ROTA (partida, destino, distancia_total_km, duracao_prevista)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 45
)
SELECT
    ELT(MOD(n, 8) + 1, 'Fortaleza', 'Caucaia', 'Maracanaú', 'Maranguape', 'Sobral', 'Aquiraz', 'Eusébio', 'Pacatuba'),
    ELT(MOD(n + 3, 8) + 1, 'Fortaleza', 'Caucaia', 'Maracanaú', 'Maranguape', 'Sobral', 'Aquiraz', 'Eusébio', 'Pacatuba'),
    ROUND(20 + MOD(n * 29, 900), 2),
    ROUND((20 + MOD(n * 29, 900)) / 60, 2)
FROM seq;

-- =====================================================
-- 4) TABELAS DERIVADAS COM DEPENDÊNCIA (10 registros cada)
-- =====================================================

-- TELEFONE_CLIENTE (10) - clientes 1 a 10
INSERT INTO TELEFONE_CLIENTE (id_cliente, numero)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 10
)
SELECT
    n,
    CONCAT('(85) 9', LPAD(CAST(10000000 + n * 7351 AS CHAR), 8, '0'))
FROM seq;

-- TRECHO (10) - 2 trechos para cada uma das rotas 1 a 5
INSERT INTO TRECHO (id_rota, origem, destino, distancia_km, ordem_trecho)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 10
)
SELECT
    r.id_rota,
    IF(MOD(s.n, 2) = 1, r.partida, 'Centro de distribuição'),
    IF(MOD(s.n, 2) = 1, 'Centro de distribuição', r.destino),
    ROUND(r.distancia_total_km / 2, 2),
    MOD(s.n - 1, 2) + 1
FROM seq s
JOIN ROTA r ON r.id_rota = FLOOR((s.n - 1) / 2) + 1;

-- =====================================================
-- 5) MOVIMENTAÇÃO (1000 registros cada)
-- =====================================================

-- ENTREGA (1000)
INSERT INTO ENTREGA (id_entrega, id_veiculo, id_rota, id_motorista, id_cliente, id_tipo_carga,
                     nome_recebedor, custo_transporte, data_hora_entrega, data_hora_saida,
                     status_atual, valor_frete, data_solicitacao, data_prevista_entrega,
                     id_endereco_coleta, id_endereco_entrega, descricao_carga)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 1000
),
base AS (
    SELECT
        n,
        MOD(n, 45) + 1                  AS id_veiculo,
        MOD(n * 7, 45) + 1              AS id_rota,
        MOD(n, 45) + 1                  AS id_motorista,
        MOD(n * 11, 50) + 1             AS id_cliente,
        MOD(n, 9) + 1                   AS id_tipo_carga,
        CONCAT(
            ELT(MOD(n, 8) + 1, 'Ana','Carlos','Mariana','Pedro','Juliana','Rafael','Fernanda','Lucas'), ' ',
            ELT(MOD(n * 5, 8) + 1, 'Lima','Souza','Oliveira','Costa','Ferreira','Alves','Rocha','Dias')
        )                               AS nome_recebedor,
        ROUND(150 + MOD(n * 73, 1200), 2) AS custo,
        DATE_ADD('2025-01-02', INTERVAL MOD(n * 37, 500) DAY) AS dsol,
        3 + MOD(n, 8)                   AS dias_prev,
        24 + MOD(n, 12)                 AS h_saida,
        2 + MOD(n, 20)                  AS h_entrega,
        CASE
            WHEN MOD(n, 20) < 12 THEN 'Entregue'
            WHEN MOD(n, 20) < 15 THEN 'Em trânsito'
            WHEN MOD(n, 20) < 16 THEN 'Pendente'
            WHEN MOD(n, 20) < 17 THEN 'Atrasada'
            WHEN MOD(n, 20) < 18 THEN 'Cancelada'
            ELSE 'Devolvida'
        END                             AS st,
        ELT(MOD(n, 6) + 1, 'Caixas de papelão', 'Pallets de bebidas', 'Eletrodomésticos',
            'Peças automotivas', 'Medicamentos', 'Móveis desmontados') AS descricao,
        MOD(n * 3, 50) + 1              AS coleta,
        MOD(n * 13, 50) + 1             AS entrega
    FROM seq
)
SELECT
    n,
    id_veiculo,
    id_rota,
    id_motorista,
    id_cliente,
    id_tipo_carga,
    nome_recebedor,
    custo,
    CASE WHEN st = 'Entregue'
         THEN TIMESTAMP(dsol) + INTERVAL (h_saida + h_entrega) HOUR END,
    CASE WHEN st IN ('Entregue', 'Em trânsito', 'Atrasada', 'Devolvida')
         THEN TIMESTAMP(dsol) + INTERVAL h_saida HOUR END,
    st,
    ROUND(custo * 1.3, 2),
    dsol,
    DATE_ADD(dsol, INTERVAL dias_prev DAY),
    coleta,
    entrega,
    descricao
FROM base;

-- HISTORICO_STATUS (1000) - um registro de status por entrega
INSERT INTO HISTORICO_STATUS (id_entrega, status, data_hora_status)
SELECT
    id_entrega,
    status_atual,
    COALESCE(data_hora_entrega, data_hora_saida, TIMESTAMP(data_solicitacao))
FROM ENTREGA;

-- VOLUME (1000) - um volume por entrega
INSERT INTO VOLUME (id_entrega, descricao, peso, largura, profundidade, altura,
                    id_produto, valor_venda, custo_transporte_alocado)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 1000
)
SELECT
    n,
    CONCAT('Volume ', n),
    ROUND(0.5 + MOD(n * 23, 300) / 10, 2),
    ROUND(0.20 + MOD(n * 7, 80) / 100, 2),
    ROUND(0.20 + MOD(n * 11, 60) / 100, 2),
    ROUND(0.10 + MOD(n * 13, 90) / 100, 2),
    MOD(n, 9) + 1,
    ROUND(50 + MOD(n * 131, 4000), 2),
    ROUND(10 + MOD(n * 19, 300) / 3, 2)
FROM seq;

-- PAGAMENTO (1000) - um pagamento por entrega (id_entrega é UNIQUE)
INSERT INTO PAGAMENTO (id_entrega, valor, data_pagamento, forma_pagamento, status_pagamento)
SELECT
    p.id_entrega,
    p.valor_frete,
    CASE WHEN p.status_pag IN ('aprovado', 'estornado')
         THEN DATE(COALESCE(p.data_hora_entrega, p.data_hora_saida, p.data_solicitacao)) END,
    p.forma,
    p.status_pag
FROM (
    SELECT
        e.id_entrega,
        e.valor_frete,
        e.data_hora_entrega,
        e.data_hora_saida,
        e.data_solicitacao,
        ELT(MOD(e.id_entrega, 4) + 1, 'PIX', 'Cartão de crédito', 'Boleto', 'Transferência bancária') AS forma,
        CASE
            WHEN e.status_atual IN ('Cancelada', 'Devolvida') THEN 'estornado'
            WHEN e.status_atual IN ('Pendente', 'Em trânsito') THEN 'pendente'
            WHEN MOD(e.id_entrega, 25) = 0 THEN 'recusado'
            ELSE 'aprovado'
        END AS status_pag
    FROM ENTREGA e
) p;

-- MANUTENCAO (1000)
INSERT INTO MANUTENCAO (id_veiculo, id_tipo_manutencao, data_manutencao,
                        proxima_revisao_data, proxima_revisao_km, km_veiculo)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 1000
),
base AS (
    SELECT
        n,
        MOD(n, 45) + 1                                      AS id_v,
        MOD(n, 8) + 1                                       AS id_tm,
        DATE_ADD('2024-06-01', INTERVAL MOD(n * 29, 900) DAY) AS dman,
        60 + MOD(n * 47, 180)                               AS dias,
        ROUND(10000 + MOD(n * 331, 190000), 2)              AS km_atual
    FROM seq
)
SELECT
    id_v,
    id_tm,
    dman,
    DATE_ADD(dman, INTERVAL dias DAY),
    ROUND(km_atual + 10000, 2),
    km_atual
FROM base;

-- =====================================================
-- 6) VERIFICAÇÃO DE CONTAGEM
-- =====================================================

SELECT 'TIPO_CARGA' AS tabela, COUNT(*) AS total FROM TIPO_CARGA
UNION ALL SELECT 'PRODUTO', COUNT(*) FROM PRODUTO
UNION ALL SELECT 'TIPO_MANUTENCAO', COUNT(*) FROM TIPO_MANUTENCAO
UNION ALL SELECT 'TIPO_VEICULO', COUNT(*) FROM TIPO_VEICULO
UNION ALL SELECT 'CATEGORIA_CNH', COUNT(*) FROM CATEGORIA_CNH
UNION ALL SELECT 'TIPO_VEICULO_CATEGORIA_CNH', COUNT(*) FROM TIPO_VEICULO_CATEGORIA_CNH
UNION ALL SELECT 'ENDERECO', COUNT(*) FROM ENDERECO
UNION ALL SELECT 'FUNCIONARIO', COUNT(*) FROM FUNCIONARIO
UNION ALL SELECT 'MOTORISTA', COUNT(*) FROM MOTORISTA
UNION ALL SELECT 'CLIENTE', COUNT(*) FROM CLIENTE
UNION ALL SELECT 'TELEFONE_CLIENTE', COUNT(*) FROM TELEFONE_CLIENTE
UNION ALL SELECT 'VEICULO', COUNT(*) FROM VEICULO
UNION ALL SELECT 'ROTA', COUNT(*) FROM ROTA
UNION ALL SELECT 'TRECHO', COUNT(*) FROM TRECHO
UNION ALL SELECT 'ENTREGA', COUNT(*) FROM ENTREGA
UNION ALL SELECT 'HISTORICO_STATUS', COUNT(*) FROM HISTORICO_STATUS
UNION ALL SELECT 'VOLUME', COUNT(*) FROM VOLUME
UNION ALL SELECT 'PAGAMENTO', COUNT(*) FROM PAGAMENTO
UNION ALL SELECT 'MANUTENCAO', COUNT(*) FROM MANUTENCAO;