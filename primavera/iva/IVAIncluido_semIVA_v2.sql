/*********************************************************************************************************************************
-- SCRIPT DE ATUALIZAÇÃO DE VALORES DE FATURAS IMPORTADAS COM IVA
-- OBJETIVO PRIMÁRIO: REMOVER PARÂMETRO "IVA INCLUIDO" E RECALCULAR VALORES TOTAIS UTILIZANDO O CAMPO PrecoUnit COMO BASE
-- OBJETIVO SECUNDÁRIO: ARREDONDAR CASAS DECIMAIS PARA O PRIMEIRO ALGARISMO DAS UNIDADES
-- AUTOR: KEVIN GONCAÇVES
**********************************************************************************************************************************/

USE PRIVOIVND;
BEGIN TRANSACTION;

/*******************************************
-- 0. PREPARAÇÃO: INSERIR DOCUMENTOS NA TABELA DE COMUNICAÇÃO
********************************************/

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
	   AND C.Serie  LIKE '%2025%'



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

/*******************************************************************************
-- 1. CORREÇÃO DA CONFIGURAÇÃO DA SÉRIE
*******************************************************************************/
UPDATE SeriesVendas 
SET IvaIncluido = 0 
WHERE Serie  LIKE '%2025%';

/**************************************************************************
-- 2. CORREÇÃO DAS LINHAS (Tratar PrecUnit como Base Real)
**************************************************************************/

UPDATE L
SET 
    L.PrecoLiquido = ROUND(L.PrecUnit,0),
    L.TotalIva = ROUND((L.PrecUnit * L.Quantidade) * (L.TaxaIva / 100), 2), -- Manter casad decimais IVA para cálculos em CabecDoc
    L.TotalIliquido = ROUND(L.PrecUnit * L.Quantidade, 0),
    L.BaseIncidencia = ROUND(L.PrecUnit * L.Quantidade, 0),
	L.RegimeIva = 0, -- Mudar regime de IVA
	L.Arred = 0,
	L.DifArredondamentoMAlt = 0,
	L.DifArredondamentoMBase = 0
	
	--SELECT *
FROM LinhasDoc L
INNER JOIN CabecDoc C ON L.IdCabecDoc = C.Id
WHERE C.Serie  LIKE '%2025%' AND L.IdCabecDoc IN (SELECT IdCabecDoc FROM LigacaoMaquinasFiscais WHERE Estado=0);


/**************************************************************************
-- 3. CORREÇÃO DO CABEÇALHO (CabecDoc)
**************************************************************************/
UPDATE C
SET 
    C.TotalMerc = T.SomaMerc,
    C.TotalIva = ROUND(T.SomaIva,0), -- Arredondar TotalIVA após a soma
    C.TotalDocumento = ROUND(T.SomaMerc + T.SomaIva,0),
	C.RegimeIva = 0,
	C. Arredondamento = 0,
	C. ArredondamentoIva = 0
	
FROM CabecDoc C
INNER JOIN (
    SELECT IdCabecDoc, SUM(TotalIliquido) as SomaMerc, SUM(TotalIva) as SomaIva
    FROM LinhasDoc GROUP BY IdCabecDoc
) T ON C.Id = T.IdCabecDoc
WHERE C.Serie  LIKE '%2025%' AND C.Id IN (SELECT IdCabecDoc FROM LigacaoMaquinasFiscais WHERE Estado=0);

-- ROLLBACK; -- Se os valores ainda divergirem do XML
-- COMMIT;   -- Se o valor bater 100%


/**************************************************************************
-- 4. CORREÇÃO DO RESUMOIVA (JOIN por TipoDoc, NumDoc, Serie)
**************************************************************************/
UPDATE R
SET 
    R.Incidencia = T.Base,
    R.Valor = T.Iva
FROM ResumoIVA R
INNER JOIN (
    SELECT C.TipoDoc, C.NumDoc, C.Serie, L.TaxaIva, 
           SUM(L.TotalIliquido) as Base, SUM(L.TotalIva) as Iva
    FROM LinhasDoc L
    INNER JOIN CabecDoc C ON L.IdCabecDoc = C.Id
    WHERE C.Serie  LIKE '%2025%'
    GROUP BY C.TipoDoc, C.NumDoc, C.Serie, L.TaxaIva
) T ON R.TipoDoc = T.TipoDoc AND R.NumDoc = T.NumDoc AND R.Serie = T.Serie AND R.TaxaIva = T.TaxaIva
WHERE R.Serie  LIKE '%2025%';


/**************************************************************************
-- 5. SINCRONIZAÇÃO FINANCEIRA (Historico e Pendentes)
**************************************************************************/
UPDATE H
SET 
    H.ValorTotal = C.TotalDocumento,
    H.TotalIva = C.TotalIva,
    H.ContraValor = C.TotalDocumento
FROM Historico H
INNER JOIN CabecDoc C ON H.IdDoc = C.Id
WHERE C.Serie  LIKE '%2025%' AND H.Modulo = 'V';

UPDATE P
SET 
    P.ValorTotal = C.TotalDocumento,
    P.ValorPendente = C.TotalDocumento,
    P.TotalIva = C.TotalIva,
    P.ContraValor = C.TotalDocumento
FROM Pendentes P
INNER JOIN Historico H ON P.IdHistorico = H.Id
INNER JOIN CabecDoc C ON H.IdDoc = C.Id
WHERE C.Serie  LIKE '%2025%' AND H.Modulo = 'V';


/**************************************************************************
-- VALIDAÇÃO DAS FATURAS 8876 e 8877
**************************************************************************/
SELECT NumDoc, TotalMerc, TotalIva, TotalDocumento 
FROM CabecDoc 
WHERE Serie  LIKE '%2025%' AND NumDoc = 8876 OR NumDoc=8877;

-- ROLLBACK; -- Se os valores ainda divergirem do XML
-- COMMIT;   -- Se o valor bater 100%
