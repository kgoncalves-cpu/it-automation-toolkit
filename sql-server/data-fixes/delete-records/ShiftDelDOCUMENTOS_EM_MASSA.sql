-- Defina o intervalo de documentos que deseja eliminar
DECLARE @NumDocInicio INT = 10;
DECLARE @NumDocFim    INT = 15;

-- Primeiro elimine os status das linhas
DELETE lds
FROM LinhasDocStatus lds
INNER JOIN LinhasDoc ld 
    ON lds.idLinhasDoc = ld.Id
INNER JOIN CabecDoc cd 
    ON ld.idCabecDoc = cd.Id
WHERE cd.TipoDoc = 'FA'
  AND cd.Serie   = 'A'
  AND cd.NumDoc BETWEEN @NumDocInicio AND @NumDocFim;

-- Depois elimine os registos relacionados ao cabeçalho
DELETE FROM CabecDocStatus
WHERE IdCabecDoc IN (
    SELECT Id
    FROM CabecDoc
    WHERE TipoDoc = 'FA'
      AND Serie   = 'A'
      AND NumDoc BETWEEN @NumDocInicio AND @NumDocFim
);

DELETE FROM CabecDocExtended
WHERE IdCabecDoc IN (
    SELECT Id
    FROM CabecDoc
    WHERE TipoDoc = 'FA'
      AND Serie   = 'A'
      AND NumDoc BETWEEN @NumDocInicio AND @NumDocFim
);

DELETE FROM CabecDocTaxFree
WHERE IdCabecDoc IN (
    SELECT Id
    FROM CabecDoc
    WHERE TipoDoc = 'FA'
      AND Serie   = 'A'
      AND NumDoc BETWEEN @NumDocInicio AND @NumDocFim
);

DELETE FROM CabecDocRascunhos
WHERE TipoDoc = 'FA'
  AND Serie   = 'A'
  AND NumDoc BETWEEN @NumDocInicio AND @NumDocFim;
/*
DELETE FROM TDU_BC_ImportadorXml
WHERE TipoDoc = 'FA'
  AND Serie   = 'A'
  AND NumDoc BETWEEN @NumDocInicio AND @NumDocFim;
  */
DELETE FROM LigacaoMaquinasFiscais
WHERE NumDoc BETWEEN @NumDocInicio AND @NumDocFim;

-- Elimine as linhas
DELETE FROM LinhasDoc
WHERE IdCabecDoc IN (
    SELECT Id
    FROM CabecDoc
    WHERE TipoDoc = 'FA'
      AND Serie   = 'A'
      AND NumDoc BETWEEN @NumDocInicio AND @NumDocFim
);

-- Elimine histórico
DELETE FROM Historico
WHERE TipoDoc = 'FA'
  AND Serie   = 'A'
  AND NumDoc BETWEEN @NumDocInicio AND @NumDocFim;

-- Finalmente elimine os cabeçalhos
DELETE FROM CabecDoc
WHERE TipoDoc = 'FA'
  AND Serie   = 'A'
  AND NumDoc BETWEEN @NumDocInicio AND @NumDocFim;