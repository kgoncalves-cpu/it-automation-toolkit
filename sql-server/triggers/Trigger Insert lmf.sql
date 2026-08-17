CREATE TRIGGER trg_CabecDoc_Insert_LigacaoMaquinasFiscais

ON dbo.CabecDoc

AFTER INSERT

AS

BEGIN

    SET NOCOUNT ON;
 
    INSERT INTO LigacaoMaquinasFiscais

          ([IdCabecOrig], [ModuloOrigem], [NumDoc], [IdSerie], [Estado], [Resposta])

    SELECT  

             C.ID,

             'V' AS ModuloOrigem,

             C.NumDoc,

             NULL AS IdSerie,

             0 AS Estado,

             NULL AS Resposta

    FROM 

             inserted C

             INNER JOIN DocumentosVenda D ON D.Documento = C.TipoDoc

    WHERE

             CONVERT(date, C.[Data], 103) >= '2025-01-01'

             AND C.ID NOT IN (

                 SELECT IdCabecOrig 

                 FROM LigacaoMaquinasFiscais 

                 WHERE ModuloOrigem = 'V'

             )

             AND (D.TipoDocumento = 4 OR (D.TipoDocumento = 3 AND D.BensCirculacao = 1));

END;

GO
 