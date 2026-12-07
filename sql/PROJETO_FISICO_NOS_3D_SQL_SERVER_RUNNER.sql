USE master;
GO

-- Para recriar o banco de teste, descomente este bloco.
-- Atenção: ele apaga o banco e todos os dados existentes.
-- IF DB_ID(N'Teste_Nos3D') IS NOT NULL
-- BEGIN
--     ALTER DATABASE Teste_Nos3D
--         SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
--
--     DROP DATABASE Teste_Nos3D;
-- END;
-- GO
--
-- CREATE DATABASE Teste_Nos3D;
-- GO

USE Teste_Nos3D;
GO

/* Projeto físico do banco de dados Nós 3D */

-- Tabelas independentes

CREATE TABLE Fornecedor (
    Cod_Fornecedor  INT          NOT NULL,
    CNPJ            CHAR(14)     NOT NULL,
    Nome            VARCHAR(50)  NOT NULL,

    CONSTRAINT PK_Fornecedor
        PRIMARY KEY (Cod_Fornecedor),

    CONSTRAINT UQ_Fornecedor_CNPJ
        UNIQUE (CNPJ)
);

CREATE TABLE Marca (
    Cod_Marca  INT          NOT NULL,
    Nome       VARCHAR(50)  NOT NULL,
    Esta_Ativo BIT          NOT NULL
        CONSTRAINT DF_Marca_Esta_Ativo DEFAULT (1),

    CONSTRAINT PK_Marca
        PRIMARY KEY (Cod_Marca),

    CONSTRAINT UQ_Marca_Nome
        UNIQUE (Nome)
);

CREATE TABLE Categoria (
    Cod_Categoria   INT           NOT NULL,
    Data_Cadastro   DATE          NOT NULL,
    Faixa_Etaria    INT           NOT NULL,
    Descricao       VARCHAR(100)  NOT NULL,
    Nome            VARCHAR(50)   NOT NULL,
    Esta_Ativo      BIT           NOT NULL,

    CONSTRAINT PK_Categoria
        PRIMARY KEY (Cod_Categoria)
);

CREATE TABLE Forma_Pagamento (
    Cod_Forma_Pagamento INT           NOT NULL,
    Descricao           VARCHAR(100)  NOT NULL,

    CONSTRAINT PK_Forma_Pagamento
        PRIMARY KEY (Cod_Forma_Pagamento)
);

CREATE TABLE Transportadora (
    Cod_Transportadora  INT          NOT NULL,
    Telefone            CHAR(9)      NOT NULL,
    Nome                VARCHAR(50)  NOT NULL,
    CNPJ                CHAR(14)     NOT NULL,
    Esta_Ativo          BIT          NOT NULL,
    Prazo_Medio_Entrega INT          NULL,

    CONSTRAINT PK_Transportadora
        PRIMARY KEY (Cod_Transportadora),

    CONSTRAINT UQ_Transportadora_CNPJ
        UNIQUE (CNPJ)
);

CREATE TABLE Canal_de_Venda (
    Cod_Canal   INT          NOT NULL,
    Nome_Canal  VARCHAR(50)  NOT NULL,
    Tipo        VARCHAR(50)  NOT NULL,

    CONSTRAINT PK_Canal_de_Venda
        PRIMARY KEY (Cod_Canal)
);

-- Tabelas dependentes

CREATE TABLE Endereco (
    Cod_Endereco   INT          NOT NULL,
    Bairro         VARCHAR(50)  NOT NULL,
    Numero         VARCHAR(10)  NOT NULL,
    Estado         CHAR(2)      NOT NULL,
    Cidade         VARCHAR(50)  NOT NULL,
    Logradouro     VARCHAR(50)  NOT NULL,
    CEP            CHAR(8)      NOT NULL,
    Tipo_Endereco  VARCHAR(20)  NULL,
    Cod_Fornecedor INT          NULL,

    CONSTRAINT PK_Endereco
        PRIMARY KEY (Cod_Endereco),

    CONSTRAINT CK_Endereco_Estado
        CHECK (LEN(Estado) = 2),

    -- SET NULL: endereço pode permanecer cadastrado sem o fornecedor.
    CONSTRAINT FK_Endereco_Fornecedor
        FOREIGN KEY (Cod_Fornecedor)
        REFERENCES Fornecedor (Cod_Fornecedor)
        ON DELETE SET NULL
        ON UPDATE NO ACTION
);

CREATE TABLE Cliente (
    Cod_Cliente   INT          NOT NULL,
    Data_Cadastro DATE         NULL,
    Nome          VARCHAR(50)  NOT NULL,
    Telefone      CHAR(9)      NULL,
    Email         VARCHAR(50)  NULL,
    Cod_Endereco  INT          NOT NULL,

    CONSTRAINT PK_Cliente
        PRIMARY KEY (Cod_Cliente),

    -- Restrição: não excluir endereço referenciado por cliente.
    CONSTRAINT FK_Cliente_Endereco
        FOREIGN KEY (Cod_Endereco)
        REFERENCES Endereco (Cod_Endereco)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE Produtos (
    Cod_Produto        INT            NOT NULL,
    Preco              DECIMAL(10,2)  NOT NULL,
    Quantidade_Estoque INT            NOT NULL,
    Status_Produtos    VARCHAR(50)    NOT NULL,
    Nome               VARCHAR(50)    NOT NULL,
    Descricao          VARCHAR(100)   NOT NULL,
    Cod_Categoria      INT            NOT NULL,

    CONSTRAINT PK_Produtos
        PRIMARY KEY (Cod_Produto),

    -- Restrição: não excluir categoria usada por produto.
    CONSTRAINT FK_Produtos_Categoria
        FOREIGN KEY (Cod_Categoria)
        REFERENCES Categoria (Cod_Categoria)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE Material (
    Cod_Material          INT          NOT NULL,
    Materia_Prima         VARCHAR(50)  NULL,
    Peso                  FLOAT        NULL,
    Cor                   VARCHAR(50)  NULL,
    Marca                 VARCHAR(50)  NULL,
    Quantidade_Disponivel INT          NULL,
    Cod_Fornecedor        INT          NOT NULL,
    Cod_Produto           INT          NOT NULL,
    Cod_Marca             INT          NOT NULL,

    CONSTRAINT PK_Material
        PRIMARY KEY (Cod_Material),

    -- Restrição: preservar o fornecedor associado ao material.
    CONSTRAINT FK_Material_Fornecedor
        FOREIGN KEY (Cod_Fornecedor)
        REFERENCES Fornecedor (Cod_Fornecedor)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Restrição: preservar o produto associado ao material.
    CONSTRAINT FK_Material_Produtos
        FOREIGN KEY (Cod_Produto)
        REFERENCES Produtos (Cod_Produto)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Restrição: preservar a marca associada ao material.
    CONSTRAINT FK_Material_Marca
        FOREIGN KEY (Cod_Marca)
        REFERENCES Marca (Cod_Marca)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE Pedido_Entrega (
    Cod_Entrega         INT   NOT NULL,
    Cod_Rastreio        INT   NOT NULL,
    Data_Prevista       DATE  NULL,
    Data_Efetiva        DATE  NULL,
    Cod_Forma_Pagamento INT   NOT NULL,
    Cod_Canal           INT   NOT NULL,
    Cod_Cliente         INT   NOT NULL,
    Cod_Transportadora  INT   NOT NULL,
    Cod_Endereco        INT   NOT NULL,

    CONSTRAINT PK_Pedido_Entrega
        PRIMARY KEY (Cod_Entrega),

    -- Restrições para preservar o histórico dos pedidos e entregas.
    CONSTRAINT FK_Pedido_Entrega_Forma_Pagamento
        FOREIGN KEY (Cod_Forma_Pagamento)
        REFERENCES Forma_Pagamento (Cod_Forma_Pagamento)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT FK_Pedido_Entrega_Canal_de_Venda
        FOREIGN KEY (Cod_Canal)
        REFERENCES Canal_de_Venda (Cod_Canal)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT FK_Pedido_Entrega_Cliente
        FOREIGN KEY (Cod_Cliente)
        REFERENCES Cliente (Cod_Cliente)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT FK_Pedido_Entrega_Transportadora
        FOREIGN KEY (Cod_Transportadora)
        REFERENCES Transportadora (Cod_Transportadora)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT FK_Pedido_Entrega_Endereco
        FOREIGN KEY (Cod_Endereco)
        REFERENCES Endereco (Cod_Endereco)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE Producao (
    Cod_Producao    INT          NOT NULL,
    Tempo_Impressao INT          NOT NULL,
    Status_Producao VARCHAR(50)  NOT NULL,
    Data_Inicio     DATE         NOT NULL,
    Quantidade      INT          NOT NULL,
    Data_Conclusao  DATE         NULL,
    Cod_Material    INT          NOT NULL,
    Cod_Entrega     INT          NOT NULL,

    CONSTRAINT PK_Producao
        PRIMARY KEY (Cod_Producao),

    -- Restrições: preservar o histórico da produção.
    CONSTRAINT FK_Producao_Material
        FOREIGN KEY (Cod_Material)
        REFERENCES Material (Cod_Material)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT FK_Producao_Pedido_Entrega
        FOREIGN KEY (Cod_Entrega)
        REFERENCES Pedido_Entrega (Cod_Entrega)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE Fabricam (
    Cod_Producao INT  NOT NULL,
    Cod_Produto  INT  NOT NULL,

    CONSTRAINT PK_Fabricam
        PRIMARY KEY (Cod_Producao, Cod_Produto),

    -- CASCADE: ao excluir uma produção, remove seu vínculo em Fabricam.
    CONSTRAINT FK_Fabricam_Producao
        FOREIGN KEY (Cod_Producao)
        REFERENCES Producao (Cod_Producao)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,

    -- Restrição: produto não pode ser excluído enquanto tiver vínculo.
    CONSTRAINT FK_Fabricam_Produtos
        FOREIGN KEY (Cod_Produto)
        REFERENCES Produtos (Cod_Produto)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);