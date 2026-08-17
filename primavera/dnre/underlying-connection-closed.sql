/*====================================================================================
		SELECIONAR DOCUMENTOS NÃO COMUNICADOS POR TIPOS DE ERROS
====================================================================================*/

SELECT
    CD.TipoDoc,
    CD.NomeFac AS Entidade,
    CD.NumContribuinte,
    MONTH(CD.Data) AS Mes,
    YEAR(CD.Data) AS Ano,
    COUNT(CASE WHEN LMF.Estado = '0' THEN CD.NumDoc END) AS Nao_Comunicados,
    COUNT(CASE WHEN LMF.Estado = '1' THEN CD.NumDoc END) AS Comunicados,
    MAX(LMF.Resposta) AS UltimaResposta,
    COUNT(CD.NumDoc) AS Total_Geral
FROM LigacaoMaquinasFiscais LMF
INNER JOIN CabecDoc CD -- Pode ser CabLiq em casos de Recibos
    ON LMF.IdCabecOrig = CD.Id
WHERE CD.Data >= '2025-01-01'
  AND CD.Data < '2026-01-01'
  AND (
        LMF.Resposta LIKE '%An%error%occurred%while%sending%the%request%' -- LIGACAO TERMINADA
        OR LMF.Resposta LIKE '%subjacente%foi%fechada%'
        OR LMF.Resposta LIKE '%A%ligação%terminou%inesperadamente%'
        OR LMF.Resposta LIKE '%502%Bad%Gateway%'
        OR LMF.Resposta LIKE '%DFE%' -- ERROS DE ASSINATURA DE DOCUMENTOS
    )
GROUP BY 
    CD.TipoDoc,
    CD.NomeFac,
    CD.NumContribuinte,
    MONTH(CD.Data),
    YEAR(CD.Data)
ORDER BY 
    Ano DESC,
    Mes DESC,
    CD.NomeFac ASC;

/*======================================================================================================================
			SELECIONAR DOCUMENTOS COMUNICADOS E NÃO COMUNICADOS COM OS DEVIDOS ERROS
======================================================================================================================*/

SELECT 
    CD.TipoDoc,
    CD.NomeFac AS Entidade,
    CD.NumContribuinte,
    MONTH(CD.Data) AS Mes,
    YEAR(CD.Data) AS Ano,
    -- Contagem por status
    COUNT(CASE WHEN LMF.Estado = '0' THEN CD.NumDoc END) AS Nao_Comunicados,
    COUNT(CASE WHEN LMF.Estado = '1' THEN CD.NumDoc END) AS Comunicados,
    -- Campo de resposta da tabela de ligação
    MAX(LMF.Resposta) AS UltimaResposta, 
    COUNT(CD.NumDoc) AS Total_Geral
FROM LigacaoMaquinasFiscais LMF
INNER JOIN CabecDoc CD
    ON LMF.IdCabecOrig = CD.Id
WHERE Data BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY 
    CD.TipoDoc, 
    CD.NomeFac, 
    CD.NumContribuinte, 
    MONTH(CD.Data), 
    YEAR(CD.Data)
ORDER BY 
    Ano DESC, 
    Mes DESC, 
    CD.NomeFac ASC;