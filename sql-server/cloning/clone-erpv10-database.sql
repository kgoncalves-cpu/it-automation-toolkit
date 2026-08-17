USE [PRISWA]
GO

INSERT INTO [dbo].[Familias]
           ([Familia]
           ,[Descricao]
           ,[DataUltimaActualizacao]
           ,[Etiqueta]
           ,[TipoDim1]
           ,[TipoDim2]
           ,[TipoDim3]
           ,[Dim1]
           ,[Dim2]
           ,[Dim3]
           ,[PermiteDevolucao]
           ,[NaturezaAnalitica]
           ,[UtilizadoCCOP]
           ,[IdPastaCCOP]
           ,[GrupoCenariosCompras]
           ,[VUS_TipoSincronizacao]
           ,[VUS_Codigo])
SELECT
            [Familia]
           ,[Descricao]
           ,[DataUltimaActualizacao]
           ,[Etiqueta]
           ,[TipoDim1]
           ,[TipoDim2]
           ,[TipoDim3]
           ,[Dim1]
           ,[Dim2]
           ,[Dim3]
           ,[PermiteDevolucao]
           ,[NaturezaAnalitica]
           ,[UtilizadoCCOP]
           ,[IdPastaCCOP]
           ,[GrupoCenariosCompras]
           ,[VUS_TipoSincronizacao]
           ,[VUS_Codigo]
        FROM PRISERW..FAMILIAS



INSERT INTO [dbo].[SubFamilias]
           ([Familia]
           ,[SubFamilia]
           ,[Descricao]
           ,[DataUltimaActualizacao]
           ,[Ordem]
           ,[PermiteDevolucao]
           ,[VUS_Codigo])
    SELECT 
    [Familia]
           ,[SubFamilia]
           ,[Descricao]
           ,[DataUltimaActualizacao]
           ,[Ordem]
           ,[PermiteDevolucao]
           ,[VUS_Codigo]
           FROM PRISERW..SubFamilias




INSERT INTO [dbo].[Artigo]
           ([Artigo]
           ,[Descricao]
           ,[CodBarras]
           ,[UnidadeVenda]
           ,[UnidadeBase]
           ,[Iva]
           ,[Desconto]
           ,[Fornecedor]
           ,[STKMinimo]
           ,[STKMaximo]
           ,[STKReposicao]
           ,[STKActual]
           ,[PCMedio]
           ,[PCUltimo]
           ,[MovStock]
           ,[DataUltEntrada]
           ,[DataUltSaida]
           ,[Familia]
           ,[ArtSubstituto]
           ,[ArtAssociado]
           ,[ArmazemSugestao]
           ,[TipoArtigo]
           ,[TipoComponente]
           ,[NecessarioRecalcPCM]
           ,[PCPadrao]
           ,[SugestaoPrComposto]
           ,[UltDescontoComercialCompra]
           ,[UltDespesaAdicionalCompra]
           ,[PrazoEntrega]
           ,[QtdEconomica]
           ,[FormulaVendas]
           ,[UltimoFornecedor]
           ,[SubFamilia]
           ,[UltimoTipoDoc]
           ,[UltimoNumDoc]
           ,[Peso]
           ,[Volume]
           ,[Marca]
           ,[Garantia]
           ,[ArtigoAnulado]
           ,[TratamentoSeries]
           ,[TratamentoLotes]
           ,[LoteFormulaEntradas]
           ,[LoteEntradas]
           ,[LoteFormulaSaidas]
           ,[LoteSaidas]
           ,[FormulaCompras]
           ,[UltimoNumSerie]
           ,[UltimoLote]
           ,[IntrastatPautal]
           ,[IntrastatPeso]
           ,[DataUltimaActualizacao]
           ,[TestaNumSerie]
           ,[SujeitoRetencao]
           ,[Observacoes]
           ,[TipoDim1]
           ,[TipoDim2]
           ,[TipoDim3]
           ,[Dim1]
           ,[Dim2]
           ,[Dim3]
           ,[DimLote]
           ,[TratamentoDim]
           ,[Etiqueta]
           ,[OperacaoTesouraria]
           ,[EntidadeOPTesouraria]
           ,[Modelo]
           ,[UnidadeCompra]
           ,[UnidadeEntrada]
           ,[UnidadeSaida]
           ,[UltimaSerieDoc]
           ,[DeduzIvaNoImo]
           ,[PermiteDevolucao]
           ,[TipoEntidadeOpTesouraria]
           ,[Imposto]
           ,[TipoDocOpTesouraria]
           ,[UtilizadoCCOP]
           ,[Pesar]
           ,[IdGDOC]
           ,[SujeitoProRata]
           ,[PercIvaDedutivel]
           ,[SujeitoEcotaxa]
           ,[Ecovalor]
           ,[AfectaPCM]
           ,[LocalizacaoSugestao]
           ,[ArtigoPai]
           ,[OrdemDim]
           ,[RubDim1]
           ,[RubDim2]
           ,[RubDim3]
           ,[IDTipoOrigemGPR]
           ,[FabCompAutoGPR]
           ,[CalcNecessidadesGPR]
           ,[QtReservadaGPR]
           ,[QtReceberGPR]
           ,[IDTipoProducaoGPR]
           ,[DesperdicioGPR]
           ,[UtilizadoGPR]
           ,[PercIncidenciaIVA]
           ,[NaturezaAnalitica]
           ,[IdClassificacao]
           ,[FormulaGPR]
           ,[SequenciaGPR]
           ,[CDU_CampoVar1]
           ,[CDU_CampoVar2]
           ,[CDU_CampoVar3]
           ,[DesactivadoGPR]
           ,[DataDesactivacaoGPR]
           ,[SujeitoIEC]
           ,[CategoriaIEC]
           ,[CodigoTaric]
           ,[EmbalagemIEC]
           ,[CapacidadeEmbIEC]
           ,[UnidadeTaric]
           ,[FactConvIEC]
           ,[ValorIEC]
           ,[TaxaAlcool]
           ,[UtilManutencao]
           ,[PesoLiquido]
           ,[GestaoSingular]
           ,[Selo]
           ,[CodigoBebidaEspirituosa]
           ,[CodigoEstampilha]
           ,[FactorUnidadeSup]
           ,[GrupoCenariosCompras]
           ,[IsentoPagDireitos]
           ,[CodigoPautal]
           ,[ControlaTransformacaoValor]
           ,[CodigoCPV]
           ,[IsentoIEC]
           ,[CodigoIsentoIEC]
           ,[TipoCusteio]
           ,[IdTransferencia]
           ,[DataTransferencia]
           ,[DataCustoPadrao]
           ,[CodigoAdicionalAltIEC]
           ,[SujeitoRetencaoArtigo]
           ,[RetencaoArtigoValor]
           ,[RetencaoArtigoTipoValor]
           ,[eGAR_LER]
           ,[eGAR_Grupo]
           ,[NumeroONU]
           ,[GrupoEmbalagem]
           ,[ClasseArtigoTaxFree]
           ,[LastIndexDate]
           ,[GrauPlato]
           ,[CalcNessidadesMultiploCompra]
           ,[Imovel]
           ,[VUS_TipoSincronizacao]
           ,[VUS_Codigo]
           ,[VUS_IncluirDesc])
     
    SELECT  [Artigo]
           ,[Descricao]
           ,[CodBarras]
           ,[UnidadeVenda]
           ,[UnidadeBase]
           ,[Iva]
           ,[Desconto]
           ,[Fornecedor]
           ,[STKMinimo]
           ,[STKMaximo]
           ,[STKReposicao]
           ,[STKActual]
           ,[PCMedio]
           ,[PCUltimo]
           ,[MovStock]
           ,[DataUltEntrada]
           ,[DataUltSaida]
           ,[Familia]
           ,[ArtSubstituto]
           ,[ArtAssociado]
           ,[ArmazemSugestao]
           ,[TipoArtigo]
           ,[TipoComponente]
           ,[NecessarioRecalcPCM]
           ,[PCPadrao]
           ,[SugestaoPrComposto]
           ,[UltDescontoComercialCompra]
           ,[UltDespesaAdicionalCompra]
           ,[PrazoEntrega]
           ,[QtdEconomica]
           ,[FormulaVendas]
           ,[UltimoFornecedor]
           ,[SubFamilia]
           ,[UltimoTipoDoc]
           ,[UltimoNumDoc]
           ,[Peso]
           ,[Volume]
           ,[Marca]
           ,[Garantia]
           ,[ArtigoAnulado]
           ,[TratamentoSeries]
           ,[TratamentoLotes]
           ,[LoteFormulaEntradas]
           ,[LoteEntradas]
           ,[LoteFormulaSaidas]
           ,[LoteSaidas]
           ,[FormulaCompras]
           ,[UltimoNumSerie]
           ,[UltimoLote]
           ,[IntrastatPautal]
           ,[IntrastatPeso]
           ,[DataUltimaActualizacao]
           ,[TestaNumSerie]
           ,[SujeitoRetencao]
           ,[Observacoes]
           ,[TipoDim1]
           ,[TipoDim2]
           ,[TipoDim3]
           ,[Dim1]
           ,[Dim2]
           ,[Dim3]
           ,[DimLote]
           ,[TratamentoDim]
           ,[Etiqueta]
           ,[OperacaoTesouraria]
           ,[EntidadeOPTesouraria]
           ,[Modelo]
           ,[UnidadeCompra]
           ,[UnidadeEntrada]
           ,[UnidadeSaida]
           ,[UltimaSerieDoc]
           ,[DeduzIvaNoImo]
           ,[PermiteDevolucao]
           ,[TipoEntidadeOpTesouraria]
           ,[Imposto]
           ,[TipoDocOpTesouraria]
           ,[UtilizadoCCOP]
           ,[Pesar]
           ,[IdGDOC]
           ,[SujeitoProRata]
           ,[PercIvaDedutivel]
           ,[SujeitoEcotaxa]
           ,[Ecovalor]
           ,[AfectaPCM]
           ,[LocalizacaoSugestao]
           ,[ArtigoPai]
           ,[OrdemDim]
           ,[RubDim1]
           ,[RubDim2]
           ,[RubDim3]
           ,[IDTipoOrigemGPR]
           ,[FabCompAutoGPR]
           ,[CalcNecessidadesGPR]
           ,[QtReservadaGPR]
           ,[QtReceberGPR]
           ,[IDTipoProducaoGPR]
           ,[DesperdicioGPR]
           ,[UtilizadoGPR]
           ,[PercIncidenciaIVA]
           ,[NaturezaAnalitica]
           ,[IdClassificacao]
           ,[FormulaGPR]
           ,[SequenciaGPR]
           ,[CDU_CampoVar1]
           ,[CDU_CampoVar2]
           ,[CDU_CampoVar3]
           ,[DesactivadoGPR]
           ,[DataDesactivacaoGPR]
           ,[SujeitoIEC]
           ,[CategoriaIEC]
           ,[CodigoTaric]
           ,[EmbalagemIEC]
           ,[CapacidadeEmbIEC]
           ,[UnidadeTaric]
           ,[FactConvIEC]
           ,[ValorIEC]
           ,[TaxaAlcool]
           ,[UtilManutencao]
           ,[PesoLiquido]
           ,[GestaoSingular]
           ,[Selo]
           ,[CodigoBebidaEspirituosa]
           ,[CodigoEstampilha]
           ,[FactorUnidadeSup]
           ,[GrupoCenariosCompras]
           ,[IsentoPagDireitos]
           ,[CodigoPautal]
           ,[ControlaTransformacaoValor]
           ,[CodigoCPV]
           ,[IsentoIEC]
           ,[CodigoIsentoIEC]
           ,[TipoCusteio]
           ,[IdTransferencia]
           ,[DataTransferencia]
           ,[DataCustoPadrao]
           ,[CodigoAdicionalAltIEC]
           ,[SujeitoRetencaoArtigo]
           ,[RetencaoArtigoValor]
           ,[RetencaoArtigoTipoValor]
           ,[eGAR_LER]
           ,[eGAR_Grupo]
           ,[NumeroONU]
           ,[GrupoEmbalagem]
           ,[ClasseArtigoTaxFree]
           ,[LastIndexDate]
           ,[GrauPlato]
           ,[CalcNessidadesMultiploCompra]
           ,[Imovel]
           ,[VUS_TipoSincronizacao]
           ,[VUS_Codigo]
           ,[VUS_IncluirDesc]
           FROM PRISERW..Artigo
GO
 

DECLARE @Columns NVARCHAR(MAX);

-- 1. Monta a lista de colunas ignorando tipos 'timestamp' ou 'rowversion'
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..DOCUMENTOSBANCOS')
  AND system_type_id <> 189; -- 189 é o ID do tipo timestamp/rowversion

-- 2. Constrói e executa o comando SQL dinamicamente
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..DOCUMENTOSBANCOS (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..DocumentosBancos 
WHERE MOVIM NOT IN (SELECT MOVIM FROM PRISWA..DocumentosBancos)';

EXEC sp_executesql @SQL;


-- PAISES
DECLARE @Columns NVARCHAR(MAX);
-- 1. Monta a lista de colunas ignorando tipos 'timestamp' ou 'rowversion'
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..PAISES')
  AND system_type_id <> 189; -- 189 é o ID do tipo timestamp/rowversion
-- 2. Constrói e executa o comando SQL dinamicamente
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..PAISES (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..PAISES 
WHERE PAIS NOT IN (SELECT PAIS FROM PRISWA..PAISES)';
EXEC sp_executesql @SQL;

--CONDPAG
DECLARE @Columns NVARCHAR(MAX);
-- 1. Monta a lista de colunas ignorando tipos 'timestamp' ou 'rowversion'
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..CONDPAG')
  AND system_type_id <> 189; -- 189 é o ID do tipo timestamp/rowversion
-- 2. Constrói e executa o comando SQL dinamicamente
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..CONDPAG (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..CONDPAG 
WHERE CONDPAG NOT IN (SELECT CONDPAG FROM PRISWA..CONDPAG)';
EXEC sp_executesql @SQL;


--CLIENTES
DECLARE @Columns NVARCHAR(MAX);
-- 1. Monta a lista de colunas ignorando tipos 'timestamp' ou 'rowversion'
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..CLIENTES')
  AND system_type_id <> 189; -- 189 é o ID do tipo timestamp/rowversion
-- 2. Constrói e executa o comando SQL dinamicamente
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..CLIENTES (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..CLIENTES 
WHERE CLIENTE NOT IN (SELECT CLIENTE FROM PRISWA..CLIENTES)';
EXEC sp_executesql @SQL;

--DOCUMENTOSVENDA
DECLARE @Columns NVARCHAR(MAX);
-- 1. Monta a lista de colunas ignorando tipos 'timestamp' ou 'rowversion'
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..DOCUMENTOSVENDA')
  AND system_type_id <> 189; -- 189 é o ID do tipo timestamp/rowversion
-- 2. Constrói e executa o comando SQL dinamicamente
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..DOCUMENTOSVENDA (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..DOCUMENTOSVENDA 
WHERE DOCUMENTO NOT IN (SELECT DOCUMENTO FROM PRISWA..DOCUMENTOSVENDA)';
EXEC sp_executesql @SQL;

--SERIESVENDAS
DECLARE @Columns NVARCHAR(MAX);
-- 1. Monta a lista de colunas ignorando tipos 'timestamp' ou 'rowversion'
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..SERIESVENDAS')
  AND system_type_id <> 189; -- 189 é o ID do tipo timestamp/rowversion
-- 2. Constrói e executa o comando SQL dinamicamente
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..SERIESVENDAS (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..SERIESVENDAS 
WHERE CONCAT(SERIE,TIPODOC) NOT IN (SELECT CONCAT(SERIE,TIPODOC) FROM PRISWA..SERIESVENDAS)';
EXEC sp_executesql @SQL;

--CABECDOC
DECLARE @Columns NVARCHAR(MAX);

-- 1. Monta a lista filtrando: 
--    - Apenas colunas que existem no DESTINO (PRISWA)
--    - QUE TAMBÉM existam na ORIGEM (PRISERW) -> usando COL_LENGTH
--    - Que NÃO sejam timestamp (189)
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..CABECDOC')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..CABECDOC', name) IS NOT NULL; -- Filtra o que não existe na origem

-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..CABECDOC (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..CABECDOC 
WHERE ID NOT IN (SELECT ID FROM PRISWA..CABECDOC) 
  AND ID IS NOT NULL'; -- Segurança extra para o NOT IN

EXEC sp_executesql @SQL;

PRINT 'Colunas copiadas: ' + @Columns;


--MOTIVOSESTORNO
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..MotivosEstorno')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..MotivosEstorno', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..MotivosEstorno (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..MotivosEstorno 
WHERE MOTIVO NOT IN (SELECT MOTIVO FROM PRISWA..MotivosEstorno) 
  AND MOTIVO IS NOT NULL'; -- Segurança extra para o NOT IN
EXEC sp_executesql @SQL;




--CABECDOCSTAUS
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..CABECDOCSTATUS')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..CABECDOCSTATUS', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..CABECDOCSTATUS (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..CABECDOCSTATUS 
WHERE IDCABECDOC NOT IN (SELECT IDCABECDOC FROM PRISWA..CABECDOCSTATUS) 
  AND IDCABECDOC IS NOT NULL'; -- Segurança extra para o NOT IN
EXEC sp_executesql @SQL;


--CABECDOCTAXFREE
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..CABECDOCTAXFREE')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..CABECDOCTAXFREE', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..CABECDOCTAXFREE (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..CABECDOCTAXFREE 
WHERE IDCABECDOC NOT IN (SELECT IDCABECDOC FROM PRISWA..CABECDOCTAXFREE) 
  AND IDCABECDOC IS NOT NULL'; -- Segurança extra para o NOT IN
EXEC sp_executesql @SQL;

--IVA
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..IVA')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..IVA', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..IVA (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..IVA 
WHERE IVA NOT IN (SELECT IVA FROM PRISWA..IVA) 
  AND IVA IS NOT NULL'; -- Segurança extra para o NOT IN
EXEC sp_executesql @SQL;

--RESUMOIVA
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..RESUMOIVA')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..RESUMOIVA', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..RESUMOIVA (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..RESUMOIVA 
WHERE ID NOT IN (SELECT ID FROM PRISWA..RESUMOIVA) 
  AND ID IS NOT NULL'; -- Segurança extra para o NOT IN
EXEC sp_executesql @SQL;


--LINHASDOC
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..LINHASDOC')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..LINHASDOC', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..LINHASDOC (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..LINHASDOC 
WHERE ID NOT IN (SELECT ID FROM PRISWA..LINHASDOC) 
  AND ID IS NOT NULL'; -- Segurança extra para o NOT IN
EXEC sp_executesql @SQL;




--LINHASDOCSTATUS
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..LINHASDOCSTATUS')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..LINHASDOCSTATUS', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..LINHASDOCSTATUS (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..LINHASDOCSTATUS 
WHERE IDLINHASDOC NOT IN (SELECT IDLINHASDOC FROM PRISWA..LINHASDOCSTATUS) 
  AND IDLINHASDOC IS NOT NULL'; -- Segurança extra para o NOT IN
EXEC sp_executesql @SQL;


--HISTORICO
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..HISTORICO')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..HISTORICO', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..HISTORICO (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..HISTORICO 
WHERE ID NOT IN (SELECT ID FROM PRISWA..HISTORICO) 
  AND ID IS NOT NULL'; -- Segurança extra para o NOT IN
EXEC sp_executesql @SQL;


--PENDENTES
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..PENDENTES')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..PENDENTES', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..PENDENTES (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..PENDENTES 
WHERE IDHISTORICO NOT IN (SELECT IDHISTORICO FROM PRISWA..PENDENTES) 
  AND IDHISTORICO IS NOT NULL'; -- Segurança extra para o NOT IN
EXEC sp_executesql @SQL;


--DOCUMENTOSCCT
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..DOCUMENTOSCCT')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..DOCUMENTOSCCT', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..DOCUMENTOSCCT (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..DOCUMENTOSCCT 
WHERE DOCUMENTO NOT IN (SELECT DOCUMENTO FROM PRISWA..DOCUMENTOSCCT) 
'; 
EXEC sp_executesql @SQL;

--SERIESCCT
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..SERIESCCT')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..SERIESCCT', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..SERIESCCT (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..SERIESCCT 
WHERE CONCAT(SERIE,TIPODOC) NOT IN (SELECT CONCAT(SERIE,TIPODOC) FROM PRISWA..SERIESCCT) 
'; 
EXEC sp_executesql @SQL;


--BancO
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..Bancos')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..Bancos', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..Bancos (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..Bancos 
WHERE banco NOT IN (SELECT banco FROM PRISWA..Bancos) 
  '; 
EXEC sp_executesql @SQL;


--ContasBancarias
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..ContasBancarias')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..ContasBancarias', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..ContasBancarias (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..ContasBancarias 
WHERE CONTA NOT IN (SELECT CONTA FROM PRISWA..ContasBancarias) 
  '; 
EXEC sp_executesql @SQL;

--CABLIQ
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..CABLIQ')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..CABLIQ', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..CABLIQ (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..CABLIQ 
WHERE ID NOT IN (SELECT ID FROM PRISWA..CABLIQ) 
  AND ID IS NOT NULL'; -- Segurança extra para o NOT IN
EXEC sp_executesql @SQL;


--linhasliq
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..LINHASLIQ')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..LINHASLIQ', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..LINHASLIQ (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..LINHASLIQ 
WHERE ID NOT IN (SELECT ID FROM PRISWA..LINHASLIQ) 
  AND ID IS NOT NULL'; -- Segurança extra para o NOT IN
EXEC sp_executesql @SQL;


--MOVIMENTOSBANCOS
DECLARE @Columns NVARCHAR(MAX);
SELECT @Columns = COALESCE(@Columns + ', ', '') + QUOTENAME(name)
FROM PRISWA.sys.columns 
WHERE object_id = OBJECT_ID('PRISWA..MOVIMENTOSBANCOS')
  AND system_type_id <> 189
  AND COL_LENGTH('PRISERW..MOVIMENTOSBANCOS', name) IS NOT NULL; -- Filtra o que não existe na origem
-- 2. Constrói e executa o comando
DECLARE @SQL NVARCHAR(MAX) = '
INSERT INTO PRISWA..MOVIMENTOSBANCOS (' + @Columns + ')
SELECT ' + @Columns + ' 
FROM PRISERW..MOVIMENTOSBANCOS 
WHERE ID NOT IN (SELECT ID FROM PRISWA..MOVIMENTOSBANCOS) 
  AND ID IS NOT NULL'; -- Segurança extra para o NOT IN
EXEC sp_executesql @SQL;


