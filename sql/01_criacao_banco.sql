CREATE DATABASE IF NOT EXISTS logistica_entregas;

USE logistica_entregas;

-- =========================================
-- Tabelas de apoio / cadastros base
-- =========================================

CREATE TABLE ENDERECO (
    id_endereco   INT AUTO_INCREMENT PRIMARY KEY,
    numero        VARCHAR(20),
    cidade        VARCHAR(100),
    estado        CHAR(2),
    cep           CHAR(8),
    logradouro    VARCHAR(100),
    complemento   VARCHAR(100),
    bairro        VARCHAR(100)
);

CREATE TABLE TIPO_CARGA (
    id_tipo_carga INT AUTO_INCREMENT PRIMARY KEY,
    descricao     VARCHAR(100) NOT NULL
);

CREATE TABLE PRODUTO (
    id_produto    INT AUTO_INCREMENT PRIMARY KEY,
    nome          VARCHAR(100) NOT NULL
);

CREATE TABLE TIPO_MANUTENCAO (
    id_tipo_manutencao INT AUTO_INCREMENT PRIMARY KEY,
    descricao          VARCHAR(100) NOT NULL
);

CREATE TABLE TIPO_VEICULO (
    id_tipo_veiculo INT AUTO_INCREMENT PRIMARY KEY,
    descricao       VARCHAR(100) NOT NULL
);

CREATE TABLE CATEGORIA_CNH (
    id_categoria  INT AUTO_INCREMENT PRIMARY KEY,
    codigo        VARCHAR(10) UNIQUE,
    descricao     VARCHAR(100) NOT NULL
);

CREATE TABLE FUNCIONARIO (
    id_funcionario     INT AUTO_INCREMENT PRIMARY KEY,
    nome               VARCHAR(100) NOT NULL,
    data_de_nascimento DATE NOT NULL
);

-- =========================================
-- Clientes
-- =========================================

CREATE TABLE CLIENTE (
    id_cliente   INT AUTO_INCREMENT PRIMARY KEY,
    nome         VARCHAR(100) NOT NULL,
    email        VARCHAR(150),
    id_endereco  INT NOT NULL
);

CREATE TABLE TELEFONE_CLIENTE (
    id_telefone  INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente   INT NOT NULL,
    numero       VARCHAR(20) NOT NULL
);

-- =========================================
-- Frota
-- =========================================

CREATE TABLE VEICULO (
    id_veiculo             INT AUTO_INCREMENT PRIMARY KEY,
    id_tipo_veiculo        INT NOT NULL,
    km_atual               DECIMAL(10,2),
    quantidade_eixos       INT,
    peso                   DECIMAL(10,2),
    quantidade_combustivel DECIMAL(10,2),
    placa                  VARCHAR(7) UNIQUE,
    autonomia_km           DECIMAL(10,2),
    dimensoes              VARCHAR(100),
    capacidade_carga       DECIMAL(10,2)
);

CREATE TABLE MANUTENCAO (
    id_manutencao         INT AUTO_INCREMENT PRIMARY KEY,
    id_veiculo            INT NOT NULL,
    id_tipo_manutencao    INT NOT NULL,
    data_manutencao       DATE,
    proxima_revisao_data  DATE,
    proxima_revisao_km    DECIMAL(10,2),
    km_veiculo            DECIMAL(10,2)
);

CREATE TABLE TIPO_VEICULO_CATEGORIA_CNH (
    id_tipo_veiculo INT NOT NULL,
    id_categoria    INT NOT NULL,
    PRIMARY KEY (id_tipo_veiculo, id_categoria)
);

-- =========================================
-- Motoristas
-- =========================================

CREATE TABLE MOTORISTA (
    id_funcionario     INT PRIMARY KEY,
    id_categoria       INT NOT NULL,
    cnh                VARCHAR(20) NOT NULL UNIQUE,
    data_de_validade   DATE NOT NULL
);

-- =========================================
-- Rotas
-- =========================================

CREATE TABLE ROTA (
    id_rota               INT AUTO_INCREMENT PRIMARY KEY,
    partida               VARCHAR(255),
    destino               VARCHAR(255),
    distancia_total_km    DECIMAL(10,2),
    duracao_prevista      DECIMAL(10,2)
);

CREATE TABLE TRECHO (
    id_trecho     INT AUTO_INCREMENT PRIMARY KEY,
    id_rota       INT NOT NULL,
    origem        VARCHAR(255),
    destino       VARCHAR(255),
    distancia_km  DECIMAL(10,2),
    ordem_trecho  INT NOT NULL,
    CONSTRAINT uq_trecho_rota_ordem UNIQUE (id_rota, ordem_trecho)
);

-- =========================================
-- Entregas e tabelas dependentes
-- =========================================

CREATE TABLE ENTREGA (
    id_entrega             INT AUTO_INCREMENT PRIMARY KEY,
    id_veiculo             INT,
    id_rota                INT,
    id_motorista           INT,
    id_cliente             INT NOT NULL,
    id_tipo_carga          INT NOT NULL,
    nome_recebedor         VARCHAR(100),
    custo_transporte       DECIMAL(10,2),
    data_hora_entrega      DATETIME,
    data_hora_saida        DATETIME,
    status_atual           VARCHAR(30) NOT NULL,
    valor_frete            DECIMAL(10,2),
    data_solicitacao       DATE NOT NULL,
    data_prevista_entrega  DATE NOT NULL,
    id_endereco_coleta     INT NOT NULL,
    id_endereco_entrega    INT NOT NULL,
    descricao_carga        VARCHAR(100),
    CONSTRAINT ck_entrega_status CHECK (status_atual IN
        ('Pendente', 'Em trânsito', 'Entregue', 'Cancelada', 'Atrasada', 'Devolvida'))
);

CREATE TABLE HISTORICO_STATUS (
    id_historico      INT AUTO_INCREMENT PRIMARY KEY,
    id_entrega        INT NOT NULL,
    status            VARCHAR(50) NOT NULL,
    data_hora_status  DATETIME NOT NULL
);

CREATE TABLE VOLUME (
    id_volume                INT AUTO_INCREMENT PRIMARY KEY,
    id_entrega               INT NOT NULL,
    descricao                VARCHAR(100) NOT NULL,
    peso                     DECIMAL(10,2) NOT NULL,
    largura                  DECIMAL(10,2) NOT NULL,
    profundidade             DECIMAL(10,2) NOT NULL,
    altura                   DECIMAL(10,2) NOT NULL,
    id_produto               INT NOT NULL,
    valor_venda              DECIMAL(10,2),
    custo_transporte_alocado DECIMAL(10,2)
);

CREATE TABLE PAGAMENTO (
    id_pagamento      INT AUTO_INCREMENT PRIMARY KEY,
    id_entrega        INT NOT NULL UNIQUE,
    valor             DECIMAL(10,2),
    data_pagamento    DATE,
    forma_pagamento   VARCHAR(50),
    status_pagamento  VARCHAR(50) NOT NULL,
    CONSTRAINT ck_pagamento_status CHECK (status_pagamento IN
        ('pendente', 'aprovado', 'recusado', 'estornado'))
);
