/*
CONSTRAINTS:
	PK - Cria um índice para busca e define unicidade
	FK - Cria uma referência entre PK e FK para fazer validações
		(NÃO importa dados de outra tabela)
	IDENTITY(X,Y) - Auto-incremento, inicia em X, Y define o passo 
	DEFAULT(X) - Caso a coluna não receba valor, será preenchida com X
	UNIQUE - Define unicidade
	CHECK - Valida alguma regra, caso falhe, o registro é excluído
		(Nível de coluna ou nível de tabela)
*/

/*
Criar, em SQL Server, considerando o domínio de uma livraria, conforme modelado:

	[Diagrama na atividade]

Foram delimitadas as seguintes restrições:
- O código do livro é auto incremental partindo de 100001 e incrementando de 100 em 100
- O código do autor é auto incremental partindo de 2351 e incrementando de 1 em 1
- O código da editora é auto incremental partindo de 491 e incrementando de 16 em 16
- Por lei, o ISBN deve ter 13 dígitos
- O nome do autor é único
- O nome da editora é único
- Se não preenchida, a língua dos livros é ‘PT-BR’
- Não são cadastrados livros de ano inferior a 1990
- Não são cadastrados livros de edição inferior a 1993
- Não existem preços negativos
- Não existem livros com menos de 15 páginas
- Não existem Números de Endereços negativos
- Telefones são fixos [e] devem ter 10 dígitos
- No Brasil, todo CEP tem 8 caracteres
- Só são cadastrados livros de autores do Brasil, Estados Unidos, Inglaterra e Alemanha
*/

CREATE DATABASE livraria
GO
USE livraria

CREATE TABLE livro (
codigo	INT				NOT NULL	IDENTITY(100001, 100),
nome	VARCHAR(200)	NOT NULL,
lingua	VARCHAR(10)		NULL		DEFAULT('PT-BR'),
ano		INT				NOT NULL	CHECK(ano >= 1990)
PRIMARY KEY (codigo)
)
GO

CREATE TABLE autor (
id_autor	INT				NOT NULL	IDENTITY(2351, 1),
nome		VARCHAR(100)	NOT NULL	UNIQUE,
data_nasc	DATE			NOT NULL,
pais_nasc	VARCHAR(50)		NOT NULL	CHECK(UPPER(pais_nasc) = 'BRASIL' OR
											  UPPER(pais_nasc) = 'ESTADOS UNIDOS' OR
											  UPPER(pais_nasc) = 'INGLATERRA' OR
											  UPPER(pais_nasc) = 'ALEMANHA'),
biografia	VARCHAR(255)	NOT NULL
PRIMARY KEY (id_autor)
)
GO

CREATE TABLE editora (
id_editora				INT				NOT NULL	IDENTITY(491, 16),
nome					VARCHAR(70)		NOT NULL	UNIQUE,
telefone				VARCHAR(11)		NOT NULL	CHECK(LEN(telefone) = 10),
logradouro_endereco		VARCHAR(200)	NOT NULL,
numero_endereco			INT				NOT NULL	CHECK(numero_endereco >= 0),
cep_endereco			CHAR(8)			NOT NULL	CHECK(LEN(cep_endereco) = 8),
complemeto_endereco		VARCHAR(255)	NOT NULL
PRIMARY KEY (id_editora)
)
GO

CREATE TABLE edicao (
isbn			CHAR(13)		NOT NULL	CHECK(LEN(isbn) = 13),
preco			DECIMAL(4, 2)	NOT NULL	CHECK(preco >= 0),
ano				INT				NOT NULL	CHECK(ano >= 1993),
numero_paginas	INT				NOT NULL	CHECK(numero_paginas >= 15),
qtd_estoque		INT				NOT NULL
PRIMARY KEY (isbn)
)
GO

CREATE TABLE livro_autor (
livroCodigo		INT	NOT NULL,
autorId_autor	INT	NOT NULL,
PRIMARY KEY (livroCodigo, autorId_autor),
FOREIGN KEY (livroCodigo) REFERENCES livro(codigo),
FOREIGN KEY (autorId_autor) REFERENCES autor(id_autor)
)
GO

CREATE TABLE editora_edicao_livro (
editoraId_editora	INT			NOT NULL,
edicaoISBN			CHAR(13)	NOT NULL,
livroCodigo			INT			NOT NULL,
PRIMARY KEY (editoraId_editora, edicaoISBN, livroCodigo),
FOREIGN KEY (editoraId_editora) REFERENCES editora(id_editora),
FOREIGN KEY (edicaoISBN) REFERENCES edicao(isbn),
FOREIGN KEY (livroCodigo) REFERENCES livro(codigo),
)
GO