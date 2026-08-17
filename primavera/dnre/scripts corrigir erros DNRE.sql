------------------------------------------------------------------------------------------------

-- ATUALIZAR INFORMAÇÕES DE CLIENTES DEFINIDAS COMO NULAS

UPDATE Clientes SET Fac_Mor='MORADA' WHERE Fac_Mor is null
UPDATE Clientes SET Fac_Local='LOCALIDADE' WHERE Fac_Local is null
UPDATE Clientes SET Fac_Tel='0000000' WHERE Fac_tel is null
UPDATE Clientes SET Pais='CV' WHERE Pais IS NULL
UPDATE Clientes SET Fac_Mor=RTRIM(fac_mor)
UPDATE Clientes SET Fac_Mor=LTRIM(fac_mor)
UPDATE Clientes SET Fac_Local=RTRIM(Fac_Local)
UPDATE Clientes SET Fac_Local=LTRIM(Fac_Local)
UPDATE Clientes SET Nome=RTRIM(Nome)
UPDATE Clientes SET Nome=LTRIM(Nome)
UPDATE Clientes SET NomeFiscal=RTRIM(NomeFiscal)
UPDATE Clientes SET NomeFiscal=LTRIM(NomeFiscal)
UPDATE Clientes SET Nome=REPLACE(Nome,'  ',' ')
UPDATE Clientes SET NomeFiscal=REPLACE(NomeFiscal,'  ',' ')
UPDATE Clientes SET Fac_Tel=REPLACE(Fac_Tel,'+','00')

------------------------------------------------------------------------------------------------

-- ATUALIZAR CAMPOS CABECDOC EM DOCUMENTOS COM ERROS DE INFORMAÇÕES DE CLIENTES 
-- Erro: ( Value "value" is not facet-valid with respect pattern '((([~\s]*)|([~\s] + ([~\s])+)*))' for type strAddress )

------------------------------------------------------------------------------------------------
/*
ATUALIZAR INFORMAÇÕES DE MORADA DE CLIENTES EM CABECDOC-GERAIS E CABECDOC-FAC
*/
------------------------------------------------------------------------------------------------

UPDATE D 
SET D.MoradaFac=C.Fac_Mor 
From Cabecdoc D 
	INNER JOIN Clientes C ON D.Entidade=C.Cliente 
where D.Id in (
	select IdCabecOrig from LigacaoMaquinasFiscais where Estado=0)
		

UPDATE D 
SET D.LocalidadeFac=C.Fac_Local 
From Cabecdoc D 
	INNER JOIN Clientes C ON D.Entidade=C.Cliente 
where D.Id  in (
	select IdCabecOrig 
	from LigacaoMaquinasFiscais 
	where Estado=0)
	
	
UPDATE D 
SET D.MoradaEntrega=C.Fac_Mor 
from CabecDoc D 
	INNER JOIN Clientes C on D.Entidade=C.Cliente 
where D.Id  in (
	select IdCabecOrig from LigacaoMaquinasFiscais where Estado=0)

UPDATE D 
SET D.LocalidadeEntrega=C.Fac_Local 
from CabecDoc D 
	INNER JOIN Clientes C on D.Entidade=C.Cliente 
where D.Id  in (
	select IdCabecOrig 
	from LigacaoMaquinasFiscais where Estado=0)
	
UPDATE D 
SET D.PaisFac=C.Pais 
From Cabecdoc D 
	INNER JOIN Clientes C ON D.Entidade=C.Cliente 
WHERE D.PaisFac IS NULL and D.Id  in (
	select IdCabecOrig from LigacaoMaquinasFiscais 
	where Estado=0)
	
	
UPDATE D 
SET D.PaisEntrega=C.Pais 
From Cabecdoc D 
	INNER JOIN Clientes C ON D.Entidade=C.Cliente 
WHERE D.PaisEntrega IS NULL and D.Id  in (
	select IdCabecOrig from LigacaoMaquinasFiscais 
	where Estado=0)

------------------------------------------------------------------------------------------------
-- DOCS ANULADOS NA CABECDOC, CABECDOCSTATUS
-- SELECT ID, TIPODOC, NUMDOC, * FROM CabecDoc WHERE Entidade='207' and TipoDoc='fa' and data>'2021-01-01'
-- SELECT * from LigacaoMaquinasFiscais where IdCabecOrig='A4F3EEBB-0CB0-11EC-AC57-0C96E6A4DBAA'
-- UPDATE LigacaoMaquinasFiscais SET Estado='1' where IdCabecOrig='A4F3EEBB-0CB0-11EC-AC57-0C96E6A4DBAA'

SELECT * from CabecDocStatus where Anulado='1'
SELECT C.Data, C.TipoDoc, C.NumDoc, C.Entidade from CabecDoc C, LigacaoMaquinasFiscais L, CabecDocStatus S where C.Id=S.IdCabecDoc AND L.IdCabecOrig=S.IdCabecDoc AND S.Anulado='1'
UPDATE L SET L.Estado='1' FROM LigacaoMaquinasFiscais L INNER JOIN CabecDocStatus S ON L.IdCabecOrig=S.IdCabecDoc AND S.Anulado='1'

------------------------------------------------------------------------------------------------
-- ERRO DNRE UID
UPDATE LigacaoMaquinasFiscais SET Estado='1' where Resposta like 'Ocorreram erros durante o envio do documento:
A operação falhou. Consulte os erros para obter mais informação.
DFE com o IUD %' and estado='0'


------------------------------------------------------------------------------------------------
/*
ATUALIZAR INFORMAÇÕES FISCAIS DE CLIENTES EM CABECDOC-GERAIS E CABECDOC-FAC
*/
------------------------------------------------------------------------------------------------
UPDATE C
SET C.NumContribuinte = CL.NumContrib,
	C.NumContribuinteFac = CL.NumContrib,
	C.Nome = CL.NomeFiscal,
	C.NomeFac = CL.NomeFiscal,
	C.Pais = CL.Pais,
	C.PaisFac = CL.Pais
--SELECT *
FROM CabecDoc AS C
	INNER JOIN Clientes AS CL ON c.Entidade = cl.Cliente
	INNER JOIN DocumentosVenda			D ON D.Documento = C.TipoDoc
	INNER JOIN LigacaoMaquinasFiscais	L ON L.IdCabecOrig = C.Id 
WHERE 
	(D.TipoDocumento = 4 OR (D.TipoDocumento = 3 AND D.BensCirculacao = 1))
	AND	(C.PaisFac <> CL.Pais OR C.Pais <> CL.Pais)
	--AND C.TipoDoc='TD01'
	AND C.Id IN (
		SELECT IdCabecOrig FROM LigacaoMaquinasFiscais
		WHERE Estado=0) -- APENAS DOCUMENTOS NA LISTA DE COMUNICAÇÃO
	AND C.PaisFac IS NOT NULL
	--AND C.NomeFac <> 'cliente_20chr'; -- EXCLUIR CLIENTES INDIFERENCIADOS

------------------------------------------------------------------------------------------------


-- erro "Nome do parâmetro: requestDocument.Lines[6].Item: O campo 'Description' é obrigatório." o nome artigo vazio
update linhasdoc set
	Descricao = (select Descricao from Artigo A where L.Artigo=A.Artigo)
from LinhasDoc L
where l.descricao is null and l.Artigo is not null and l.IdCabecDoc in (select IdCabecOrig from LigacaoMaquinasFiscais where Estado=0)


------------------------------------------------------------------------------------------------

/** ATUALIZAR NOME FISCAL DE CLIENTES NOS DOCUMENTOS A EMITIR **/
UPDATE 
	CabecDoc 
SET 

	NomeFac = E.NomeFiscal
FROM 
       CabecDoc								C 
       INNER JOIN DocumentosVenda			D ON D.Documento = C.TipoDoc
	   INNER JOIN Clientes					E ON E.Cliente	= C.EntidadeFac AND C.TipoEntidade = 'C'
	   INNER JOIN LigacaoMaquinasFiscais	L ON L.IdCabecOrig = C.Id
WHERE
       (D.TipoDocumento = 4 OR (D.TipoDocumento = 3 AND D.BensCirculacao = 1))
	   AND
	   C.NomeFac <> E.NomeFiscal

	   
UPDATE 
	CabecDoc 
SET 

	NomeFac = E.NomeFiscal
FROM 
       CabecDoc								C 
       INNER JOIN DocumentosVenda			D ON D.Documento = C.TipoDoc
	   INNER JOIN Fornecedores				E ON E.Fornecedor	= C.EntidadeFac AND C.TipoEntidade = 'F'
	   INNER JOIN LigacaoMaquinasFiscais	L ON L.IdCabecOrig = C.Id
WHERE
       (D.TipoDocumento = 4 OR (D.TipoDocumento = 3 AND D.BensCirculacao = 1))
	   AND
	   C.NomeFac <> E.NomeFiscal

------------------------------------------------------------------------------------------------
	   
-------------------- INSERIR DOCUMENTOS NA TABELA DE COMUNICAÇÃO ------------------------
INSERT INTO LigacaoMaquinasFiscais
       ([IdCabecOrig], [ModuloOrigem], [NumDoc], [IdSerie], [Estado], [Resposta])
SELECT 
             C.ID
       , ModuloOrigem             = 'V'
       , C.NumDoc
       , IdSerie                  = NULL
       , Estado                   = 0
       , Resposta                 = NULL
FROM 
       CabecDoc                                C 
       INNER JOIN DocumentosVenda D ON D.Documento = C.TipoDoc
WHERE
       CONVERT(date, [Data], 103) >= '2026-01-01'
       AND C.ID NOT IN (SELECT IdCabecOrig FROM LigacaoMaquinasFiscais WHERE ModuloOrigem = 'V')
       AND (D.TipoDocumento = 4 OR (D.TipoDocumento = 3 AND D.BensCirculacao = 1))

UNION ALL 

SELECT 
             C.ID
       , ModuloOrigem             = 'M'
       , C.NumDoc
       , IdSerie                  = NULL
       , Estado                   = 0
       , Resposta                 = NULL
FROM 
       CabLiq                                  C 
       INNER JOIN    DocumentosCCT D      ON D.Documento = C.TipoDoc
WHERE
       CONVERT(date, [DataDoc], 103) >= '2026-01-01'
       AND C.ID NOT IN (SELECT IdCabecOrig FROM LigacaoMaquinasFiscais WHERE ModuloOrigem = 'M')
       AND D.TipoDocumento = 3
       AND D.Natureza = 'D'
	   AND C.TipoDoc <> 'VDR'


------------------------------------------------------------------------------------------------------------------------------------

/*
--DELETE FROM LigacaoMaquinasFiscais WHERE [IdCabecOrig] IN 
--	(SELECT C.Id FROM 
--		CabLiq   C 
--		INNER JOIN    DocumentosCCT D      
--		ON D.Documento IN ('FR02R','FR03R','FR04R','FR05R','FR06R','FR08R')
--	)
*/


------------------------------------------------------------------------------------------------------------------------------------

-- UPDATE para limpar todos os campos problemáticos (com tabulações e espaços, em morada,localidade e nome fiscal)
BEGIN TRANSACTION

UPDATE Clientes 
SET 
    -- Limpeza da Localidade
    Fac_Local = LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Fac_Local, 
        CHAR(160), ' '), -- Espaço não-separável (comum em cópias da web)
        CHAR(10), ' '),  -- Quebra de linha
        CHAR(13), ' '),  -- Retorno de carro
        CHAR(9), ' '),   -- Tabulação
        '  ', ' '))),    -- Espaços duplos
        
    -- Limpeza da Morada
    Fac_Mor = LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Fac_Mor, 
        CHAR(160), ' '), 
        CHAR(10), ' '), 
        CHAR(13), ' '), 
        CHAR(9), ' '), 
        '  ', ' '))),
        
    -- Limpeza do Nome Fiscal
    NomeFiscal = LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(NomeFiscal, 
        CHAR(160), ' '), 
        CHAR(10), ' '), 
        CHAR(13), ' '), 
        CHAR(9), ' '), 
        '  ', ' ')))

WHERE 
    Fac_Local LIKE '%  %' OR Fac_Local LIKE '%' + CHAR(160) + '%' OR
    Fac_Mor LIKE '%  %' OR Fac_Mor LIKE '%' + CHAR(160) + '%' OR
    NomeFiscal LIKE '%  %' OR NomeFiscal LIKE '%[' + CHAR(10) + CHAR(13) + CHAR(9) + ']%';

COMMIT;
	
------------------------------------------------------------------------------------------------