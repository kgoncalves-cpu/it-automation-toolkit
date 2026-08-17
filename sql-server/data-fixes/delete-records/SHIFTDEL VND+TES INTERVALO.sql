/****************************************************************************************
ELIMINAÇÃO CONTROLADA DE DOCUMENTOS DE VENDA, TESOURARIA E CONTAS CORRENTES

Cliente: TECV
TipoDoc: FA
Serie: EV26
Intervalo: 422 a 1297

REGRAS APLICADAS:
1. LinhasDocRascunhos usa FK IdCabecDoc.
2. LinhasTesourariaRubricas usa FK IdLinhasTesouraria.
3. TDU_BC_ImportadorXml não existe neste ambiente e fica comentado.
4. LigacaoMaquinasFiscais usa FK IdCabecDocOrig e só deve ser eliminada quando Estado = 0.

INSTRUÇÕES:
1. Executar primeiro com @ExecutarDelete = 0.
2. Validar as contagens apresentadas.
3. Efetuar backup completo da base de dados antes da eliminação definitiva.
4. Alterar @ExecutarDelete para 1 apenas após validação técnica.
****************************************************************************************/

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @TipoDoc VARCHAR(10) = 'FA';
DECLARE @Serie   VARCHAR(20) = 'EV26';

DECLARE @NumDocInicio INT = 422;
DECLARE @NumDocFim    INT = 1297;

DECLARE @ExecutarDelete BIT = 1; -- 0 = validação com ROLLBACK | 1 = eliminação com COMMIT

BEGIN TRY

    BEGIN TRANSACTION;

    /****************************************************************************************
    1. IDENTIFICAÇÃO DOS DOCUMENTOS DE VENDA
    ****************************************************************************************/

    IF OBJECT_ID('tempdb..#Docs') IS NOT NULL DROP TABLE #Docs;

    SELECT
        CD.Id,
        CD.TipoDoc,
        CD.Serie,
        CD.NumDoc
    INTO #Docs
    FROM CabecDoc CD
    WHERE CD.TipoDoc = @TipoDoc
      AND CD.Serie   = @Serie
      AND CD.NumDoc BETWEEN @NumDocInicio AND @NumDocFim;


    /****************************************************************************************
    2. IDENTIFICAÇÃO DOS REGISTOS DE HISTÓRICO
    ****************************************************************************************/

    IF OBJECT_ID('tempdb..#Historico') IS NOT NULL DROP TABLE #Historico;

    SELECT
        H.Id,
        H.TipoDoc,
        H.Serie,
        H.NumDoc
    INTO #Historico
    FROM Historico H
    WHERE H.TipoDoc = @TipoDoc
      AND H.Serie   = @Serie
      AND H.NumDoc BETWEEN @NumDocInicio AND @NumDocFim;


    /****************************************************************************************
    3. IDENTIFICAÇÃO DAS LINHAS DE LIQUIDAÇÃO / CONTAS CORRENTES
    ****************************************************************************************/

    IF OBJECT_ID('tempdb..#LinhasLiq') IS NOT NULL DROP TABLE #LinhasLiq;

    SELECT DISTINCT
        LL.Id,
        LL.IdCabLiq
    INTO #LinhasLiq
    FROM LinhasLiq LL
    WHERE
        (
            LL.TipoDocOrig = @TipoDoc
            AND LL.SerieOrig = @Serie
            AND LL.NumDocOrigInt BETWEEN @NumDocInicio AND @NumDocFim
        )
        OR
        (
            LL.TipoDoc = @TipoDoc
            AND LL.Serie = @Serie
            AND LL.NumDoc BETWEEN @NumDocInicio AND @NumDocFim
        )
        OR
        (
            LL.IdHistorico IN (
                SELECT Id
                FROM #Historico
            )
        );


    /****************************************************************************************
    4. IDENTIFICAÇÃO DOS CABEÇALHOS DE LIQUIDAÇÃO
    ****************************************************************************************/

    IF OBJECT_ID('tempdb..#CabLiq') IS NOT NULL DROP TABLE #CabLiq;

    SELECT DISTINCT
        CL.Id,
        CL.TipoDoc,
        CL.Serie,
        CL.NumDoc
    INTO #CabLiq
    FROM CabLiq CL
    WHERE CL.Id IN (
        SELECT IdCabLiq
        FROM #LinhasLiq
        WHERE IdCabLiq IS NOT NULL
    );


    /****************************************************************************************
    5. IDENTIFICAÇÃO DOS CABEÇALHOS DE TESOURARIA
    ****************************************************************************************/

    IF OBJECT_ID('tempdb..#CabecTesouraria') IS NOT NULL DROP TABLE #CabecTesouraria;

    SELECT DISTINCT
        CT.Id,
        CT.TipoDoc,
        CT.Serie,
        CT.NumDoc
    INTO #CabecTesouraria
    FROM CabecTesouraria CT
    WHERE
        (
            CT.IdDocOriginal IN (
                SELECT Id
                FROM #Docs
            )
        )
        OR
        (
            CT.TipoDoc = @TipoDoc
            AND CT.Serie = @Serie
            AND CT.NumDoc BETWEEN @NumDocInicio AND @NumDocFim
        );


    /****************************************************************************************
    6. IDENTIFICAÇÃO DAS LINHAS DE TESOURARIA
    ****************************************************************************************/

    IF OBJECT_ID('tempdb..#LinhasTesouraria') IS NOT NULL DROP TABLE #LinhasTesouraria;

    SELECT DISTINCT
        LT.Id,
        LT.IdCabecTesouraria,
        LT.IdMovimentosBancos,
        LT.IdAplicacoes,
        LT.IdChequeOrigem,
        LT.IdLinhaLiq
    INTO #LinhasTesouraria
    FROM LinhasTesouraria LT
    WHERE
        LT.IdCabecTesouraria IN (
            SELECT Id
            FROM #CabecTesouraria
        )
        OR LT.IdDocOriginal IN (
            SELECT Id
            FROM #Docs
        )
        OR LT.IdLinhaLiq IN (
            SELECT Id
            FROM #LinhasLiq
        );


    /****************************************************************************************
    7. IDENTIFICAÇÃO DOS MOVIMENTOS BANCÁRIOS
    ****************************************************************************************/

    IF OBJECT_ID('tempdb..#MovimentosBancos') IS NOT NULL DROP TABLE #MovimentosBancos;

    SELECT DISTINCT
        MB.Id
    INTO #MovimentosBancos
    FROM MovimentosBancos MB
    WHERE
        (
            MB.TipoDocOriginal = @TipoDoc
            AND MB.SerieOriginal = @Serie
            AND MB.NumDocOriginal BETWEEN @NumDocInicio AND @NumDocFim
        )
        OR MB.Id IN (
            SELECT IdMovimentosBancos
            FROM #LinhasTesouraria
            WHERE IdMovimentosBancos IS NOT NULL

            UNION

            SELECT IdAplicacoes
            FROM #LinhasTesouraria
            WHERE IdAplicacoes IS NOT NULL

            UNION

            SELECT IdChequeOrigem
            FROM #LinhasTesouraria
            WHERE IdChequeOrigem IS NOT NULL
        )
        OR MB.IdTalaoDeposito IN (
            SELECT Id
            FROM #CabecTesouraria
        )
        OR MB.IdTransferencia IN (
            SELECT Id
            FROM #CabecTesouraria
        );

    INSERT INTO #MovimentosBancos (Id)
    SELECT DISTINCT
        MB.Id
    FROM MovimentosBancos MB
    WHERE
        (
            MB.IdMovimentosBancos IN (
                SELECT Id
                FROM #MovimentosBancos
            )
            OR MB.IdChequeOrigem IN (
                SELECT Id
                FROM #MovimentosBancos
            )
            OR MB.IdTransferencia IN (
                SELECT Id
                FROM #MovimentosBancos
            )
        )
        AND NOT EXISTS (
            SELECT 1
            FROM #MovimentosBancos X
            WHERE X.Id = MB.Id
        );


    /****************************************************************************************
    8. VALIDAÇÃO INICIAL
    ****************************************************************************************/

    PRINT '============================================================';
    PRINT 'VALIDAÇÃO INICIAL DOS REGISTOS IDENTIFICADOS';
    PRINT '============================================================';

    SELECT 'CabecDoc' AS Tabela, COUNT(*) AS Total FROM #Docs
    UNION ALL
    SELECT 'Historico', COUNT(*) FROM #Historico
    UNION ALL
    SELECT 'LinhasLiq', COUNT(*) FROM #LinhasLiq
    UNION ALL
    SELECT 'CabLiq', COUNT(*) FROM #CabLiq
    UNION ALL
    SELECT 'CabecTesouraria', COUNT(*) FROM #CabecTesouraria
    UNION ALL
    SELECT 'LinhasTesouraria', COUNT(*) FROM #LinhasTesouraria
    UNION ALL
    SELECT 'MovimentosBancos', COUNT(*) FROM #MovimentosBancos
    UNION ALL
    SELECT 'LigacaoMaquinasFiscais Estado 0', COUNT(*)
    FROM LigacaoMaquinasFiscais LMF
    INNER JOIN #Docs D
        ON LMF.IdCabecOrig = D.Id
    WHERE LMF.Estado = 0;

    PRINT '============================================================';
    PRINT 'DOCUMENTOS DE VENDA IDENTIFICADOS';
    PRINT '============================================================';

    SELECT
        TipoDoc,
        Serie,
        NumDoc,
        Id
    FROM #Docs
    ORDER BY NumDoc;


    /****************************************************************************************
    9. ELIMINAÇÃO DE DEPENDÊNCIAS DE CONTAS CORRENTES
    ****************************************************************************************/

    IF OBJECT_ID('dbo.DetalheLiq', 'U') IS NOT NULL
    BEGIN
        DELETE DL
        FROM DetalheLiq DL
        WHERE DL.IdLinhaLiq IN (
            SELECT Id
            FROM #LinhasLiq
        );

        PRINT CONCAT('DetalheLiq eliminado: ', @@ROWCOUNT);
    END;

    IF OBJECT_ID('dbo.ResumoRetencaoLiq', 'U') IS NOT NULL
    BEGIN
        DELETE RRL
        FROM ResumoRetencaoLiq RRL
        WHERE RRL.IdLinhaLiq IN (
            SELECT Id
            FROM #LinhasLiq
        );

        PRINT CONCAT('ResumoRetencaoLiq eliminado: ', @@ROWCOUNT);
    END;

    IF OBJECT_ID('dbo.CabLiqExtended', 'U') IS NOT NULL
    BEGIN
        DELETE CLE
        FROM CabLiqExtended CLE
        WHERE CLE.IdCabLiq IN (
            SELECT Id
            FROM #CabLiq
        );

        PRINT CONCAT('CabLiqExtended eliminado: ', @@ROWCOUNT);
    END;

    IF OBJECT_ID('dbo.HistoricoPropostaPagamento', 'U') IS NOT NULL
    BEGIN
        DELETE HPP
        FROM HistoricoPropostaPagamento HPP
        WHERE HPP.IdCabLiq IN (
            SELECT Id
            FROM #CabLiq
        );

        PRINT CONCAT('HistoricoPropostaPagamento eliminado: ', @@ROWCOUNT);
    END;


    /****************************************************************************************
    10. ELIMINAÇÃO DE DEPENDÊNCIAS DE TESOURARIA
    ****************************************************************************************/

    IF OBJECT_ID('dbo.LinhasTesourariaRubricas', 'U') IS NOT NULL
    BEGIN
        DELETE LTR
        FROM LinhasTesourariaRubricas LTR
        WHERE LTR.IdLinhasTesouraria IN (
            SELECT Id
            FROM #LinhasTesouraria
        );

        PRINT CONCAT('LinhasTesourariaRubricas eliminado: ', @@ROWCOUNT);
    END;

    IF OBJECT_ID('dbo.ExtractoRubricas', 'U') IS NOT NULL
    BEGIN
        DELETE ER
        FROM ExtractoRubricas ER
        WHERE ER.IdMovimentosBancos IN (
            SELECT Id
            FROM #MovimentosBancos
        );

        PRINT CONCAT('ExtractoRubricas eliminado: ', @@ROWCOUNT);
    END;


    /****************************************************************************************
    11. ELIMINAÇÃO DE LINHAS PENDENTES
    ****************************************************************************************/

    DELETE LP
    FROM LinhasPendentes LP
    WHERE
        LP.IdHistorico IN (
            SELECT Id
            FROM #Historico
        )
        OR LP.IdLinhaTesouraria IN (
            SELECT Id
            FROM #LinhasTesouraria
        );

    PRINT CONCAT('LinhasPendentes eliminado: ', @@ROWCOUNT);


    /****************************************************************************************
    12. ELIMINAÇÃO DE LINHAS DE TESOURARIA
    ****************************************************************************************/

    DELETE LT
    FROM LinhasTesouraria LT
    WHERE LT.Id IN (
        SELECT Id
        FROM #LinhasTesouraria
    );

    PRINT CONCAT('LinhasTesouraria eliminado: ', @@ROWCOUNT);


    /****************************************************************************************
    13. ELIMINAÇÃO DE MOVIMENTOS BANCÁRIOS
    ****************************************************************************************/

    DELETE MB
    FROM MovimentosBancos MB
    WHERE MB.Id IN (
        SELECT Id
        FROM #MovimentosBancos
    );

    PRINT CONCAT('MovimentosBancos eliminado: ', @@ROWCOUNT);


    /****************************************************************************************
    14. ELIMINAÇÃO DE LINHAS E CABEÇALHOS DE LIQUIDAÇÃO
    ****************************************************************************************/

    DELETE LL
    FROM LinhasLiq LL
    WHERE LL.Id IN (
        SELECT Id
        FROM #LinhasLiq
    );

    PRINT CONCAT('LinhasLiq eliminado: ', @@ROWCOUNT);

    DELETE CL
    FROM CabLiq CL
    WHERE CL.Id IN (
        SELECT Id
        FROM #CabLiq
    );

    PRINT CONCAT('CabLiq eliminado: ', @@ROWCOUNT);


    /****************************************************************************************
    15. ELIMINAÇÃO DE LIGAÇÃO A MÁQUINAS FISCAIS
    Regra aplicada:
    - FK: IdCabecDocOrig
    - Eliminar apenas quando Estado = 0
    ****************************************************************************************/

    IF OBJECT_ID('dbo.LigacaoMaquinasFiscais', 'U') IS NOT NULL
    BEGIN
        DELETE LMF
        FROM LigacaoMaquinasFiscais LMF
        INNER JOIN #Docs D
            ON LMF.IdCabecOrig = D.Id
        WHERE LMF.Estado = 0;

        PRINT CONCAT('LigacaoMaquinasFiscais eliminado com Estado = 0: ', @@ROWCOUNT);
    END;


    /****************************************************************************************
    16. ELIMINAÇÃO DE DEPENDÊNCIAS DOS DOCUMENTOS DE VENDA
    ****************************************************************************************/

    DELETE LDS
    FROM LinhasDocStatus LDS
    INNER JOIN LinhasDoc LD
        ON LDS.IdLinhasDoc = LD.Id
    INNER JOIN #Docs D
        ON LD.IdCabecDoc = D.Id;

    PRINT CONCAT('LinhasDocStatus eliminado: ', @@ROWCOUNT);

    IF OBJECT_ID('dbo.LinhasDocStatusRascunhos', 'U') IS NOT NULL
    BEGIN
        DELETE LDSR
        FROM LinhasDocStatusRascunhos LDSR
        INNER JOIN LinhasDoc LD
            ON LDSR.IdLinhasDoc = LD.Id
        INNER JOIN #Docs D
            ON LD.IdCabecDoc = D.Id;

        PRINT CONCAT('LinhasDocStatusRascunhos eliminado: ', @@ROWCOUNT);
    END;

    DELETE CDS
    FROM CabecDocStatus CDS
    INNER JOIN #Docs D
        ON CDS.IdCabecDoc = D.Id;

    PRINT CONCAT('CabecDocStatus eliminado: ', @@ROWCOUNT);

    DELETE CDE
    FROM CabecDocExtended CDE
    INNER JOIN #Docs D
        ON CDE.IdCabecDoc = D.Id;

    PRINT CONCAT('CabecDocExtended eliminado: ', @@ROWCOUNT);

    DELETE CDT
    FROM CabecDocTaxFree CDT
    INNER JOIN #Docs D
        ON CDT.IdCabecDoc = D.Id;

    PRINT CONCAT('CabecDocTaxFree eliminado: ', @@ROWCOUNT);

    DELETE CDR
    FROM CabecDocRascunhos CDR
    WHERE CDR.TipoDoc = @TipoDoc
      AND CDR.Serie   = @Serie
      AND CDR.NumDoc BETWEEN @NumDocInicio AND @NumDocFim;

    PRINT CONCAT('CabecDocRascunhos eliminado: ', @@ROWCOUNT);


    /****************************************************************************************
    17. IMPORTADOR XML
    Tabela inexistente neste ambiente.
    Bloco mantido comentado.
    ****************************************************************************************/

    /*
    IF OBJECT_ID('dbo.TDU_BC_ImportadorXml', 'U') IS NOT NULL
    BEGIN
        DELETE IX
        FROM TDU_BC_ImportadorXml IX
        WHERE IX.TipoDoc = @TipoDoc
          AND IX.Serie   = @Serie
          AND IX.NumDoc BETWEEN @NumDocInicio AND @NumDocFim;

        PRINT CONCAT('TDU_BC_ImportadorXml eliminado: ', @@ROWCOUNT);
    END;
    */


    /****************************************************************************************
    18. ELIMINAÇÃO DE RESUMO DE IVA
    ****************************************************************************************/

    IF OBJECT_ID('dbo.ResumoIva', 'U') IS NOT NULL
    BEGIN
        DELETE RI
        FROM ResumoIva RI
        WHERE RI.TipoDoc = @TipoDoc
          AND RI.Serie   = @Serie
          AND RI.NumDoc BETWEEN @NumDocInicio AND @NumDocFim;

        PRINT CONCAT('ResumoIva eliminado: ', @@ROWCOUNT);
    END;


    /****************************************************************************************
    19. ELIMINAÇÃO DAS LINHAS DE DOCUMENTO
    ****************************************************************************************/

    DELETE LD
    FROM LinhasDoc LD
    INNER JOIN #Docs D
        ON LD.IdCabecDoc = D.Id;

    PRINT CONCAT('LinhasDoc eliminado: ', @@ROWCOUNT);


    /****************************************************************************************
    20. ELIMINAÇÃO DE LINHAS DE DOCUMENTO RASCUNHO
    Regra aplicada:
    - LinhasDocRascunhos usa FK IdCabecDoc.
    ****************************************************************************************/

    IF OBJECT_ID('dbo.LinhasDocRascunhos', 'U') IS NOT NULL
    BEGIN
        DELETE LDR
        FROM LinhasDocRascunhos LDR
        INNER JOIN #Docs D
            ON LDR.IdCabecDoc = D.Id;

        PRINT CONCAT('LinhasDocRascunhos eliminado: ', @@ROWCOUNT);
    END;


    /****************************************************************************************
    21. ELIMINAÇÃO DO HISTÓRICO
    ****************************************************************************************/

    DELETE H
    FROM Historico H
    WHERE H.Id IN (
        SELECT Id
        FROM #Historico
    );

    PRINT CONCAT('Historico eliminado: ', @@ROWCOUNT);


    /****************************************************************************************
    22. ELIMINAÇÃO DOS CABEÇALHOS DE VENDA
    ****************************************************************************************/

    DELETE CD
    FROM CabecDoc CD
    WHERE CD.Id IN (
        SELECT Id
        FROM #Docs
    );

    PRINT CONCAT('CabecDoc eliminado: ', @@ROWCOUNT);


    /****************************************************************************************
    23. ELIMINAÇÃO FINAL DOS CABEÇALHOS DE TESOURARIA
    Deve ocorrer depois da eliminação das referências dependentes.
    ****************************************************************************************/

    DELETE CT
    FROM CabecTesouraria CT
    WHERE CT.Id IN (
        SELECT Id
        FROM #CabecTesouraria
    );

    PRINT CONCAT('CabecTesouraria eliminado: ', @@ROWCOUNT);


    /****************************************************************************************
    24. VALIDAÇÃO FINAL
    ****************************************************************************************/

    PRINT '============================================================';
    PRINT 'VALIDAÇÃO FINAL';
    PRINT '============================================================';

    SELECT 'CabecDoc restantes' AS Validacao, COUNT(*) AS Total
    FROM CabecDoc
    WHERE TipoDoc = @TipoDoc
      AND Serie = @Serie
      AND NumDoc BETWEEN @NumDocInicio AND @NumDocFim

    UNION ALL

    SELECT 'Historico restantes', COUNT(*)
    FROM Historico
    WHERE TipoDoc = @TipoDoc
      AND Serie = @Serie
      AND NumDoc BETWEEN @NumDocInicio AND @NumDocFim

    UNION ALL

    SELECT 'LinhasLiq restantes', COUNT(*)
    FROM LinhasLiq
    WHERE
        (
            TipoDocOrig = @TipoDoc
            AND SerieOrig = @Serie
            AND NumDocOrigInt BETWEEN @NumDocInicio AND @NumDocFim
        )
        OR
        (
            TipoDoc = @TipoDoc
            AND Serie = @Serie
            AND NumDoc BETWEEN @NumDocInicio AND @NumDocFim
        )

    UNION ALL

    SELECT 'MovimentosBancos restantes', COUNT(*)
    FROM MovimentosBancos
    WHERE TipoDocOriginal = @TipoDoc
      AND SerieOriginal = @Serie
      AND NumDocOriginal BETWEEN @NumDocInicio AND @NumDocFim

    UNION ALL

    SELECT 'CabecTesouraria restantes', COUNT(*)
    FROM CabecTesouraria
    WHERE IdDocOriginal IN (
        SELECT Id
        FROM #Docs
    )
    OR
    (
        TipoDoc = @TipoDoc
        AND Serie = @Serie
        AND NumDoc BETWEEN @NumDocInicio AND @NumDocFim
    )

    UNION ALL

    SELECT 'LigacaoMaquinasFiscais restantes Estado 0', COUNT(*)
    FROM LigacaoMaquinasFiscais LMF
    INNER JOIN #Docs D
        ON LMF.IdCabecOrig = D.Id
    WHERE LMF.Estado = 0

    UNION ALL

    SELECT 'LigacaoMaquinasFiscais restantes Estado diferente de 0', COUNT(*)
    FROM LigacaoMaquinasFiscais LMF
    INNER JOIN #Docs D
        ON LMF.IdCabecOrig = D.Id
    WHERE ISNULL(LMF.Estado, -1) <> 0;


    /****************************************************************************************
    25. CONFIRMAÇÃO OU ANULAÇÃO DA TRANSAÇÃO
    ****************************************************************************************/

    IF @ExecutarDelete = 1
    BEGIN
        COMMIT TRANSACTION;
        PRINT 'TRANSAÇÃO CONFIRMADA COM COMMIT.';
    END
    ELSE
    BEGIN
        ROLLBACK TRANSACTION;
        PRINT 'TRANSAÇÃO ANULADA COM ROLLBACK. Nenhuma alteração foi gravada.';
    END;

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT '============================================================';
    PRINT 'ERRO DURANTE A EXECUÇÃO';
    PRINT '============================================================';
    PRINT CONCAT('Número do erro: ', ERROR_NUMBER());
    PRINT CONCAT('Linha do erro: ', ERROR_LINE());
    PRINT CONCAT('Mensagem: ', ERROR_MESSAGE());

END CATCH;