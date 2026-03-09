# 🛒 E-Commerce Database — Projeto Lógico de Banco de Dados

> **Desafio de Projeto — DIO (Digital Innovation One)**  
> Modelagem e implementação de um banco de dados relacional para um cenário de e-commerce.

---

## 📋 Descrição do Projeto

Este projeto implementa o **esquema lógico completo** de um banco de dados para um sistema de e-commerce, contemplando todos os refinamentos propostos no módulo de modelagem conceitual da DIO.

O banco de dados foi projetado para gerenciar clientes (PF e PJ), produtos, fornecedores, vendedores do marketplace, pedidos, múltiplas formas de pagamento e o rastreamento de entregas.

---

## 🗂️ Esquema Lógico

### Diagrama de Entidades e Relacionamentos (resumo textual)

```
Cliente ──┬── ClientePF  (herança exclusiva: tipo = 'PF')
          └── ClientePJ  (herança exclusiva: tipo = 'PJ')

Cliente ──< FormaPagamento   (1 cliente → N formas de pagamento)

Cliente ──< Pedido ──< ItemPedido >── Produto
                  └── FormaPagamento
                  └── Entrega (1:1)

Produto >──< Fornecedor       (via FornecedorProduto)
Produto >──< Vendedor         (via VendedorProduto)
Produto >──< Estoque          (via ProdutoEstoque)
```

---

## 🏗️ Estrutura das Tabelas

### Cliente (superentidade — herança exclusiva)
| Coluna        | Tipo              | Restrição              |
|---------------|-------------------|------------------------|
| idCliente     | INT AUTO_INCREMENT| PK                     |
| email         | VARCHAR(100)      | NOT NULL, UNIQUE       |
| telefone      | VARCHAR(20)       |                        |
| endereco      | VARCHAR(255)      | NOT NULL               |
| dataCadastro  | DATE              | DEFAULT CURRENT_DATE   |
| tipo          | ENUM('PF','PJ')   | NOT NULL               |

### ClientePF (entidade especializada)
| Coluna         | Tipo         | Restrição            |
|----------------|--------------|----------------------|
| idClientePF    | INT          | PK, FK → Cliente     |
| nome           | VARCHAR(100) | NOT NULL             |
| cpf            | CHAR(11)     | NOT NULL, UNIQUE     |
| dataNascimento | DATE         |                      |

### ClientePJ (entidade especializada)
| Coluna      | Tipo         | Restrição            |
|-------------|--------------|----------------------|
| idClientePJ | INT          | PK, FK → Cliente     |
| razaoSocial | VARCHAR(150) | NOT NULL             |
| cnpj        | CHAR(14)     | NOT NULL, UNIQUE     |
| nomeFantasia| VARCHAR(100) |                      |

### FormaPagamento *(refinamento: múltiplas formas por cliente)*
| Coluna           | Tipo    | Restrição              |
|------------------|---------|------------------------|
| idFormaPagamento | INT     | PK AUTO_INCREMENT       |
| idCliente        | INT     | FK → Cliente           |
| tipo             | ENUM    | Cartão/PIX/Boleto/etc. |
| descricao        | VARCHAR |                        |

### Pedido
| Coluna           | Tipo            | Restrição                   |
|------------------|-----------------|-----------------------------|
| idPedido         | INT             | PK AUTO_INCREMENT           |
| idCliente        | INT             | FK → Cliente                |
| idFormaPagamento | INT             | FK → FormaPagamento         |
| status           | ENUM            | Em processamento→Entregue   |
| frete            | DECIMAL(10,2)   | DEFAULT 0.00                |
| dataPedido       | DATETIME        | DEFAULT CURRENT_TIMESTAMP   |

### Entrega *(refinamento: status + código de rastreio)*
| Coluna          | Tipo         | Restrição               |
|-----------------|--------------|-------------------------|
| idEntrega       | INT          | PK AUTO_INCREMENT       |
| idPedido        | INT          | FK → Pedido, UNIQUE     |
| status          | ENUM         | Aguardando→Entregue     |
| codigoRastreio  | VARCHAR(50)  | Pode ser NULL           |
| previsaoEntrega | DATE         |                        |
| dataEntregaReal | DATE         |                        |
| transportadora  | VARCHAR(100) |                        |

### Produto
| Coluna    | Tipo           | Restrição                  |
|-----------|----------------|----------------------------|
| idProduto | INT            | PK AUTO_INCREMENT          |
| nome      | VARCHAR(100)   | NOT NULL                   |
| categoria | ENUM           | Eletrônico/Livro/etc.      |
| valor     | DECIMAL(10,2)  | NOT NULL, CHECK >= 0       |

### Estoque / ProdutoEstoque
Controla a localização física e quantidade disponível de cada produto por centro de distribuição.

### Fornecedor / FornecedorProduto
Relacionamento N:N entre fornecedores e produtos com atributo de preço fornecido.

### Vendedor / VendedorProduto
Relacionamento N:N de marketplace: vendedores terceiros que anunciam produtos.

---

## ✅ Refinamentos Implementados

| Refinamento | Implementação |
|-------------|---------------|
| **Cliente PF e PJ** | Herança exclusiva com tabela `Cliente` (supertipo) + `ClientePF` e `ClientePJ` (subtipos). Coluna `tipo ENUM('PF','PJ')` garante exclusividade. |
| **Múltiplas formas de pagamento** | Tabela `FormaPagamento` com FK para `Cliente` (1:N). Pedido referencia uma forma de pagamento específica. |
| **Entrega com status e rastreio** | Tabela `Entrega` com relação 1:1 com `Pedido`, contendo `status ENUM`, `codigoRastreio`, `previsaoEntrega`, `dataEntregaReal` e `transportadora`. |

---

## 📊 Queries Implementadas

O arquivo `ecommerce_queries.sql` contém **22 queries** organizadas por tipo:

### SELECT simples
- Q1 — Listar clientes PF com dados pessoais
- Q2 — Catálogo completo de produtos
- Q3 — Todos os pedidos com forma de pagamento

### WHERE (filtros)
- Q4 — Pedidos entregues com informações de entrega
- Q5 — Eletrônicos acima de R$ 1.000
- Q6 — Clientes de 2024 que fizeram compras

### Atributos Derivados
- Q7 — Valor total do pedido (subtotal + frete)
- Q8 — Margem bruta por produto (preço venda vs custo fornecedor)
- Q9 — Valor total imobilizado em estoque
- Q10 — Idade calculada dos clientes PF

### ORDER BY
- Q11 — Catálogo por categoria + faixa de preço calculada
- Q12 — Ranking de clientes por total gasto

### HAVING
- Q13 — Clientes recorrentes (mais de 1 pedido)
- Q14 — Fornecedores com portfólio amplo (>2 produtos)
- Q15 — Categorias com ticket médio > R$ 500
- Q16 — Centros de distribuição com >200 unidades

### JOINs complexos
- Q17 — **Vendedores que também são fornecedores** (por CNPJ)
- Q18 — Produtos × fornecedores × estoque
- Q19 — **Nome dos fornecedores e seus produtos**
- Q20 — Histórico completo de pedidos (cliente + itens + pagamento + entrega)
- Q21 — Produtos do marketplace com status de estoque
- Q22 — Análise de desempenho por transportadora

---

## 🚀 Como Executar

### Pré-requisitos
- MySQL 8.0+ ou MariaDB 10.5+

### Passos

```bash
# 1. Clonar o repositório
git clone https://github.com/seu-usuario/ecommerce-dio-db.git
cd ecommerce-dio-db

# 2. Criar o schema e inserir dados
mysql -u root -p < ecommerce_schema.sql

# 3. Executar as queries de análise
mysql -u root -p ecommerce_dio < ecommerce_queries.sql
```

Ou pelo MySQL Workbench / DBeaver: abra os arquivos `.sql` e execute na ordem indicada.

---

## 🛠️ Tecnologias

- **MySQL 8.0** — SGBD relacional
- **SQL** — DDL (CREATE/DROP), DML (INSERT), DQL (SELECT)
- Conceitos: **Normalização**, **Constraints**, **Herança de tabelas**, **Relacionamentos N:N**

---

## 👤 Autor

Projeto desenvolvido como parte do Bootcamp DIO — Módulo de Banco de Dados Relacionais.

---

## 📄 Licença

MIT
