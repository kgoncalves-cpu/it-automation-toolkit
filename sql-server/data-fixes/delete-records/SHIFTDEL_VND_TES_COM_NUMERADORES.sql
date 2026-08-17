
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
4. LigacaoMaquinasFiscais usa FK IdCabecOrig e só deve ser eliminada quando Estado = 0.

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
DECLARE @NumDocFim    INT = 476;

DECLARE @ExecutarDelete BIT = 0; -- 0 = validação com ROLLBACK | 1 = eliminação com COMMIT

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
    5A. IDENTIFICAÇÃO DAS SÉRIES AFETADAS
    Os pares TipoDoc/Serie são preservados antes das eliminações para permitir o
    recálculo dos numeradores com base nos documentos que permanecerem na base de dados.
    ****************************************************************************************/

    IF OBJECT_ID('tempdb..#SeriesVendasAfetadas') IS NOT NULL
        DROP TABLE #SeriesVendasAfetadas;

    SELECT DISTINCT
        D.TipoDoc,
        D.Serie
    INTO #SeriesVendasAfetadas
    FROM #Docs D
    WHERE D.TipoDoc IS NOT NULL
      AND D.Serie IS NOT NULL;

    IF OBJECT_ID('tempdb..#SeriesLiqAfetadas') IS NOT NULL
        DROP TABLE #SeriesLiqAfetadas;

    SELECT DISTINCT
        CL.TipoDoc,
        CL.Serie
    INTO #SeriesLiqAfetadas
    FROM #CabLiq CL
    WHERE CL.TipoDoc IS NOT NULL
      AND CL.Serie IS NOT NULL;

    IF OBJECT_ID('tempdb..#SeriesTesAfetadas') IS NOT NULL
        DROP TABLE #SeriesTesAfetadas;

    SELECT DISTINCT
        CT.TipoDoc,
        CT.Serie
    INTO #SeriesTesAfetadas
    FROM #CabecTesouraria CT
    WHERE CT.TipoDoc IS NOT NULL
      AND CT.Serie IS NOT NULL;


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
    - FK: IdCabecOrig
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
    24. ATUALIZAÇÃO DOS NUMERADORES DAS SÉRIES

    Regra PRIMAVERA:
    - Numerador representa o último documento emitido.
    - O novo valor corresponde a MAX(NumDoc) ainda existente para TipoDoc/Serie.
    - Se não existir qualquer documento remanescente, o numerador passa para 0.
    - A atualização ocorre dentro da mesma transação das eliminações.

    Estruturas consideradas neste ambiente:
    - Vendas:          dbo.SeriesVendas / dbo.CabecDoc
    - Contas correntes: dbo.SeriesLiquidacoes / dbo.CabLiq
    - Tesouraria:      dbo.SeriesTesouraria / dbo.CabecTesouraria

    O processo falha e executa ROLLBACK se alguma tabela, coluna ou série afetada
    não existir, impedindo COMMIT com numeradores inconsistentes.
    ****************************************************************************************/

    PRINT '============================================================';
    PRINT 'ATUALIZAÇÃO DOS NUMERADORES DAS SÉRIES';
    PRINT '============================================================';

    /* Validação das estruturas de vendas. */
    IF OBJECT_ID('dbo.SeriesVendas', 'U') IS NULL
        THROW 51001, 'Tabela dbo.SeriesVendas não encontrada.', 1;

    IF COL_LENGTH('dbo.SeriesVendas', 'TipoDoc') IS NULL
       OR COL_LENGTH('dbo.SeriesVendas', 'Serie') IS NULL
       OR COL_LENGTH('dbo.SeriesVendas', 'Numerador') IS NULL
        THROW 51002, 'Estrutura de dbo.SeriesVendas incompatível. Esperado: TipoDoc, Serie e Numerador.', 1;

    /* Validação das estruturas de liquidações apenas quando existirem séries afetadas. */
    IF EXISTS (SELECT 1 FROM #SeriesLiqAfetadas)
    BEGIN
        IF OBJECT_ID('dbo.SeriesLiquidacoes', 'U') IS NULL
            THROW 51003, 'Tabela dbo.SeriesLiquidacoes não encontrada.', 1;

        IF COL_LENGTH('dbo.SeriesLiquidacoes', 'TipoDoc') IS NULL
           OR COL_LENGTH('dbo.SeriesLiquidacoes', 'Serie') IS NULL
           OR COL_LENGTH('dbo.SeriesLiquidacoes', 'Numerador') IS NULL
            THROW 51004, 'Estrutura de dbo.SeriesLiquidacoes incompatível. Esperado: TipoDoc, Serie e Numerador.', 1;
    END;

    /* Validação das estruturas de tesouraria apenas quando existirem séries afetadas. */
    IF EXISTS (SELECT 1 FROM #SeriesTesAfetadas)
    BEGIN
        IF OBJECT_ID('dbo.SeriesTesouraria', 'U') IS NULL
            THROW 51005, 'Tabela dbo.SeriesTesouraria não encontrada.', 1;

        IF COL_LENGTH('dbo.SeriesTesouraria', 'TipoDoc') IS NULL
           OR COL_LENGTH('dbo.SeriesTesouraria', 'Serie') IS NULL
           OR COL_LENGTH('dbo.SeriesTesouraria', 'Numerador') IS NULL
            THROW 51006, 'Estrutura de dbo.SeriesTesouraria incompatível. Esperado: TipoDoc, Serie e Numerador.', 1;
    END;

    /* Garante que todas as séries de vendas afetadas estão parametrizadas. */
    IF EXISTS
    (
        SELECT 1
        FROM #SeriesVendasAfetadas A
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dbo.SeriesVendas SV
            WHERE SV.TipoDoc = A.TipoDoc
              AND SV.Serie = A.Serie
        )
    )
        THROW 51007, 'Existe uma série de vendas afetada sem registo em dbo.SeriesVendas.', 1;

    /* Garante que todas as séries de liquidações afetadas estão parametrizadas. */
    IF EXISTS (SELECT 1 FROM #SeriesLiqAfetadas)
       AND EXISTS
       (
           SELECT 1
           FROM #SeriesLiqAfetadas A
           WHERE NOT EXISTS
           (
               SELECT 1
               FROM dbo.SeriesCCT SL
               WHERE SL.TipoDoc = A.TipoDoc
                 AND SL.Serie = A.Serie
           )
       )
        THROW 51008, 'Existe uma série de liquidações afetada sem registo em dbo.SeriesLiquidacoes.', 1;

    /* Garante que todas as séries de tesouraria afetadas estão parametrizadas. */
    IF EXISTS (SELECT 1 FROM #SeriesTesAfetadas)
       AND EXISTS
       (
           SELECT 1
           FROM #SeriesTesAfetadas A
           WHERE NOT EXISTS
           (
               SELECT 1
               FROM dbo.SeriesTesouraria ST
               WHERE ST.TipoDoc = A.TipoDoc
                 AND ST.Serie = A.Serie
           )
       )
        THROW 51009, 'Existe uma série de tesouraria afetada sem registo em dbo.SeriesTesouraria.', 1;

    PRINT 'NUMERADORES DE VENDAS: VALORES ANTERIORES E CALCULADOS';

    SELECT
        SV.TipoDoc,
        SV.Serie,
        SV.Numerador AS NumeradorAnterior,
        ISNULL(MAX(CD.NumDoc), 0) AS NumeradorCalculado
    FROM dbo.SeriesVendas SV
    INNER JOIN #SeriesVendasAfetadas A
        ON A.TipoDoc = SV.TipoDoc
       AND A.Serie = SV.Serie
    LEFT JOIN dbo.CabecDoc CD
        ON CD.TipoDoc = SV.TipoDoc
       AND CD.Serie = SV.Serie
    GROUP BY
        SV.TipoDoc,
        SV.Serie,
        SV.Numerador;

    UPDATE SV
       SET SV.Numerador = ISNULL(X.UltimoNumDoc, 0)
    FROM dbo.SeriesVendas SV
    INNER JOIN #SeriesVendasAfetadas A
        ON A.TipoDoc = SV.TipoDoc
       AND A.Serie = SV.Serie
    OUTER APPLY
    (
        SELECT MAX(CD.NumDoc) AS UltimoNumDoc
        FROM dbo.CabecDoc CD
        WHERE CD.TipoDoc = SV.TipoDoc
          AND CD.Serie = SV.Serie
    ) X;

    PRINT CONCAT('SeriesVendas atualizadas: ', @@ROWCOUNT);

    IF EXISTS (SELECT 1 FROM #SeriesLiqAfetadas)
    BEGIN
        PRINT 'NUMERADORES DE LIQUIDAÇÕES: VALORES ANTERIORES E CALCULADOS';

        SELECT
            SL.TipoDoc,
            SL.Serie,
            SL.Numerador AS NumeradorAnterior,
            ISNULL(MAX(CL.NumDoc), 0) AS NumeradorCalculado
        FROM dbo.SeriesCCT SL
        INNER JOIN #SeriesLiqAfetadas A
            ON A.TipoDoc = SL.TipoDoc
           AND A.Serie = SL.Serie
        LEFT JOIN dbo.CabLiq CL
            ON CL.TipoDoc = SL.TipoDoc
           AND CL.Serie = SL.Serie
        GROUP BY
            SL.TipoDoc,
            SL.Serie,
            SL.Numerador;

        UPDATE SL
           SET SL.Numerador = ISNULL(X.UltimoNumDoc, 0)
        FROM dbo.SeriesCCT SL
        INNER JOIN #SeriesLiqAfetadas A
            ON A.TipoDoc = SL.TipoDoc
           AND A.Serie = SL.Serie
        OUTER APPLY
        (
            SELECT MAX(CL.NumDoc) AS UltimoNumDoc
            FROM dbo.CabLiq CL
            WHERE CL.TipoDoc = SL.TipoDoc
              AND CL.Serie = SL.Serie
        ) X;

        PRINT CONCAT('SeriesLiquidacoes atualizadas: ', @@ROWCOUNT);
    END;

    IF EXISTS (SELECT 1 FROM #SeriesTesAfetadas)
    BEGIN
        PRINT 'NUMERADORES DE TESOURARIA: VALORES ANTERIORES E CALCULADOS';

        SELECT
            ST.TipoDoc,
            ST.Serie,
            ST.Numerador AS NumeradorAnterior,
            ISNULL(MAX(CT.NumDoc), 0) AS NumeradorCalculado
        FROM dbo.SeriesTesouraria ST
        INNER JOIN #SeriesTesAfetadas A
            ON A.TipoDoc = ST.TipoDoc
           AND A.Serie = ST.Serie
        LEFT JOIN dbo.CabecTesouraria CT
            ON CT.TipoDoc = ST.TipoDoc
           AND CT.Serie = ST.Serie
        GROUP BY
            ST.TipoDoc,
            ST.Serie,
            ST.Numerador;

        UPDATE ST
           SET ST.Numerador = ISNULL(X.UltimoNumDoc, 0)
        FROM dbo.SeriesTesouraria ST
        INNER JOIN #SeriesTesAfetadas A
            ON A.TipoDoc = ST.TipoDoc
           AND A.Serie = ST.Serie
        OUTER APPLY
        (
            SELECT MAX(CT.NumDoc) AS UltimoNumDoc
            FROM dbo.CabecTesouraria CT
            WHERE CT.TipoDoc = ST.TipoDoc
              AND CT.Serie = ST.Serie
        ) X;

        PRINT CONCAT('SeriesTesouraria atualizadas: ', @@ROWCOUNT);
    END;

    /****************************************************************************************
    25. VALIDAÇÃO FINAL DOS NUMERADORES
    ****************************************************************************************/

    PRINT '============================================================';
    PRINT 'VALIDAÇÃO FINAL DOS NUMERADORES';
    PRINT '============================================================';

    SELECT
        'Vendas' AS Modulo,
        SV.TipoDoc,
        SV.Serie,
        SV.Numerador,
        ISNULL(MAX(CD.NumDoc), 0) AS MaximoDocumento,
        CASE
            WHEN SV.Numerador = ISNULL(MAX(CD.NumDoc), 0)
                THEN 'CORRETO'
            ELSE 'INCONSISTENTE'
        END AS Estado
    FROM dbo.SeriesVendas SV
    INNER JOIN #SeriesVendasAfetadas A
        ON A.TipoDoc = SV.TipoDoc
       AND A.Serie = SV.Serie
    LEFT JOIN dbo.CabecDoc CD
        ON CD.TipoDoc = SV.TipoDoc
       AND CD.Serie = SV.Serie
    GROUP BY
        SV.TipoDoc,
        SV.Serie,
        SV.Numerador;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.SeriesVendas SV
        INNER JOIN #SeriesVendasAfetadas A
            ON A.TipoDoc = SV.TipoDoc
           AND A.Serie = SV.Serie
        OUTER APPLY
        (
            SELECT ISNULL(MAX(CD.NumDoc), 0) AS UltimoNumDoc
            FROM dbo.CabecDoc CD
            WHERE CD.TipoDoc = SV.TipoDoc
              AND CD.Serie = SV.Serie
        ) X
        WHERE SV.Numerador <> X.UltimoNumDoc
    )
        THROW 51010, 'Validação dos numeradores de vendas falhou.', 1;

    IF EXISTS (SELECT 1 FROM #SeriesLiqAfetadas)
       AND EXISTS
       (
           SELECT 1
           FROM dbo.SeriesCCT SL
           INNER JOIN #SeriesLiqAfetadas A
               ON A.TipoDoc = SL.TipoDoc
              AND A.Serie = SL.Serie
           OUTER APPLY
           (
               SELECT ISNULL(MAX(CL.NumDoc), 0) AS UltimoNumDoc
               FROM dbo.CabLiq CL
               WHERE CL.TipoDoc = SL.TipoDoc
                 AND CL.Serie = SL.Serie
           ) X
           WHERE SL.Numerador <> X.UltimoNumDoc
       )
        THROW 51011, 'Validação dos numeradores de liquidações falhou.', 1;

    IF EXISTS (SELECT 1 FROM #SeriesTesAfetadas)
       AND EXISTS
       (
           SELECT 1
           FROM dbo.SeriesTesouraria ST
           INNER JOIN #SeriesTesAfetadas A
               ON A.TipoDoc = ST.TipoDoc
              AND A.Serie = ST.Serie
           OUTER APPLY
           (
               SELECT ISNULL(MAX(CT.NumDoc), 0) AS UltimoNumDoc
               FROM dbo.CabecTesouraria CT
               WHERE CT.TipoDoc = ST.TipoDoc
                 AND CT.Serie = ST.Serie
           ) X
           WHERE ST.Numerador <> X.UltimoNumDoc
       )
        THROW 51012, 'Validação dos numeradores de tesouraria falhou.', 1;


    /****************************************************************************************
    26. VALIDAÇÃO FINAL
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
    27. CONFIRMAÇÃO OU ANULAÇÃO DA TRANSAÇÃO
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