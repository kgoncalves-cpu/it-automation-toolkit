
/*===============================================================================================================
                               SELECINAR DOCUMENTOS COM ERROS DE COMUNICAÇÃO
							   AGRUPADOS PELO TIPO DE ERRO
===============================================================================================================*/
SELECT
    COALESCE(CD.TipoDoc, CL.TipoDoc) AS TipoDoc,
    LMF.Resposta,
    COUNT(*) AS Quantidade
FROM LigacaoMaquinasFiscais LMF
LEFT JOIN CabecDoc CD
    ON LMF.IdCabecOrig = CD.Id
LEFT JOIN CabLiq CL
    ON LMF.IdCabecOrig = CL.Id
WHERE LMF.Estado = 0
	AND LMF.Resposta LIKE '%DFE%NÃO%FOI%ENCONTRADO%' -- ADICIONAR FILTROS DE STRINGS DE ERROS COMUNS
    AND (
        CD.Data >= '2026-01-01'
        OR CL.DataDoc >= '2026-01-01'
    )
GROUP BY
    COALESCE(CD.TipoDoc, CL.TipoDoc),
    LMF.Resposta
ORDER BY Quantidade DESC;

/*===============================================================================================================
                               SELECINAR DOCUMENTOS COM ERROS DE COMUNICAÇÃO
===============================================================================================================*/



SELECT
    COALESCE(CD.TipoDoc, CL.TipoDoc) AS TipoDoc,
    COALESCE(CD.Serie, CL.Serie) AS Serie,
    COALESCE(CD.NumDoc, CL.NumDoc) AS NumDoc,
    LMF.Resposta
FROM LigacaoMaquinasFiscais LMF
LEFT JOIN CabecDoc CD
    ON LMF.IdCabecOrig = CD.Id
LEFT JOIN CabLiq CL
    ON LMF.IdCabecOrig = CL.Id
WHERE
    LMF.Estado = 0
    --AND LMF.Resposta LIKE '%DFE%NÃO%FOI%ENCONTRADO%'
    AND (
            CD.Data >= '2026-01-01'
         OR CL.DataDoc >= '2026-01-01'
    )
ORDER BY
    TipoDoc,
    Serie,
    NumDoc;

/*===============================================================================================================
                                Query SQL para limpeza de espaços duplicados
                                quebras de linhas e tabulações
===============================================================================================================*/

BEGIN TRANSACTION;

UPDATE Clientes
SET
    -- Limpeza do Telefone (Remove TODOS os espaços)
    Fac_Tel = REPLACE(REPLACE(Fac_Tel, CHAR(160), ''), ' ', ''),

    -- Limpeza da Localidade
    Fac_Local = LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Fac_Local,
        CHAR(13) + CHAR(10), ' '),
        CHAR(160), ' '),
        CHAR(10), ' '),
        CHAR(13), ' '),
        CHAR(9), ' '),
        '  ', ' '))),

    -- Limpeza da Morada
    Fac_Mor = LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Fac_Mor,
        CHAR(13) + CHAR(10), ' '),
        CHAR(160), ' '),
        CHAR(10), ' '),
        CHAR(13), ' '),
        CHAR(9), ' '),
        '  ', ' '))),

    -- Limpeza do Nome Fiscal
    NomeFiscal = LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(NomeFiscal,
        CHAR(13) + CHAR(10), ' '),
        CHAR(160), ' '),
        CHAR(10), ' '),
        CHAR(13), ' '),
        CHAR(9), ' '),
        '  ', ' ')))
WHERE
        Fac_Tel LIKE '% %'
     OR Fac_Tel LIKE '%' + CHAR(160) + '%'

     OR Fac_Local LIKE '%  %'
     OR Fac_Local LIKE '%' + CHAR(160) + '%'
     OR Fac_Local LIKE '%[' + CHAR(10) + CHAR(13) + CHAR(9) + ']%'

     OR Fac_Mor LIKE '%  %'
     OR Fac_Mor LIKE '%' + CHAR(160) + '%'
     OR Fac_Mor LIKE '%[' + CHAR(10) + CHAR(13) + CHAR(9) + ']%'

     OR NomeFiscal LIKE '%  %'
     OR NomeFiscal LIKE '%' + CHAR(160) + '%'
     OR NomeFiscal LIKE '%[' + CHAR(10) + CHAR(13) + CHAR(9) + ']%';

/*===============================================================================================================
                                Query SQL para Atualização Condicional
                                de informações de Clientes em Documentos de venda
                                (Corrigido para tratamento de valores NULL)
===============================================================================================================*/
UPDATE C
SET
    C.NomeFac =
        CASE
            WHEN ISNULL(C.NomeFac, '') <> ISNULL(CL.NomeFiscal, '')
                THEN CL.NomeFiscal
            ELSE C.NomeFac
        END,

    C.NumContribuinte =
        CASE
            WHEN ISNULL(C.NumContribuinte, '') <> ISNULL(CL.NumContrib, '')
                THEN CL.NumContrib
            ELSE C.NumContribuinte
        END,

    C.NumContribuinteFac =
        CASE
            WHEN ISNULL(C.NumContribuinteFac, '') <> ISNULL(CL.NumContrib, '')
                THEN CL.NumContrib
            ELSE C.NumContribuinteFac
        END,

    C.Pais =
        CASE
            WHEN ISNULL(C.Pais, '') <> ISNULL(CL.Pais, '')
                THEN CL.Pais
            ELSE C.Pais
        END,

    C.PaisFac =
        CASE
            WHEN ISNULL(C.PaisFac, '') <> ISNULL(CL.Pais, '')
                THEN CL.Pais
            ELSE C.PaisFac
        END,

    C.PaisEntrega =
        CASE
            WHEN ISNULL(C.PaisEntrega, '') <> ISNULL(CL.Pais, '')
                THEN CL.Pais
            ELSE C.PaisEntrega
        END,

    C.MoradaFac =
        CASE
            WHEN ISNULL(C.MoradaFac, '') <> ISNULL(CL.Fac_Mor, '')
                THEN CL.Fac_Mor
            ELSE C.MoradaFac
        END,

    C.MoradaEntrega =
        CASE
            WHEN ISNULL(C.MoradaEntrega, '') <> ISNULL(CL.Fac_Mor, '')
                THEN CL.Fac_Mor
            ELSE C.MoradaEntrega
        END,

    C.Localidade =
        CASE
            WHEN ISNULL(C.Localidade, '') <> ISNULL(CL.Fac_Local, '')
                THEN CL.Fac_Local
            ELSE C.Localidade
        END,

    C.LocalidadeFac =
        CASE
            WHEN ISNULL(C.LocalidadeFac, '') <> ISNULL(CL.Fac_Local, '')
                THEN CL.Fac_Local
            ELSE C.LocalidadeFac
        END,

    C.LocalidadeEntrega =
        CASE
            WHEN ISNULL(C.LocalidadeEntrega, '') <> ISNULL(CL.Fac_Local, '')
                THEN CL.Fac_Local
            ELSE C.LocalidadeEntrega
        END

FROM CabecDoc AS C
INNER JOIN Clientes AS CL
    ON C.Entidade = CL.Cliente
INNER JOIN DocumentosVenda AS D
    ON D.Documento = C.TipoDoc
INNER JOIN LigacaoMaquinasFiscais AS L
    ON L.IdCabecOrig = C.Id
WHERE
    (D.TipoDocumento = 4 OR (D.TipoDocumento = 3 AND D.BensCirculacao = 1))
    AND L.Estado = 0
    AND C.Serie = '2026'
    AND (
            ISNULL(C.NumContribuinte, '')      <> ISNULL(CL.NumContrib, '')
         OR ISNULL(C.NumContribuinteFac, '')   <> ISNULL(CL.NumContrib, '')
         OR ISNULL(C.NomeFac, '')              <> ISNULL(CL.NomeFiscal, '')
         OR ISNULL(C.Pais, '')                 <> ISNULL(CL.Pais, '')
         OR ISNULL(C.PaisFac, '')              <> ISNULL(CL.Pais, '')
         OR ISNULL(C.PaisEntrega, '')          <> ISNULL(CL.Pais, '')
         OR ISNULL(C.MoradaFac, '')            <> ISNULL(CL.Fac_Mor, '')
         OR ISNULL(C.MoradaEntrega, '')        <> ISNULL(CL.Fac_Mor, '')
         OR ISNULL(C.Localidade, '')           <> ISNULL(CL.Fac_Local, '')
         OR ISNULL(C.LocalidadeFac, '')        <> ISNULL(CL.Fac_Local, '')
         OR ISNULL(C.LocalidadeEntrega, '')    <> ISNULL(CL.Fac_Local, '')
    );


/*===============================================================================================================
                                Atualização de Recibos (CabLiq)
===============================================================================================================*/

BEGIN TRANSACTION 
UPDATE C
SET
    C.NomeLiq =
        CASE
            WHEN ISNULL(C.NomeLiq, '') <> ISNULL(CL.NomeFiscal, '')
                THEN CL.NomeFiscal
            ELSE C.NomeLiq
        END,

    C.NumContribuinteLiq =
        CASE
            WHEN ISNULL(C.NumContribuinteLiq, '') <> ISNULL(CL.NumContrib, '')
                THEN CL.NumContrib
            ELSE C.NumContribuinteLiq
        END,

    C.PaisLiq =
        CASE
            WHEN ISNULL(C.PaisLiq, '') <> ISNULL(CL.Pais, '')
                THEN CL.Pais
            ELSE C.PaisLiq
        END,

    C.MoradaLiq =
        CASE
            WHEN ISNULL(C.MoradaLiq, '') <> ISNULL(CL.Fac_Mor, '')
                THEN CL.Fac_Mor
            ELSE C.MoradaLiq
        END,

    C.LocalidadeLiq =
        CASE
            WHEN ISNULL(C.LocalidadeLiq, '') <> ISNULL(CL.Fac_Local, '')
                THEN CL.Fac_Local
            ELSE C.LocalidadeLiq
        END

FROM CabLiq C
INNER JOIN Clientes CL
    ON C.Entidade = CL.Cliente
INNER JOIN LigacaoMaquinasFiscais L
    ON L.IdCabecOrig = C.Id
WHERE
    L.Estado = 0
    AND C.Serie = '2026'
    AND (
            ISNULL(C.NumContribuinteLiq, '')      <> ISNULL(CL.NumContrib, '')
         OR ISNULL(C.NomeLiq, '')              <> ISNULL(CL.NomeFiscal, '')
         OR ISNULL(C.PaisLiq, '')                 <> ISNULL(CL.Pais, ''))


-- COMMIT;
-- ROLLBACK;