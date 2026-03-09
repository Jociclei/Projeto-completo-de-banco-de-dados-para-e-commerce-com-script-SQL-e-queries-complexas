-- ============================================================
-- QUERIES SQL - PROJETO E-COMMERCE DIO
-- Consultas complexas para análise de dados
-- ============================================================

USE ecommerce_dio;

-- ============================================================
-- 1. RECUPERAÇÕES SIMPLES COM SELECT
-- ============================================================

-- Q1: Listar todos os clientes PF com seus dados pessoais
-- Pergunta: Quais são os clientes pessoa física cadastrados?
SELECT
    c.idCliente,
    pf.nome,
    pf.cpf,
    c.email,
    c.telefone,
    c.endereco,
    c.dataCadastro
FROM Cliente c
JOIN ClientePF pf ON c.idCliente = pf.idClientePF
ORDER BY pf.nome;

-- Q2: Listar todos os produtos com seus valores
-- Pergunta: Qual é o catálogo completo de produtos?
SELECT
    idProduto,
    nome,
    categoria,
    descricao,
    valor
FROM Produto
ORDER BY categoria, nome;

-- Q3: Listar todos os pedidos com status e data
-- Pergunta: Quais pedidos estão registrados no sistema?
SELECT
    p.idPedido,
    p.dataPedido,
    p.status,
    p.frete,
    fp.tipo AS formaPagamento
FROM Pedido p
JOIN FormaPagamento fp ON p.idFormaPagamento = fp.idFormaPagamento
ORDER BY p.dataPedido DESC;


-- ============================================================
-- 2. FILTROS COM WHERE
-- ============================================================

-- Q4: Pedidos com status 'Entregue'
-- Pergunta: Quais pedidos já foram entregues com sucesso?
SELECT
    p.idPedido,
    p.dataPedido,
    p.frete,
    e.codigoRastreio,
    e.dataEntregaReal,
    e.transportadora
FROM Pedido p
JOIN Entrega e ON p.idPedido = e.idPedido
WHERE p.status = 'Entregue'
ORDER BY e.dataEntregaReal DESC;

-- Q5: Produtos da categoria 'Eletrônico' com valor acima de R$ 1.000
-- Pergunta: Quais eletrônicos premium (acima de R$1.000) estão disponíveis?
SELECT
    idProduto,
    nome,
    valor
FROM Produto
WHERE categoria = 'Eletrônico'
  AND valor > 1000.00
ORDER BY valor DESC;

-- Q6: Clientes cadastrados em 2024 que fizeram ao menos 1 pedido
-- Pergunta: Quais clientes novos de 2024 já realizaram compras?
SELECT DISTINCT
    c.idCliente,
    COALESCE(pf.nome, pj.razaoSocial) AS nomeCliente,
    c.tipo,
    c.dataCadastro
FROM Cliente c
LEFT JOIN ClientePF pf ON c.idCliente = pf.idClientePF
LEFT JOIN ClientePJ pj ON c.idCliente = pj.idClientePJ
JOIN Pedido p ON c.idCliente = p.idCliente
WHERE YEAR(c.dataCadastro) = 2024
ORDER BY c.dataCadastro;


-- ============================================================
-- 3. ATRIBUTOS DERIVADOS (expressões calculadas)
-- ============================================================

-- Q7: Valor total de cada pedido (sem frete e com frete)
-- Pergunta: Qual é o valor total gasto em cada pedido, incluindo frete?
SELECT
    p.idPedido,
    p.dataPedido,
    COALESCE(pf.nome, pj.razaoSocial)           AS nomeCliente,
    SUM(ip.quantidade * ip.precoUnitario)        AS subtotal,
    p.frete,
    SUM(ip.quantidade * ip.precoUnitario) + p.frete AS totalComFrete,
    fp.tipo                                      AS formaPagamento
FROM Pedido p
JOIN Cliente c ON p.idCliente = c.idCliente
LEFT JOIN ClientePF pf ON c.idCliente = pf.idClientePF
LEFT JOIN ClientePJ pj ON c.idCliente = pj.idClientePJ
JOIN ItemPedido ip ON p.idPedido = ip.idPedido
JOIN FormaPagamento fp ON p.idFormaPagamento = fp.idFormaPagamento
GROUP BY p.idPedido, p.dataPedido, nomeCliente, p.frete, fp.tipo
ORDER BY totalComFrete DESC;

-- Q8: Margem bruta por produto (preço de venda vs menor preço de fornecedor)
-- Pergunta: Qual é a margem estimada de lucro bruto por produto?
SELECT
    pr.idProduto,
    pr.nome,
    pr.categoria,
    pr.valor                                        AS precoVenda,
    MIN(fp.precoFornecido)                          AS menorCustoFornecedor,
    pr.valor - MIN(fp.precoFornecido)               AS margemBruta,
    ROUND((pr.valor - MIN(fp.precoFornecido))
          / pr.valor * 100, 2)                      AS margemPercent
FROM Produto pr
JOIN FornecedorProduto fp ON pr.idProduto = fp.idProduto
GROUP BY pr.idProduto, pr.nome, pr.categoria, pr.valor
ORDER BY margemPercent DESC;

-- Q9: Quantidade total em estoque por produto e valor total em estoque
-- Pergunta: Qual é o valor total imobilizado em estoque por produto?
SELECT
    pr.idProduto,
    pr.nome,
    pr.categoria,
    SUM(pe.quantidade)                          AS qtdTotalEstoque,
    pr.valor                                    AS precoUnitario,
    SUM(pe.quantidade) * pr.valor               AS valorTotalEstoque
FROM Produto pr
JOIN ProdutoEstoque pe ON pr.idProduto = pe.idProduto
GROUP BY pr.idProduto, pr.nome, pr.categoria, pr.valor
ORDER BY valorTotalEstoque DESC;

-- Q10: Idade dos clientes PF calculada dinamicamente
-- Pergunta: Qual é a idade atual de cada cliente pessoa física?
SELECT
    pf.nome,
    pf.cpf,
    pf.dataNascimento,
    TIMESTAMPDIFF(YEAR, pf.dataNascimento, CURDATE())   AS idadeAtual,
    c.email,
    c.dataCadastro
FROM ClientePF pf
JOIN Cliente c ON pf.idClientePF = c.idCliente
ORDER BY idadeAtual;


-- ============================================================
-- 4. ORDENAÇÕES COM ORDER BY
-- ============================================================

-- Q11: Produtos ordenados por categoria e depois por valor decrescente
-- Pergunta: Como está organizado o catálogo por categoria e faixa de preço?
SELECT
    nome,
    categoria,
    valor,
    CASE
        WHEN valor < 100    THEN 'Econômico'
        WHEN valor < 500    THEN 'Intermediário'
        WHEN valor < 2000   THEN 'Premium'
        ELSE 'Ultra Premium'
    END AS faixaPreco
FROM Produto
ORDER BY categoria ASC, valor DESC;

-- Q12: Clientes ordenados pelo total gasto (maior para menor)
-- Pergunta: Quem são os melhores clientes em volume de compras?
SELECT
    COALESCE(pf.nome, pj.razaoSocial)                   AS nomeCliente,
    c.tipo,
    COUNT(DISTINCT p.idPedido)                          AS totalPedidos,
    SUM(ip.quantidade * ip.precoUnitario) + SUM(p.frete) AS totalGasto
FROM Cliente c
LEFT JOIN ClientePF pf ON c.idCliente = pf.idClientePF
LEFT JOIN ClientePJ pj ON c.idCliente = pj.idClientePJ
JOIN Pedido p ON c.idCliente = p.idCliente
JOIN ItemPedido ip ON p.idPedido = ip.idPedido
WHERE p.status != 'Cancelado'
GROUP BY c.idCliente, nomeCliente, c.tipo
ORDER BY totalGasto DESC;


-- ============================================================
-- 5. HAVING - CONDIÇÕES SOBRE GRUPOS
-- ============================================================

-- Q13: Quantos pedidos foram feitos por cada cliente? (apenas quem fez mais de 1)
-- Pergunta: Quais clientes são recorrentes (mais de 1 pedido)?
SELECT
    COALESCE(pf.nome, pj.razaoSocial)   AS nomeCliente,
    c.tipo,
    COUNT(p.idPedido)                   AS totalPedidos
FROM Cliente c
LEFT JOIN ClientePF pf ON c.idCliente = pf.idClientePF
LEFT JOIN ClientePJ pj ON c.idCliente = pj.idClientePJ
JOIN Pedido p ON c.idCliente = p.idCliente
GROUP BY c.idCliente, nomeCliente, c.tipo
HAVING COUNT(p.idPedido) > 1
ORDER BY totalPedidos DESC;

-- Q14: Fornecedores que fornecem mais de 2 produtos distintos
-- Pergunta: Quais fornecedores têm portfólio amplo (mais de 2 produtos)?
SELECT
    f.razaoSocial        AS fornecedor,
    COUNT(fp.idProduto)  AS qtdProdutos,
    MIN(fp.precoFornecido) AS menorPreco,
    MAX(fp.precoFornecido) AS maiorPreco,
    AVG(fp.precoFornecido) AS precoMedio
FROM Fornecedor f
JOIN FornecedorProduto fp ON f.idFornecedor = fp.idFornecedor
GROUP BY f.idFornecedor, f.razaoSocial
HAVING COUNT(fp.idProduto) > 2
ORDER BY qtdProdutos DESC;

-- Q15: Categorias de produto com valor médio acima de R$ 500
-- Pergunta: Quais categorias de produtos têm ticket médio acima de R$500?
SELECT
    categoria,
    COUNT(*)            AS qtdProdutos,
    AVG(valor)          AS valorMedio,
    MIN(valor)          AS menorValor,
    MAX(valor)          AS maiorValor
FROM Produto
GROUP BY categoria
HAVING AVG(valor) > 500
ORDER BY valorMedio DESC;

-- Q16: Estoques com quantidade total acima de 200 unidades
-- Pergunta: Quais centros de distribuição têm grande volume de estoque?
SELECT
    e.local,
    COUNT(DISTINCT pe.idProduto)  AS qtdProdutosDistintos,
    SUM(pe.quantidade)            AS totalUnidades
FROM Estoque e
JOIN ProdutoEstoque pe ON e.idEstoque = pe.idEstoque
GROUP BY e.idEstoque, e.local
HAVING SUM(pe.quantidade) > 200
ORDER BY totalUnidades DESC;


-- ============================================================
-- 6. JUNÇÕES ENTRE TABELAS (perspectiva complexa)
-- ============================================================

-- Q17: Algum vendedor também é fornecedor? (comparação por CNPJ)
-- Pergunta: Existe sobreposição entre vendedores e fornecedores no sistema?
SELECT
    v.razaoSocial   AS nomeVendedor,
    v.cnpj,
    f.razaoSocial   AS nomeFornecedor,
    'Sim - é ambos'  AS classificacao
FROM Vendedor v
JOIN Fornecedor f ON v.cnpj = f.cnpj

UNION ALL

SELECT
    v.razaoSocial,
    v.cnpj,
    NULL,
    'Somente Vendedor'
FROM Vendedor v
WHERE v.cnpj NOT IN (SELECT cnpj FROM Fornecedor)

UNION ALL

SELECT
    NULL,
    f.cnpj,
    f.razaoSocial,
    'Somente Fornecedor'
FROM Fornecedor f
WHERE f.cnpj NOT IN (SELECT cnpj FROM Vendedor)
ORDER BY classificacao, nomeVendedor;

-- Q18: Relação de produtos, seus fornecedores e quantidade em estoque
-- Pergunta: Qual é a disponibilidade completa dos produtos (fornecedores + estoque)?
SELECT
    pr.nome                         AS produto,
    pr.categoria,
    pr.valor                        AS precoVenda,
    f.razaoSocial                   AS fornecedor,
    fp.precoFornecido,
    COALESCE(SUM(pe.quantidade), 0) AS qtdEstoque,
    e.local                         AS localEstoque
FROM Produto pr
JOIN FornecedorProduto fp ON pr.idProduto = fp.idProduto
JOIN Fornecedor f         ON fp.idFornecedor = f.idFornecedor
LEFT JOIN ProdutoEstoque pe ON pr.idProduto = pe.idProduto
LEFT JOIN Estoque e         ON pe.idEstoque = e.idEstoque
GROUP BY pr.idProduto, pr.nome, pr.categoria, pr.valor,
         f.razaoSocial, fp.precoFornecido, e.local
ORDER BY pr.nome, f.razaoSocial;

-- Q19: Relação de nomes dos fornecedores e nomes dos produtos que fornecem
-- Pergunta: Qual fornecedor vende quais produtos?
SELECT
    f.razaoSocial   AS fornecedor,
    f.contato,
    pr.nome         AS produto,
    pr.categoria,
    fp.precoFornecido,
    pr.valor        AS precoFinal,
    ROUND(pr.valor - fp.precoFornecido, 2) AS margem
FROM Fornecedor f
JOIN FornecedorProduto fp ON f.idFornecedor = fp.idFornecedor
JOIN Produto pr            ON fp.idProduto = pr.idProduto
ORDER BY f.razaoSocial, pr.categoria, pr.nome;

-- Q20: Visão completa de pedidos com cliente, itens, pagamento e entrega
-- Pergunta: Qual é o histórico completo de cada pedido no sistema?
SELECT
    p.idPedido,
    p.dataPedido,
    COALESCE(pf.nome, pj.razaoSocial)           AS cliente,
    c.tipo                                       AS tipoCLiente,
    pr.nome                                      AS produto,
    ip.quantidade,
    ip.precoUnitario,
    ip.quantidade * ip.precoUnitario             AS subtotalItem,
    p.frete,
    p.status                                     AS statusPedido,
    fp.tipo                                      AS formaPagamento,
    en.status                                    AS statusEntrega,
    en.codigoRastreio,
    en.transportadora,
    en.previsaoEntrega
FROM Pedido p
JOIN Cliente c             ON p.idCliente = c.idCliente
LEFT JOIN ClientePF pf     ON c.idCliente = pf.idClientePF
LEFT JOIN ClientePJ pj     ON c.idCliente = pj.idClientePJ
JOIN ItemPedido ip          ON p.idPedido = ip.idPedido
JOIN Produto pr             ON ip.idProduto = pr.idProduto
JOIN FormaPagamento fp      ON p.idFormaPagamento = fp.idFormaPagamento
LEFT JOIN Entrega en        ON p.idPedido = en.idPedido
ORDER BY p.dataPedido DESC, p.idPedido, pr.nome;

-- Q21: Produtos vendidos por vendedores do marketplace com estoque disponível
-- Pergunta: Quais produtos do marketplace ainda têm estoque para venda?
SELECT
    v.nomeAbstrato                  AS loja,
    pr.nome                         AS produto,
    pr.categoria,
    pr.valor,
    vp.quantidade                   AS qtdVendedor,
    COALESCE(SUM(pe.quantidade), 0) AS qtdEstoqueGeral,
    CASE
        WHEN COALESCE(SUM(pe.quantidade), 0) > 50 THEN 'Disponível'
        WHEN COALESCE(SUM(pe.quantidade), 0) > 10 THEN 'Baixo Estoque'
        WHEN COALESCE(SUM(pe.quantidade), 0) > 0  THEN 'Crítico'
        ELSE 'Sem Estoque'
    END AS statusEstoque
FROM Vendedor v
JOIN VendedorProduto vp  ON v.idVendedor = vp.idVendedor
JOIN Produto pr           ON vp.idProduto = pr.idProduto
LEFT JOIN ProdutoEstoque pe ON pr.idProduto = pe.idProduto
GROUP BY v.idVendedor, v.nomeAbstrato, pr.idProduto, pr.nome,
         pr.categoria, pr.valor, vp.quantidade
ORDER BY loja, statusEstoque, pr.nome;

-- Q22: Análise de entregas por transportadora
-- Pergunta: Qual transportadora tem mais entregas e melhor desempenho?
SELECT
    en.transportadora,
    COUNT(*)                                            AS totalEntregas,
    SUM(CASE WHEN en.status = 'Entregue' THEN 1 ELSE 0 END)  AS entregues,
    SUM(CASE WHEN en.status != 'Entregue'
              AND en.status != 'Devolvido' THEN 1 ELSE 0 END) AS emAndamento,
    ROUND(
        SUM(CASE WHEN en.status = 'Entregue' THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 1
    )                                                   AS taxaSucesso,
    AVG(
        CASE WHEN en.dataEntregaReal IS NOT NULL AND en.previsaoEntrega IS NOT NULL
             THEN DATEDIFF(en.dataEntregaReal, en.previsaoEntrega)
        END
    )                                                   AS mediaAtrasoEmDias
FROM Entrega en
WHERE en.transportadora IS NOT NULL
GROUP BY en.transportadora
HAVING COUNT(*) >= 1
ORDER BY taxaSucesso DESC, totalEntregas DESC;
