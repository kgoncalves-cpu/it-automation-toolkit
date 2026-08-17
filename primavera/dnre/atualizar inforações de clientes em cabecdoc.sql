
/*===============================================================================================================
								Query SQL para Atualização Condicional
								de informações de Clientes em Documentos de venda
=================================================================================================================*/
SELECT 
    CD.NumDoc,
    CD.TipoDoc,
    L.Estado AS Status_Fiscal,
    D.TipoDocumento,
    CL.Pais AS Pais_Cliente,
    CD.Pais AS Pais_Doc
FROM CabecDoc CD
INNER JOIN Clientes CL ON CD.Entidade = CL.Cliente
LEFT JOIN DocumentosVenda D ON D.Documento = CD.TipoDoc
LEFT JOIN LigacaoMaquinasFiscais L ON L.IdCabecOrig = CD.Id 
WHERE CD.Serie = '2026'
    AND (CD.Pais <> CL.Pais OR CD.NumContribuinte <> CL.NumContrib)


UPDATE C
SET 
    C.Nome = CASE WHEN ISNULL(C.Nome, '') <> CL.NomeFiscal THEN CL.NomeFiscal ELSE C.Nome END,
    C.NomeFac = CASE WHEN ISNULL(C.NomeFac, '') <> CL.NomeFiscal THEN CL.NomeFiscal ELSE C.NomeFac END,
    C.NumContribuinte = CASE WHEN ISNULL(C.NumContribuinte, '') <> CL.NumContrib THEN CL.NumContrib ELSE C.NumContribuinte END,
    C.NumContribuinteFac = CASE WHEN ISNULL(C.NumContribuinteFac, '') <> CL.NumContrib THEN CL.NumContrib ELSE C.NumContribuinteFac END,
    C.Pais = CASE WHEN ISNULL(C.Pais, '') <> CL.Pais THEN CL.Pais ELSE C.Pais END,
    C.PaisFac = CASE WHEN ISNULL(C.PaisFac, '') <> CL.Pais THEN CL.Pais ELSE C.PaisFac END,
    C.PaisEntrega = CASE WHEN ISNULL(C.PaisEntrega, '') <> CL.Pais THEN CL.Pais ELSE C.PaisEntrega END,
    C.MoradaFac = CASE WHEN ISNULL(C.MoradaFac, '') <> CL.Fac_Mor THEN CL.Fac_Mor ELSE C.MoradaFac END,
    C.Localidade = CASE WHEN ISNULL(C.Localidade, '') <> CL.Fac_Local THEN CL.Fac_Local ELSE C.Localidade END
FROM CabecDoc AS C
INNER JOIN Clientes AS CL ON C.Entidade = CL.Cliente
LEFT JOIN LigacaoMaquinasFiscais AS L ON L.IdCabecOrig = C.Id 
WHERE C.Serie = '2026'
    AND (L.Estado = 0 OR L.Estado IS NULL) -- PROTEÇÃO: Só altera se for rascunho (0) ou não existir na fiscal (NULL)
    AND CL.NomeFiscal <> 'cliente_20chr'
    AND (
        ISNULL(C.NumContribuinte, '') <> CL.NumContrib 
        OR ISNULL(C.Pais, '') <> CL.Pais
    )