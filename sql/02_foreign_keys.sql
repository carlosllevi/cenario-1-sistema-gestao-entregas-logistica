USE logistica_entregas;
-- ALTER TABLE FK's

-- Cliente e telefones
ALTER TABLE CLIENTE
    ADD CONSTRAINT fk_cliente_endereco
        FOREIGN KEY (id_endereco) REFERENCES ENDERECO (id_endereco);

ALTER TABLE TELEFONE_CLIENTE
    ADD CONSTRAINT fk_telefone_cliente
        FOREIGN KEY (id_cliente) REFERENCES CLIENTE (id_cliente);

-- Veículo e manutenção
ALTER TABLE VEICULO
    ADD CONSTRAINT fk_veiculo_tipo_veiculo
        FOREIGN KEY (id_tipo_veiculo) REFERENCES TIPO_VEICULO (id_tipo_veiculo);

ALTER TABLE MANUTENCAO
    ADD CONSTRAINT fk_manutencao_veiculo
        FOREIGN KEY (id_veiculo) REFERENCES VEICULO (id_veiculo),
    ADD CONSTRAINT fk_manutencao_tipo
        FOREIGN KEY (id_tipo_manutencao) REFERENCES TIPO_MANUTENCAO (id_tipo_manutencao);

-- Tipo de veículo x categoria CNH (tabela associativa)
ALTER TABLE TIPO_VEICULO_CATEGORIA_CNH
    ADD CONSTRAINT fk_tvcc_tipo_veiculo
        FOREIGN KEY (id_tipo_veiculo) REFERENCES TIPO_VEICULO (id_tipo_veiculo),
    ADD CONSTRAINT fk_tvcc_categoria
        FOREIGN KEY (id_categoria) REFERENCES CATEGORIA_CNH (id_categoria);

-- Motorista
ALTER TABLE MOTORISTA
    ADD CONSTRAINT fk_motorista_funcionario
        FOREIGN KEY (id_funcionario) REFERENCES FUNCIONARIO (id_funcionario),
    ADD CONSTRAINT fk_motorista_categoria
        FOREIGN KEY (id_categoria) REFERENCES CATEGORIA_CNH (id_categoria);

-- Rota e trecho
ALTER TABLE TRECHO
    ADD CONSTRAINT fk_trecho_rota
        FOREIGN KEY (id_rota) REFERENCES ROTA (id_rota);

-- Entrega
ALTER TABLE ENTREGA
    ADD CONSTRAINT fk_entrega_veiculo
        FOREIGN KEY (id_veiculo) REFERENCES VEICULO (id_veiculo),
    ADD CONSTRAINT fk_entrega_rota
        FOREIGN KEY (id_rota) REFERENCES ROTA (id_rota),
    ADD CONSTRAINT fk_entrega_motorista
        FOREIGN KEY (id_motorista) REFERENCES MOTORISTA (id_funcionario),
    ADD CONSTRAINT fk_entrega_cliente
        FOREIGN KEY (id_cliente) REFERENCES CLIENTE (id_cliente),
    ADD CONSTRAINT fk_entrega_tipo_carga
        FOREIGN KEY (id_tipo_carga) REFERENCES TIPO_CARGA (id_tipo_carga),
    ADD CONSTRAINT fk_entrega_endereco_coleta
        FOREIGN KEY (id_endereco_coleta) REFERENCES ENDERECO (id_endereco),
    ADD CONSTRAINT fk_entrega_endereco_entrega
        FOREIGN KEY (id_endereco_entrega) REFERENCES ENDERECO (id_endereco);

-- Histórico de status, volumes e pagamento
ALTER TABLE HISTORICO_STATUS
    ADD CONSTRAINT fk_historico_entrega
        FOREIGN KEY (id_entrega) REFERENCES ENTREGA (id_entrega);

ALTER TABLE VOLUME
    ADD CONSTRAINT fk_volume_entrega
        FOREIGN KEY (id_entrega) REFERENCES ENTREGA (id_entrega),
    ADD CONSTRAINT fk_volume_produto
        FOREIGN KEY (id_produto) REFERENCES PRODUTO (id_produto);

ALTER TABLE PAGAMENTO
    ADD CONSTRAINT fk_pagamento_entrega
        FOREIGN KEY (id_entrega) REFERENCES ENTREGA (id_entrega);