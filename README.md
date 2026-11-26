# Cenário 1 – Sistema de Gestão de Entregas e Logística

Trabalho final da disciplina **Ambiente de Dados – 26.2**, Universidade de Fortaleza.
Professora: **Isaura Cardoso**

## Descrição

Sistema para uma empresa de transporte e logística controlar as entregas realizadas para seus clientes. O banco registra clientes e endereços, motoristas (funcionários com CNH), frota de veículos com características técnicas e manutenções, pedidos de entrega com cálculo de frete e pagamento, alocação de veículo e motorista compatíveis com a carga, rotas com trechos e pontos de parada, e o histórico de status de cada entrega.

## Entregáveis

Conforme solicitado no enunciado:

| Item | Localização |
|---|---|
| Diagrama Entidade-Relacionamento (DER) | `docs/modelagem/DER_cenario1.png` |
| Modelo Entidade-Relacionamento (MER), 3ª forma normal | `docs/modelagem/MER_cenario1.png` |
| Script de criação do banco e tabelas | `sql/01_criacao_banco.sql` |
| Script de criação das Foreign Keys (separado) | `sql/02_foreign_keys.sql` |
| Script de carga de dados | `sql/03_carga_dados.sql` |
| Scripts SQL dos relatórios (6 consultas) | `sql/04_consultas.sql` |
| Apresentação de slides | `docs/apresentacao/Cenario1_Apresentacao.pptx` |

## Ordem de execução

Os scripts devem ser executados nesta ordem, pois a carga depende das tabelas e das chaves estrangeiras, e as consultas dependem dos dados carregados:

1. `sql/01_criacao_banco.sql` cria o banco `logistica_entregas` e todas as tabelas, sem chaves estrangeiras.
2. `sql/02_foreign_keys.sql` adiciona as chaves estrangeiras (`ALTER TABLE ... ADD CONSTRAINT`).
3. `sql/03_carga_dados.sql` insere os dados de teste.
4. `sql/04_consultas.sql` executa os seis relatórios.

Exemplo no MySQL:

```bash
mysql -u <usuario> -p < sql/01_criacao_banco.sql
mysql -u <usuario> -p < sql/02_foreign_keys.sql
mysql -u <usuario> -p < sql/03_carga_dados.sql
mysql -u <usuario> -p < sql/04_consultas.sql
```

Requisito: MySQL 8.0 ou superior, por causa das expressões de tabela recursivas (`WITH RECURSIVE`) usadas na carga.

## Relatórios

| # | Relatório | Objetivo |
|---|---|---|
| 1 | Entregas Concluídas no Mês | Auditar o faturamento das entregas concluídas no mês de referência, com datas formatadas, ordenado pelo maior valor. |
| 2 | Desempenho dos Motoristas (Ranking) | Avaliar a produtividade dos motoristas com mais de 5 entregas, com total, valor médio e média mensal. |
| 3 | Status de Entregas por Cliente | Comparar entregas pendentes e concluídas por cliente, usando agregação condicional (pivot). |
| 4 | Clientes Ativos (Último Trimestre) | Identificar clientes de alta frequência, com mais de 3 pedidos no último trimestre. |
| 5 | Top 5 Motoristas (Eficiência/Tempo) | Ranquear os 5 motoristas com menor tempo médio de entrega, em horas, com funções de data e hora. |
| 6 | Lucratividade por Produto Transportado | Calcular valor médio de venda, custo médio de transporte, lucro médio e margem percentual por produto. |

## Modelagem

O modelo foi construído na 3ª forma normal. Entre as decisões de projeto:

- **Motorista como especialização de Funcionário:** a tabela `MOTORISTA` usa a mesma chave de `FUNCIONARIO`, guardando apenas os dados específicos da função (CNH, categoria e validade).
- **Compatibilidade veículo x CNH:** a tabela associativa `TIPO_VEICULO_CATEGORIA_CNH` registra quais categorias de habilitação podem dirigir cada tipo de veículo.
- **Endereços de coleta e entrega:** ambos apontam para `ENDERECO`, evitando repetição de dados de localização.
- **Histórico de status:** `HISTORICO_STATUS` registra as mudanças de situação de cada entrega, separado de `ENTREGA`.
- **Pagamento único por entrega:** `PAGAMENTO` possui `id_entrega` como `UNIQUE`.
- **Restrições de domínio:** `CHECK` nos status de entrega e de pagamento.

## Estrutura do repositório

```
cenario-1-entregas/
├── README.md
├── docs/
│   ├── enunciado/
│   └── modelagem/
│       ├── DER_cenario1.png
│       └── MER_cenario1.png
│   
│       
└── sql/
    ├── 01_criacao_banco.sql
    ├── 02_foreign_keys.sql
    ├── 03_carga_dados.sql
    └── 04_consultas.sql
```