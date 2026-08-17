/***********************************************************************************
Passo 1: Correção da Configuração da Série
Garante que novos documentos não herdem o erro.
************************************************************************************/

USE PRIVOIVND;
BEGIN TRANSACTION;

-- Alterar configuração da série para Preços Brutos (Sem IVA incluído)
UPDATE SeriesVendas 
SET IvaIncluido = 0 
WHERE Serie LIKE '%2025%' AND TipoDoc = 'TD01';

-- Verificação
SELECT Serie, IvaIncluido,TipoDoc FROM SeriesVendas WHERE Serie LIKE '%2025%' AND TipoDoc='TD01';

-- ROLLBACK; -- Executar se quiser cancelar
-- COMMIT;   -- Executar se estiver OK

/***********************************************************************************
Passo 2: Correção das Linhas de Venda (LinhasDoc)
************************************************************************************/
BEGIN TRANSACTION;

UPDATE L
SET 
    L.PrecUnit = ROUND(L.PrecUnit * 1.15, 2),
    L.PrecoLiquido = ROUND(L.PrecoLiquido * 1.15, 2), -- Valor unitário após descontos
    L.TotalIva = ROUND((L.PrecUnit * 1.15 * L.Quantidade) * 0.15, 2),
    L.TotalIliquido = ROUND(L.PrecUnit * 1.15 * L.Quantidade, 2),
    L.BaseIncidencia = ROUND(L.PrecUnit * 1.15 * L.Quantidade, 2)
FROM LinhasDoc L
INNER JOIN CabecDoc C ON L.IdCabecDoc = C.Id
WHERE C.Serie LIKE '%2025%' 
  AND L.TaxaIva = 15;

-- Validação de Amostra (Usando as colunas reais da tabela)
SELECT TOP 100 Artigo, Quantidade, PrecUnit, TotalIva, TotalIliquido 
FROM LinhasDoc 
WHERE IdCabecDoc IN (SELECT Id FROM CabecDoc WHERE Serie LIKE '%2025%') AND TaxaIva = 15;

-- ROLLBACK;
COMMIT;


/***********************************************************************************
Passo 3: Atualização do Cabeçalho (CabecDoc) e Resumo Fiscal
Consolidação dos valores das linhas para o documento principal.
************************************************************************************/
BEGIN TRANSACTION;

UPDATE C
SET 
    C.TotalMerc = T.SomaMerc,
    C.TotalIva = T.SomaIva,
    C.TotalDocumento = T.SomaMerc + T.SomaIva
FROM CabecDoc C
INNER JOIN (
    SELECT IdCabecDoc, SUM(TotalIliquido) as SomaMerc, SUM(TotalIva) as SomaIva
    FROM LinhasDoc GROUP BY IdCabecDoc
) T ON C.Id = T.IdCabecDoc
WHERE C.Serie  LIKE '%2025%';

-- ROLLBACK;
COMMIT;

/***********************************************************************************
Passo 4: Atualização da Contabilidade (Historico)
************************************************************************************/
BEGIN TRANSACTION;

-- Atualizar Historico com base nos novos valores da CabecDoc
UPDATE H
SET 
    H.ValorTotal = C.TotalDocumento,
    H.TotalIva = C.TotalIva,
    H.ContraValor = C.TotalDocumento -- Coluna correta para o valor na moeda da empresa
FROM [dbo].[Historico] H
INNER JOIN [dbo].[CabecDoc] C ON H.IdDoc = C.Id
WHERE C.Serie  LIKE '%2025%' 
  AND H.Modulo = 'V';

-- Validação de Amostra (Usando colunas reais)
SELECT TOP 5 TipoDoc, NumDoc, ValorTotal, TotalIva, ContraValor 
FROM Historico 
WHERE Serie  LIKE '%2025%' AND Modulo = 'V';

-- DECISÃO:
-- ROLLBACK;
COMMIT;


/***********************************************************************************
Passo 5: Atualização de Contas Correntes (Pendentes)
************************************************************************************/
BEGIN TRANSACTION;

-- Atualização dos Pendentes via cadeia de IDs
UPDATE P
SET 
    P.ValorTotal = C.TotalDocumento, 
    P.ValorPendente = C.TotalDocumento,
    P.TotalIva = C.TotalIva,
    P.ContraValor = C.TotalDocumento
FROM [dbo].[Pendentes] P
INNER JOIN [dbo].[Historico] H ON P.IdHistorico = H.Id
INNER JOIN [dbo].[CabecDoc] C ON H.IdDoc = C.Id
WHERE C.Serie  LIKE '%2025%' AND H.Modulo = 'V';

-- Validação Final: Cruzamento de Saldos
SELECT TOP 5 
    C.NumDoc, 
    C.TotalDocumento AS [Vendas], 
    P.ValorTotal AS [C.Corrente], 
    H.ValorTotal AS [Contabilidade]
FROM CabecDoc C
LEFT JOIN Historico H ON C.Id = H.IdDoc
LEFT JOIN Pendentes P ON H.Id = P.IdHistorico
WHERE C.Serie  LIKE '%2025%' AND H.Modulo = 'V';

-- DECISÃO:
-- ROLLBACK;
COMMIT;
/***********************************************************************************
6. Análise da Divergência (1913 vs 1914)
1.914 registos em Historico mas apenas 1.913 em Pendentes, 
existe um documento que não gerou pendente (provavelmente uma Venda a Dinheiro ou um documento liquidado no ato).
[!CAUTION]
Antes de fazer o COMMIT final, executar este comando para identificar o documento "extra":
************************************************************************************/
-- Identificar o documento que está no Histórico mas não tem Pendente
SELECT TipoDoc, NumDoc, ValorTotal 
FROM Historico 
WHERE Serie  LIKE '%2025%' AND Modulo = 'V'
  AND Id NOT IN (SELECT IdHistorico FROM Pendentes WHERE Serie  LIKE '%2025%');