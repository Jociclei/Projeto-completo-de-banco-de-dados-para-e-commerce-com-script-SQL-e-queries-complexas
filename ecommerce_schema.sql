-- ============================================================
-- PROJETO LÓGICO DE BANCO DE DADOS - E-COMMERCE
-- Desafio DIO - Modelagem e Implementação de Banco de Dados
-- ============================================================

-- Criação e seleção do banco de dados
DROP DATABASE IF EXISTS ecommerce_dio;
CREATE DATABASE ecommerce_dio CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ecommerce_dio;

-- ============================================================
-- TABELAS DE CLIENTE (PJ e PF - herança exclusiva)
-- ============================================================

CREATE TABLE Cliente (
    idCliente       INT             NOT NULL AUTO_INCREMENT,
    email           VARCHAR(100)    NOT NULL,
    telefone        VARCHAR(20),
    endereco        VARCHAR(255)    NOT NULL,
    dataCadastro    DATE            NOT NULL DEFAULT (CURRENT_DATE),
    tipo            ENUM('PF','PJ') NOT NULL,
    PRIMARY KEY (idCliente),
    UNIQUE KEY uq_cliente_email (email)
);

CREATE TABLE ClientePF (
    idClientePF     INT             NOT NULL,
    nome            VARCHAR(100)    NOT NULL,
    cpf             CHAR(11)        NOT NULL,
    dataNascimento  DATE,
    PRIMARY KEY (idClientePF),
    UNIQUE KEY uq_cpf (cpf),
    CONSTRAINT fk_clientepf_cliente
        FOREIGN KEY (idClientePF) REFERENCES Cliente(idCliente)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE ClientePJ (
    idClientePJ     INT             NOT NULL,
    razaoSocial     VARCHAR(150)    NOT NULL,
    cnpj            CHAR(14)        NOT NULL,
    nomeFantasia    VARCHAR(100),
    PRIMARY KEY (idClientePJ),
    UNIQUE KEY uq_cnpj (cnpj),
    CONSTRAINT fk_clientepj_cliente
        FOREIGN KEY (idClientePJ) REFERENCES Cliente(idCliente)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ============================================================
-- FORMAS DE PAGAMENTO (1 pedido pode ter N formas)
-- ============================================================

CREATE TABLE FormaPagamento (
    idFormaPagamento    INT             NOT NULL AUTO_INCREMENT,
    idCliente           INT             NOT NULL,
    tipo                ENUM('Cartão de Crédito','Cartão de Débito','PIX','Boleto','Transferência') NOT NULL,
    descricao           VARCHAR(100),
    PRIMARY KEY (idFormaPagamento),
    CONSTRAINT fk_formapag_cliente
        FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ============================================================
-- VENDEDOR / TERCEIRO
-- ============================================================

CREATE TABLE Vendedor (
    idVendedor      INT             NOT NULL AUTO_INCREMENT,
    razaoSocial     VARCHAR(150)    NOT NULL,
    nomeAbstrato    VARCHAR(100),
    cnpj            CHAR(14)        NOT NULL,
    contato         VARCHAR(20),
    PRIMARY KEY (idVendedor),
    UNIQUE KEY uq_vendedor_cnpj (cnpj)
);

-- ============================================================
-- FORNECEDOR
-- ============================================================

CREATE TABLE Fornecedor (
    idFornecedor    INT             NOT NULL AUTO_INCREMENT,
    razaoSocial     VARCHAR(150)    NOT NULL,
    cnpj            CHAR(14)        NOT NULL,
    contato         VARCHAR(20),
    PRIMARY KEY (idFornecedor),
    UNIQUE KEY uq_fornecedor_cnpj (cnpj)
);

-- ============================================================
-- PRODUTO
-- ============================================================

CREATE TABLE Produto (
    idProduto       INT             NOT NULL AUTO_INCREMENT,
    nome            VARCHAR(100)    NOT NULL,
    categoria       ENUM('Eletrônico','Vestimenta','Brinquedo','Alimento','Móvel','Livro','Outro') NOT NULL,
    descricao       TEXT,
    valor           DECIMAL(10,2)   NOT NULL,
    PRIMARY KEY (idProduto),
    CONSTRAINT chk_produto_valor CHECK (valor >= 0)
);

-- ============================================================
-- ESTOQUE
-- ============================================================

CREATE TABLE Estoque (
    idEstoque       INT             NOT NULL AUTO_INCREMENT,
    local           VARCHAR(100)    NOT NULL,
    PRIMARY KEY (idEstoque)
);

CREATE TABLE ProdutoEstoque (
    idProduto       INT             NOT NULL,
    idEstoque       INT             NOT NULL,
    quantidade      INT             NOT NULL DEFAULT 0,
    PRIMARY KEY (idProduto, idEstoque),
    CONSTRAINT chk_estoque_qtd CHECK (quantidade >= 0),
    CONSTRAINT fk_prodestoque_produto
        FOREIGN KEY (idProduto) REFERENCES Produto(idProduto)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_prodestoque_estoque
        FOREIGN KEY (idEstoque) REFERENCES Estoque(idEstoque)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ============================================================
-- RELACIONAMENTO FORNECEDOR ↔ PRODUTO
-- ============================================================

CREATE TABLE FornecedorProduto (
    idFornecedor    INT             NOT NULL,
    idProduto       INT             NOT NULL,
    precoFornecido  DECIMAL(10,2)   NOT NULL,
    PRIMARY KEY (idFornecedor, idProduto),
    CONSTRAINT fk_fornprod_fornecedor
        FOREIGN KEY (idFornecedor) REFERENCES Fornecedor(idFornecedor)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_fornprod_produto
        FOREIGN KEY (idProduto) REFERENCES Produto(idProduto)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ============================================================
-- RELACIONAMENTO VENDEDOR ↔ PRODUTO (marketplace)
-- ============================================================

CREATE TABLE VendedorProduto (
    idVendedor      INT             NOT NULL,
    idProduto       INT             NOT NULL,
    quantidade      INT             NOT NULL DEFAULT 0,
    PRIMARY KEY (idVendedor, idProduto),
    CONSTRAINT fk_vendprod_vendedor
        FOREIGN KEY (idVendedor) REFERENCES Vendedor(idVendedor)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_vendprod_produto
        FOREIGN KEY (idProduto) REFERENCES Produto(idProduto)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ============================================================
-- PEDIDO
-- ============================================================

CREATE TABLE Pedido (
    idPedido            INT             NOT NULL AUTO_INCREMENT,
    idCliente           INT             NOT NULL,
    idFormaPagamento    INT             NOT NULL,
    status              ENUM('Em processamento','Confirmado','Em transporte','Entregue','Cancelado') NOT NULL DEFAULT 'Em processamento',
    descricao           TEXT,
    frete               DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
    dataPedido          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (idPedido),
    CONSTRAINT fk_pedido_cliente
        FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pedido_pagamento
        FOREIGN KEY (idFormaPagamento) REFERENCES FormaPagamento(idFormaPagamento)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ============================================================
-- ITENS DO PEDIDO (relação Pedido ↔ Produto)
-- ============================================================

CREATE TABLE ItemPedido (
    idPedido        INT             NOT NULL,
    idProduto       INT             NOT NULL,
    quantidade      INT             NOT NULL,
    precoUnitario   DECIMAL(10,2)   NOT NULL,
    PRIMARY KEY (idPedido, idProduto),
    CONSTRAINT chk_item_qtd CHECK (quantidade > 0),
    CONSTRAINT fk_itempedido_pedido
        FOREIGN KEY (idPedido) REFERENCES Pedido(idPedido)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_itempedido_produto
        FOREIGN KEY (idProduto) REFERENCES Produto(idProduto)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ============================================================
-- ENTREGA (status + código de rastreio)
-- ============================================================

CREATE TABLE Entrega (
    idEntrega           INT             NOT NULL AUTO_INCREMENT,
    idPedido            INT             NOT NULL,
    status              ENUM('Aguardando envio','Coletado','Em trânsito','Saiu para entrega','Entregue','Devolvido') NOT NULL DEFAULT 'Aguardando envio',
    codigoRastreio      VARCHAR(50),
    previsaoEntrega     DATE,
    dataEntregaReal     DATE,
    transportadora      VARCHAR(100),
    PRIMARY KEY (idEntrega),
    UNIQUE KEY uq_entrega_pedido (idPedido),
    CONSTRAINT fk_entrega_pedido
        FOREIGN KEY (idPedido) REFERENCES Pedido(idPedido)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ============================================================
-- INSERÇÃO DE DADOS DE TESTE
-- ============================================================

-- Clientes PF
INSERT INTO Cliente (email, telefone, endereco, dataCadastro, tipo) VALUES
('ana.silva@email.com',    '11999991111', 'Rua das Flores, 10 - SP', '2024-01-15', 'PF'),
('carlos.souza@email.com', '21988882222', 'Av. Brasil, 200 - RJ',    '2024-02-20', 'PF'),
('julia.lima@email.com',   '31977773333', 'Rua Minas, 50 - BH',      '2024-03-10', 'PF'),
('pedro.rocha@email.com',  '41966664444', 'Rua Paraná, 80 - CWB',    '2024-04-05', 'PF');

-- Clientes PJ
INSERT INTO Cliente (email, telefone, endereco, dataCadastro, tipo) VALUES
('contato@techsolutions.com', '1133331111', 'Av. Paulista, 1000 - SP', '2024-01-20', 'PJ'),
('vendas@lojamodas.com',      '2122221111', 'Rua da Moda, 300 - RJ',   '2024-02-15', 'PJ');

INSERT INTO ClientePF (idClientePF, nome, cpf, dataNascimento) VALUES
(1, 'Ana Silva',    '12345678901', '1990-05-20'),
(2, 'Carlos Souza', '23456789012', '1985-08-15'),
(3, 'Júlia Lima',   '34567890123', '1992-11-30'),
(4, 'Pedro Rocha',  '45678901234', '1988-03-22');

INSERT INTO ClientePJ (idClientePJ, razaoSocial, cnpj, nomeFantasia) VALUES
(5, 'Tech Solutions Ltda', '12345678000101', 'TechSol'),
(6, 'Loja Modas Eireli',   '98765432000109', 'ModaFácil');

-- Formas de Pagamento
INSERT INTO FormaPagamento (idCliente, tipo, descricao) VALUES
(1, 'Cartão de Crédito', 'Visa final 1234'),
(1, 'PIX',               'PIX pessoal'),
(2, 'Boleto',            'Boleto bancário'),
(3, 'Cartão de Débito',  'Mastercard final 5678'),
(3, 'PIX',               'PIX pessoal'),
(4, 'Cartão de Crédito', 'Amex final 9999'),
(5, 'Transferência',     'Transferência corporativa'),
(6, 'Boleto',            'Boleto empresarial');

-- Fornecedores
INSERT INTO Fornecedor (razaoSocial, cnpj, contato) VALUES
('Eletrônicos Brasil S.A.',   '11111111000111', '1140001111'),
('Confecções do Norte Ltda',  '22222222000122', '9240002222'),
('Distribuidora Geral Ltda',  '33333333000133', '3140003333'),
('TechParts Importadora',     '44444444000144', '1140004444');

-- Vendedores
INSERT INTO Vendedor (razaoSocial, nomeAbstrato, cnpj, contato) VALUES
('Marketplace Alpha Ltda',  'Alpha Store',  '55555555000155', '1150005555'),
('Beta Comércio Eireli',     'Beta Shop',    '66666666000166', '2150006666'),
-- CNPJ igual ao Fornecedor 1 para testar "vendedor também é fornecedor"
('Eletrônicos Brasil S.A.',  'EleBrasil',   '11111111000111', '1140001111');

-- Produtos
INSERT INTO Produto (nome, categoria, descricao, valor) VALUES
('Smartphone X Pro',    'Eletrônico',  'Tela 6.5", 128GB',           2499.90),
('Notebook UltraSlim',  'Eletrônico',  'Intel i7, 16GB RAM, 512 SSD', 5299.00),
('Camiseta Polo',       'Vestimenta',  'Algodão 100%, tamanhos P-GG', 89.90),
('Calça Jeans Slim',    'Vestimenta',  'Jeans premium azul',          199.90),
('LEGO Clássico 500pç', 'Brinquedo',  'Blocos de montar 500 peças',  349.90),
('Livro: SQL Avançado', 'Livro',      'Guia completo de SQL',         79.90),
('Monitor 27" 4K',      'Eletrônico',  'IPS, 144Hz, HDR',            1899.90),
('Fone Bluetooth NC',   'Eletrônico',  'Cancelamento de ruído ativo', 599.90);

-- Estoques
INSERT INTO Estoque (local) VALUES
('Centro de Distribuição SP'),
('Centro de Distribuição RJ'),
('Armazém BH');

-- ProdutoEstoque
INSERT INTO ProdutoEstoque (idProduto, idEstoque, quantidade) VALUES
(1, 1, 150), (1, 2, 80),
(2, 1, 60),
(3, 1, 300), (3, 3, 200),
(4, 1, 150), (4, 2, 100),
(5, 3, 75),
(6, 1, 200), (6, 3, 120),
(7, 1, 40),  (7, 2, 30),
(8, 1, 90),  (8, 2, 60);

-- FornecedorProduto
INSERT INTO FornecedorProduto (idFornecedor, idProduto, precoFornecido) VALUES
(1, 1, 1800.00), (1, 2, 3900.00), (1, 7, 1400.00), (1, 8, 420.00),
(2, 3, 45.00),   (2, 4, 110.00),
(3, 5, 200.00),  (3, 6, 40.00),
(4, 1, 1750.00), (4, 7, 1380.00);

-- VendedorProduto
INSERT INTO VendedorProduto (idVendedor, idProduto, quantidade) VALUES
(1, 1, 50), (1, 2, 20), (1, 7, 15),
(2, 3, 100),(2, 4, 80), (2, 5, 30),
(3, 1, 40), (3, 8, 25);

-- Pedidos
INSERT INTO Pedido (idCliente, idFormaPagamento, status, descricao, frete, dataPedido) VALUES
(1, 1, 'Entregue',        'Pedido mensal Ana',         15.90, '2024-06-01 10:00:00'),
(1, 2, 'Entregue',        'Segunda compra Ana',          0.00, '2024-07-15 14:30:00'),
(2, 3, 'Em transporte',   'Pedido Carlos',              22.50, '2024-08-10 09:15:00'),
(3, 4, 'Confirmado',      'Pedido Júlia',                9.90, '2024-09-05 16:00:00'),
(3, 5, 'Em processamento','Segunda compra Júlia',       12.00, '2024-10-01 11:20:00'),
(4, 6, 'Cancelado',       'Pedido cancelado Pedro',     18.00, '2024-10-20 08:45:00'),
(5, 7, 'Entregue',        'Compra corporativa TechSol', 50.00, '2024-11-01 10:00:00'),
(6, 8, 'Confirmado',      'Compra Loja Modas',          30.00, '2024-11-15 15:30:00');

-- ItensPedido
INSERT INTO ItemPedido (idPedido, idProduto, quantidade, precoUnitario) VALUES
(1, 1, 1, 2499.90), (1, 8, 1, 599.90),
(2, 6, 2, 79.90),
(3, 2, 1, 5299.00),
(4, 3, 3, 89.90),   (4, 4, 1, 199.90),
(5, 5, 2, 349.90),
(6, 7, 1, 1899.90),
(7, 2, 2, 5299.00), (7, 7, 3, 1899.90),
(8, 3, 10, 89.90),  (8, 4, 5, 199.90);

-- Entregas
INSERT INTO Entrega (idPedido, status, codigoRastreio, previsaoEntrega, dataEntregaReal, transportadora) VALUES
(1, 'Entregue',       'BR123456789BR', '2024-06-05', '2024-06-04', 'Correios'),
(2, 'Entregue',       'BR987654321BR', '2024-07-20', '2024-07-19', 'Jadlog'),
(3, 'Em trânsito',    'FX112233445BR', '2024-08-16', NULL,         'FedEx'),
(4, 'Coletado',       'JD556677889BR', '2024-09-12', NULL,         'Jadlog'),
(5, 'Aguardando envio', NULL,          '2024-10-08', NULL,         NULL),
(7, 'Entregue',       'CR001122334BR', '2024-11-07', '2024-11-06', 'Correios'),
(8, 'Coletado',       'JD998877665BR', '2024-11-21', NULL,         'Jadlog');
