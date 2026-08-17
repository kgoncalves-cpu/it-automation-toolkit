/*
	AUTHOR: KEVIN GONÇALVES
	DATE: 26 DE MAIO DE 2026
	Compare totalizers of CABECDOC LINHASDOC and RESUMOIVA
	with different numbers and same ID's and update ResumoIva
*/

-- 1. ISOLAMENTO DOS DADOS EM TABELA TEMPORÁRIA
IF OBJECT_ID('tempdb..#TempDiferencas') IS NOT NULL 
    DROP TABLE #TempDiferencas;

WITH CTE_Linhas AS (
    SELECT 
        IdCabecDoc,
        SUM(PrecoLiquido) AS TotalLinhas
    FROM LinhasDoc
    GROUP BY IdCabecDoc
),
CTE_ResumoIva AS (
    SELECT 
        TipoDoc, 
        Serie, 
        NumDoc,
        ID,
        SUM(Valor) AS TotalIva
    FROM ResumoIva
    GROUP BY TipoDoc, Serie, NumDoc, ID
)
SELECT
    cd.ID AS IdCabecDoc,
    cd.TipoDoc,
    cd.Serie,
    cd.NumDoc AS CD_NUM,
    r.NumDoc AS RI_NUM,
    cd.TotalDocumento AS Total_CabecDoc,
    ISNULL(l.TotalLinhas, 0) AS Total_LinhasDoc,
    ISNULL(r.TotalIva, 0) AS Total_ResumoIva,
    (ISNULL(l.TotalLinhas, 0) + ISNULL(r.TotalIva, 0)) AS Soma_Linhas_E_Iva,
    (cd.TotalDocumento - (ISNULL(l.TotalLinhas, 0) + ISNULL(r.TotalIva, 0))) AS Diferenca
INTO #TempDiferencas
FROM CabecDoc cd
LEFT JOIN CTE_Linhas l ON cd.ID = l.IdCabecDoc
LEFT JOIN CTE_ResumoIva r ON cd.ID = r.ID
WHERE cd.NumDoc <> r.NumDoc
  AND cd.Serie = '2026C';

-- Opcional: Visualizar os registos que serão atualizados
SELECT * FROM #TempDiferencas;

/*
==================================================================================================
   2. BLOCO DE ATUALIZAÇÃO COM TRANSACTION
==================================================================================================
*/
BEGIN TRY
    BEGIN TRANSACTION;

    -- Atualização baseada estritamente nos IDs mapeados com divergência na temporária
    UPDATE RI
    SET RI.NumDoc = TMP.CD_NUM
    FROM ResumoIva RI
    INNER JOIN #TempDiferencas TMP 
        ON RI.ID = TMP.IdCabecDoc;

    -- Se tudo correr bem, efetiva as alterações
    COMMIT TRANSACTION;
    PRINT 'Atualização realizada e transação concluída com sucesso!';

END TRY
BEGIN CATCH
    -- Em caso de erro, desfaz qualquer alteração
    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
        PRINT 'Erro detetado! Transação revertida (Rollback efetuado).';
    END
    
    -- Apresenta o erro ocorrido
    SELECT 
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

-- Limpeza da tabela temporária
/*
IF OBJECT_ID('tempdb..#TempDiferencas') IS NOT NULL 
    DROP TABLE #TempDiferencas;
*/