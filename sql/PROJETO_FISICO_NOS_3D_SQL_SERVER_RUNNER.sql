USE master;
GO

--- Comando para apagar o teste criado anteriormente e criar novmante o banco teste_Nos_3D:

--IF DB_ID(N'Teste_Nos3D') IS NOT NULL-
--BEGIN
--    ALTER DATABASE Teste_Nos3D
--        SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

--    DROP DATABASE Teste_Nos3D;
--END;
--GO

--CREATE DATABASE Teste_Nos3D;
--GO

USE Teste_Nos3D;
GO



/* Utilizando o SQL SERVER para Modelar o Projeto Lógico do Banco de Dados Nós_3D:*/


-- Dado o DER Efetuado pelo grupo, as tabelas que não dependem de ninguém são:

--Fornecedor
--Marca
--Categoria
--Forma_Pagamento
--Transportadora
--Canal_de_Venda


-- Tabelas Independentes:

CREATE TABLE Fornecedor (
    Cod_Fornecedor  INT         NOT NULL,
    CNPJ            CHAR(14)    NOT NULL,
    Nome            VARCHAR(50) NOT NULL,

    CONSTRAINT PK_Fornecedor
        PRIMARY KEY (Cod_Fornecedor),

    CONSTRAINT UQ_Fornecedor_CNPJ
        UNIQUE (CNPJ)
);

--TABLE MARCA:

CREATE TABLE Marca (
    Cod_Marca  INT         NOT NULL,
    Nome       VARCHAR(50) NOT NULL,
    Esta_Ativo BIT         NOT NULL
        CONSTRAINT DF_Marca_Esta_Ativo DEFAULT (1),

    CONSTRAINT PK_Marca
        PRIMARY KEY (Cod_Marca),

    CONSTRAINT UQ_Marca_Nome
        UNIQUE (Nome)
);




CREATE TABLE Categoria (
    Cod_Categoria   INT          NOT NULL,
    Data_Cadastro   DATE         NOT NULL,
    Faixa_Etaria    INT          NOT NULL,
    Descricao       VARCHAR(100) NOT NULL,
    Nome            VARCHAR(50)  NOT NULL,
    Esta_Ativo      BIT          NOT NULL,

    CONSTRAINT PK_Categoria PRIMARY KEY (Cod_Categoria)
);


-- TABLE: Forma Pagamento:

CREATE TABLE Forma_Pagamento (
    Cod_Forma_Pagamento INT          NOT NULL,
    Descricao           VARCHAR(100) NOT NULL,

    CONSTRAINT PK_Forma_Pagamento   PRIMARY KEY (Cod_Forma_Pagamento)
);


-- Tabela Transportadora:

CREATE TABLE Transportadora (
    Cod_Transportadora  INT         NOT NULL,
    Telefone            CHAR(9)     NOT NULL,
    Nome                VARCHAR(50) NOT NULL,
    CNPJ                CHAR(14)    NOT NULL,
    Esta_Ativo          BIT         NOT NULL,
    Prazo_Medio_Entrega INT         NULL,

    CONSTRAINT PK_Transportadora        PRIMARY KEY (Cod_Transportadora),

    CONSTRAINT UQ_Transportadora_CNPJ UNIQUE (CNPJ)
);


-- Tabela: CANAL DE VENDA:

CREATE TABLE Canal_de_Venda (
    Cod_Canal   INT         NOT NULL,
    Nome_Canal  VARCHAR(50) NOT NULL,
    Tipo        VARCHAR(50) NOT NULL,

    CONSTRAINT PK_Canal_de_Venda PRIMARY KEY (Cod_Canal)
);



/* CRIANDO AS TABELAS QUE POSSUEM DEPENDÊNCIAS: */

-- Exemplo: Endereço depende de Fornecedor conforme o relacionamento do MER

CREATE TABLE Endereco (
    Cod_Endereco  INT         NOT NULL,
    Bairro        VARCHAR(50) NOT NULL,
    Numero        VARCHAR(10) NOT NULL,
    Estado        CHAR(2)     NOT NULL,
    Cidade        VARCHAR(50) NOT NULL,
    Logradouro    VARCHAR(50) NOT NULL,
    CEP           CHAR(8)     NOT NULL,
    Tipo_Endereco VARCHAR(20) NULL,
    Cod_Fornecedor INT        NULL,

    CONSTRAINT PK_Endereco
        PRIMARY KEY (Cod_Endereco),

    CONSTRAINT CK_Endereco_Estado
        CHECK (LEN(Estado) = 2),

    CONSTRAINT FK_Endereco_Fornecedor
        FOREIGN KEY (Cod_Fornecedor)
        REFERENCES Fornecedor (Cod_Fornecedor)
);


-- Tabela Cliente: Referencia Endereço:


-- Tabela CLIENTE: Cliente antes dependia da tabela de Endereços *fk_Endereco_cod_endereco* por que o endereço será infromado no pedido

CREATE TABLE Cliente (
    Cod_Cliente  INT         NOT NULL,
    Data_Cadastro DATE       NULL,
    Nome         VARCHAR(50) NOT NULL,
    Telefone     CHAR(9)     NULL,
    Email        VARCHAR(50) NULL,
    Cod_Endereco INT         NOT NULL,

    CONSTRAINT PK_Cliente          PRIMARY KEY (Cod_Cliente),

    CONSTRAINT FK_Cliente_Endereco FOREIGN KEY (Cod_Endereco) REFERENCES Endereco (Cod_Endereco)
);

-- Tabela Produtos:

CREATE TABLE Produtos (
    Cod_Produto        INT           NOT NULL,
    Preco              DECIMAL(10,2) NOT NULL,
    Quantidade_Estoque INT           NOT NULL,
    Status_Produtos    VARCHAR(50)   NOT NULL,
    Nome               VARCHAR(50)   NOT NULL,
    Descricao          VARCHAR(100)  NOT NULL,
    Cod_Categoria      INT           NOT NULL,

    CONSTRAINT PK_Produtos          PRIMARY KEY (Cod_Produto),

    CONSTRAINT FK_Produtos_Categoria FOREIGN KEY (Cod_Categoria) REFERENCES Categoria (Cod_Categoria)
);



-- Tabela Material: Tabela Filha dos três relacionamentos:

-- Fornecedor (1) -- (N) Material
-- Marca      (1) -- (N) Material
-- Produtos   (1) -- (N) Material


CREATE TABLE Material (
    Cod_Material          INT         NOT NULL,
    Materia_Prima         VARCHAR(50) NULL,
    Peso                  FLOAT       NULL,
    Cor                   VARCHAR(50) NULL,
    Marca                 VARCHAR(50) NULL,
    Quantidade_Disponivel INT         NULL,
    Cod_Fornecedor        INT         NOT NULL,
    Cod_Produto           INT         NOT NULL,
    Cod_Marca             INT         NOT NULL,

    CONSTRAINT PK_Material PRIMARY KEY (Cod_Material),

    CONSTRAINT FK_Material_Fornecedor FOREIGN KEY (Cod_Fornecedor) REFERENCES Fornecedor (Cod_Fornecedor),

    CONSTRAINT FK_Material_Produtos  FOREIGN KEY (Cod_Produto)    REFERENCES Produtos (Cod_Produto),

    CONSTRAINT FK_Material_Marca     FOREIGN KEY (Cod_Marca)    REFERENCES Marca (Cod_Marca)
);

-- Tabela Pedido Entregas:

CREATE TABLE Pedido_Entrega (
    Cod_Entrega        INT  NOT NULL,
    Cod_Rastreio       INT  NOT NULL,
    Data_Prevista      DATE NULL,
    Data_Efetiva       DATE NULL,
    Cod_Forma_Pagamento INT NOT NULL,
    Cod_Canal          INT  NOT NULL,
    Cod_Cliente        INT  NOT NULL,
    Cod_Transportadora INT  NOT NULL,
    Cod_Endereco       INT  NOT NULL,

    CONSTRAINT PK_Pedido_Entrega
        PRIMARY KEY (Cod_Entrega),

    CONSTRAINT FK_Pedido_Entrega_Forma_Pagamento
        FOREIGN KEY (Cod_Forma_Pagamento)
        REFERENCES Forma_Pagamento (Cod_Forma_Pagamento),

    CONSTRAINT FK_Pedido_Entrega_Canal_de_Venda
        FOREIGN KEY (Cod_Canal)
        REFERENCES Canal_de_Venda (Cod_Canal),

    CONSTRAINT FK_Pedido_Entrega_Cliente
        FOREIGN KEY (Cod_Cliente)
        REFERENCES Cliente (Cod_Cliente),

    CONSTRAINT FK_Pedido_Entrega_Transportadora
        FOREIGN KEY (Cod_Transportadora)
        REFERENCES Transportadora (Cod_Transportadora),

    CONSTRAINT FK_Pedido_Entrega_Endereco
        FOREIGN KEY (Cod_Endereco)
        REFERENCES Endereco (Cod_Endereco)
);


-- Tabela Produção:

CREATE TABLE Producao (
    Cod_Producao   INT         NOT NULL,
    Tempo_Impressao INT        NOT NULL,
    Status_Producao VARCHAR(50) NOT NULL,
    Data_Inicio    DATE        NOT NULL,
    Quantidade     INT         NOT NULL,
    Data_Conclusao DATE        NULL,
    Cod_Material   INT         NOT NULL,
    Cod_Entrega    INT         NOT NULL,

    CONSTRAINT PK_Producao              PRIMARY KEY (Cod_Producao),

    CONSTRAINT FK_Producao_Material      FOREIGN KEY (Cod_Material)  REFERENCES Material (Cod_Material),

    CONSTRAINT FK_Producao_Pedido_Entrega FOREIGN KEY (Cod_Entrega)  REFERENCES Pedido_Entrega (Cod_Entrega)
);


-- Tabela Fabricam:

CREATE TABLE Fabricam (
    Cod_Producao INT NOT NULL,
    Cod_Produto  INT NOT NULL,

    CONSTRAINT PK_Fabricam
        PRIMARY KEY (Cod_Producao, Cod_Produto),

    CONSTRAINT FK_Fabricam_Producao
        FOREIGN KEY (Cod_Producao)
        REFERENCES Producao (Cod_Producao),

    CONSTRAINT FK_Fabricam_Produtos
        FOREIGN KEY (Cod_Produto)
        REFERENCES Produtos (Cod_Produto)
);