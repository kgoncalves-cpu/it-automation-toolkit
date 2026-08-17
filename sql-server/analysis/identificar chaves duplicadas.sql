SELECT tdu.*, cd.NumDoc, cd.RefDocOrig  
FROM CabecDoc CD 
INNER JOIN TDU_BC_ImportadorZoiXml TDU ON TDU.idDocGerado=CD.Id
WHERE CD.Serie LIKE '%2025%'
ORDER BY CD.NumDoc


--- Query para identificar documentos com RefDocOrig duplicada ---
SELECT 
    (SELECT Nome FROM Clientes WHERE Cliente = CD.Entidade) AS NomeCliente,
	CD.Serie,
    CD.NumDoc,
    CD.RefDocOrig,
    CD.TotalDocumento,
    (SELECT COUNT(*) FROM LinhasDoc WHERE IdCabecDoc = CD.Id) AS QTD_LINHASDOC,
    CD.* FROM CabecDoc CD
INNER JOIN (
    -- Subquery que identifica apenas as chaves duplicadas
    SELECT RefDocOrig, Serie, TipoDoc
    FROM CabecDoc
    WHERE RefDocOrig IS NOT NULL AND RefDocOrig <> ''
    GROUP BY RefDocOrig, Serie, TipoDoc
    HAVING COUNT(*) > 1
) Duplicados ON CD.RefDocOrig = Duplicados.RefDocOrig 
             AND CD.Serie = Duplicados.Serie 
             AND CD.TipoDoc = Duplicados.TipoDoc
WHERE CD.Serie = '2025'
ORDER BY CD.RefDocOrig, CD.Data;

-------------------------------------------------------------------------------
----------		 Query para identificar documentos duplicados
-------------------------------------------------------------------------------
SELECT DISTINCT TAB1.* ,CD.DATA, CD.NumDoc, CD.Id, CD.TotalDocumento
FROM 
(SELECT TipoDoc, Serie, RefDocOrig, COUNT(*) as Qtd
FROM CabecDoc

GROUP BY TipoDoc, Serie, RefDocOrig
HAVING COUNT(*) > 1) TAB1
INNER JOIN CabecDoc CD ON TAB1.RefDocOrig=CD.RefDocOrig
			AND TAB1.Serie=CD.Serie
			AND TAB1.TipoDoc= CD.TipoDoc
WHERE CD.Serie LIKE '%2025%'
ORDER BY CD.Data, TAB1.RefDocOrig,CD.NumDoc;

SELECT Serie, RefDocOrig, TotalDocumento,* FROM CabecDoc
WHERE RefDocOrig='2279'

SELECT TipoDoc, Serie, RefDocOrig, COUNT(*) as Qtd
FROM CabecDoc
GROUP BY TipoDoc, Serie, RefDocOrig
HAVING COUNT(*) > 1;