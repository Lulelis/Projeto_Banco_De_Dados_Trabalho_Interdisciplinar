

--RF01- O sistema deve permitir que  administrador cadastre, edite e remova produtos do catálogo:
        --(nome, descrição, categoria, preço, material, cor, tamanho, tempo de impressão, estoque e status).


-- Para consultar ou exibir o catálogo com informações do material, você pode relacionar ‘’Produtos’ e ‘Material’. 
     -- No modelo atual, a Fk Mateirial.Cod_Produto liga cada material ao produto.
SELECT
    p.Cod_Produto,
    p.Nome,
    p.Descricao,
    p.Preco,
    p.Quantidade_Estoque,
    p.Status_Produtos,
    m.Materia_Prima,
    m.Cor,
    m.Marca,
    m.Peso
FROM Produtos AS p
LEFT JOIN Material AS m
    ON m.Cod_Produto = p.Cod_Produto;

-- Para consultar ou exibir o catálogo com informações do material, pode-serelacionar ‘’Produtos’ e ‘Material’. 
-- No modelo atual, a Fk Mateirial.Cod_Produto liga cada material ao produto.
-- Foi necesssário se utilizar LEFT JOIN para incluir também produtos que ainda não tenham material associado. 
    -- Se um produto tiver vários materiais, ele aparecerá em várias linhas, uma para cada material relacionado.
-- Isso atende à parte de consultar/exibir do RF01.
--Cadastrar, editar e remover continuam sendo operações de gravação, e o JOIN sozinho não as realiza. 
    -- Além disso, no script atual não há coluna Tamanho em Material nem tempo de impressão em Produtos; esses dados precisam ser incluídos no modelo se o catálogo tiver que exibi-los.



--RF04- O sistema deve  registrar o canal de comunicação/venda pelo qual cada pedido foi realizado: (Whatsapp, site)


-- Nesse requisito, o canal fica registraod no campo: Cod_Canal de Pedido_Entrega, assim, para conferir qual canal foi associado a cada registro, 
--pode-se realizar um JOIN , para consultaro nome do canal na tabela: Canal_de_Venda

SELECT
    pe.Cod_Entrega AS Codigo_Pedido_Entrega,
    cv.Nome_Canal AS Canal,
    cv.Tipo
FROM Pedido_Entrega AS pe
INNER JOIN Canal_de_Venda AS cv  --INNER JOIN relaciona cada pedido/entrega ao canal correspondente pelo código. 
                                              --A consulta mostra os registros já existentes; se as tabelas estiverem vazias não retornará dados
    ON pe.Cod_Canal = cv.Cod_Canal
ORDER BY pe.Cod_Entrega;

-- RF07- O sistema deve  apresentar ao cliente as formas de pagamento aceitas pela empresa:

        --`Foma_Pagamento`, como atributo pode fornecer a lista. 
            -- Se a empresa precisa ativar ou desativar formas de pagamento, falta um campo para esse estado

SELECT Cod_Forma_Pagamento AS Codigo,
       Descricao AS Forma_Pagamento
FROM Forma_Pagamento
ORDER BY Descricao ASC;


