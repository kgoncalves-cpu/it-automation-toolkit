--SELECT Data, Entidade, TipoDoc, NumDoc, MoradaFac, LocalidadeFac, paisfac, MoradaEntrega, LocalidadeEntrega, Assinatura, VersaoAssinatura, Id FROM CabecDoc WHERE data>'2021-07-01' and TipoDoc IN ('FR','FA','NC','ND')

--SELECT C.Data, C.Entidade, C.TipoDoc, C.NumDoc, C.MoradaFac, C.LocalidadeFac, C.paisfac, C.MoradaEntrega, 
--	C.	LocalidadeEntrega, C.Assinatura, C.Id FROM CabecDoc C 
--INNER JOIN DocumentosVenda D ON D.Documento = C.TipoDoc
--WHERE C.Data>'2023-07-01' AND D.TipoDocumento='4'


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



-- CABECDOC
UPDATE D SET D.MoradaFac=C.Fac_Mor From Cabecdoc D INNER JOIN Clientes C ON D.Entidade=C.Cliente where D.Id in (select IdCabecOrig from LigacaoMaquinasFiscais where Estado=0)
UPDATE D SET D.LocalidadeFac=C.Fac_Local From Cabecdoc D INNER JOIN Clientes C ON D.Entidade=C.Cliente where D.Id  in (select IdCabecOrig from LigacaoMaquinasFiscais where Estado=0)
UPDATE D SET D.MoradaEntrega=C.Fac_Mor from CabecDoc D INNER JOIN Clientes C on D.Entidade=C.Cliente where D.Id  in (select IdCabecOrig from LigacaoMaquinasFiscais where Estado=0)
UPDATE D SET D.LocalidadeEntrega=C.Fac_Local from CabecDoc D INNER JOIN Clientes C on D.Entidade=C.Cliente where D.Id  in (select IdCabecOrig from LigacaoMaquinasFiscais where Estado=0)
UPDATE D SET D.PaisFac=C.Pais From Cabecdoc D INNER JOIN Clientes C ON D.Entidade=C.Cliente WHERE D.PaisFac IS NULL and D.Id  in (select IdCabecOrig from LigacaoMaquinasFiscais where Estado=0)
UPDATE D SET D.PaisEntrega=C.Pais From Cabecdoc D INNER JOIN Clientes C ON D.Entidade=C.Cliente WHERE D.PaisEntrega IS NULL and D.Id  in (select IdCabecOrig from LigacaoMaquinasFiscais where Estado=0)


-- DOCS ANULADOS NA CABECDOC, CABECDOCSTATUS
-- SELECT ID, TIPODOC, NUMDOC, * FROM CabecDoc WHERE Entidade='207' and TipoDoc='fa' and data>'2021-01-01'
-- SELECT * from LigacaoMaquinasFiscais where IdCabecOrig='A4F3EEBB-0CB0-11EC-AC57-0C96E6A4DBAA'
-- UPDATE LigacaoMaquinasFiscais SET Estado='1' where IdCabecOrig='A4F3EEBB-0CB0-11EC-AC57-0C96E6A4DBAA'

SELECT * from CabecDocStatus where Anulado='1'
SELECT C.Data, C.TipoDoc, C.NumDoc, C.Entidade from CabecDoc C, LigacaoMaquinasFiscais L, CabecDocStatus S where C.Id=S.IdCabecDoc AND L.IdCabecOrig=S.IdCabecDoc AND S.Anulado='1'
UPDATE L SET L.Estado='1' FROM LigacaoMaquinasFiscais L INNER JOIN CabecDocStatus S ON L.IdCabecOrig=S.IdCabecDoc AND S.Anulado='1'


-- ERRO DNRE UID
UPDATE LigacaoMaquinasFiscais SET Estado='1' where Resposta like 'Ocorreram erros durante o envio do documento:
A operação falhou. Consulte os erros para obter mais informação.
DFE com o IUD %' and estado='0'


--update Clientes set Fac_Mor='SANTA MARIA' where Fac_Mor is null
--update Clientes set Fac_Local='SANTA MARIA' where Fac_Local is null
--update Clientes set Fac_Tel='0000000' where Fac_Tel is null
--update Clientes set Pais='CV' Where Pais is null
--update CabecDoc set MoradaFac='SANTA MARIA' Where MoradaFac is null
--update CabecDoc set LocalidadeFac='SANTA MARIA' Where LocalidadeFac is null
--update CabecDoc set PaisFac='PT' Where Entidade='VD'
--update CabecDoc set PaisFac='CV' where Entidade != 'vd' and PaisFac is null
--update CabecDoc set MoradaEntrega='SANTA MARIA' Where MoradaEntrega is null
--update CabecDoc set LocalidadeEntrega='SANTA MARIA' Where LocalidadeEntrega is null
--update D set D.MoradaFac=C.Fac_Mor From Cabecdoc D INNER JOIN Clientes C ON D.Entidade=C.Cliente
--update D set D.LocalidadeFac=C.Fac_Local From Cabecdoc D INNER JOIN Clientes C ON D.Entidade=C.Cliente
--update D set D.MoradaFac=C.Fac_Mor from CabecDoc D INNER JOIN Clientes C on D.Entidade=C.Cliente


-- erro "Nome do parâmetro: requestDocument.Lines[6].Item: O campo 'Description' é obrigatório." o nome artigo vazio
update linhasdoc set
	Descricao = (select Descricao from Artigo A where L.Artigo=A.Artigo)
from LinhasDoc L
where l.descricao is null and l.Artigo is not null and l.IdCabecDoc in (select IdCabecOrig from LigacaoMaquinasFiscais where Estado=0)

--------------------------
--ALTER TABLE clientes ALTER COLUMN nome nvarchar(150)
--ALTER TABLE clientes ALTER COLUMN nomefiscal nvarchar(150)
--ALTER TABLE cabecdoc ALTER COLUMN nomefac nvarchar(150)




/** ATUALIZAR NOME FISCAL DE CLIENTES NOS DOCUMENTOS EMITIDOS **/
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
       CONVERT(date, [Data], 103) >= '2020-01-01'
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
       CONVERT(date, [DataDoc], 103) >= '2024-01-01'
       AND C.ID NOT IN (SELECT IdCabecOrig FROM LigacaoMaquinasFiscais WHERE ModuloOrigem = 'M')
       AND D.TipoDocumento = 3
       AND D.Natureza = 'D'
	   AND C.TipoDoc <> 'VDR'




/*
--DELETE FROM LigacaoMaquinasFiscais WHERE [IdCabecOrig] IN 
--	(SELECT C.Id FROM 
--		CabLiq   C 
--		INNER JOIN    DocumentosCCT D      
--		ON D.Documento IN ('FR02R','FR03R','FR04R','FR05R','FR06R','FR08R')
--	)
*/




