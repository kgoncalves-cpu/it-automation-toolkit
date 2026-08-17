SELECT TOP 100  * FROM [PRIVOIVND].. Pendentes WHERE IdCabecDoc IN (SELECT ID FROM CabecDoc WHERE Serie LIKE '%2025%')

SELECT Assinatura,TotalDesc,TotalDocumento,TotalIva,TotalMerc,* FROM CabecDoc WHERE Serie LIKE '%2025%' AND NumDoc='8877'
SELECT * FROM PRIPUMPIT.. CabecDocStatus


SELECT TOP 100 id,CodIva,* FROM ResumoIva WHERE NumDoc='8877'

SELECT TOP 100  IdCabecDoc,Descricao,CodIva,* FROM PRIVOIVND..LinhasDoc WHERE CodIva IS NULL

DELETE FROM LinhasDoc WHERE CodIva IS NULL

SELECT * FROM LigacaoMaquinasFiscais WHERE Estado=1--NumDoc='8877' OR NumDoc='1495'

SELECT * FROM SeriesMaquinasFiscais WHERE Id='E851DF0B-DDC2-11F0-9D26-00155D876500'

SELECT TOP 100 Arred,DifArredondamentoMAlt,DifArredondamentoMBase,* FROM PRIVOIVND..LinhasDoc

SELECT TOP 100 Arredondamento,ArredondamentoIva,* FROM PRIVOIVND..CabecDoc WHERE Id='F1552EC3-6ED2-11F0-9D1B-00155D876500'

UPDATE LinhasDoc
SET DifArredondamentoMAlt= 0

UPDATE LinhasDoc
SET DifArredondamentoMBase= 0

UPDATE LinhasDoc
SET Arred= 0