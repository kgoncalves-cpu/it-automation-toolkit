-- MIGRAÇÃO --

--SELECT * FROM [PRIMED15_RECUP]..PAISES WHERE PAIS NOT IN (SELECT PAIS FROM [PRIMED23]..PAISES)
INSERT INTO [PRIMED23]..Paises(
	[Pais]
    ,[Descricao]
    ,[IntrastatPais]
    ,[Idioma]
    ,[DataUltimaActualizacao]
    ,[SiglaIVA]
    ,[SiglaDeclIntracom]
    ,[SiglaTributacao]
    ,[Codigo]
    ,[Zona]
    ,[ISOA2]
    ,[ISOA3]
    ,[ISON]
    ,[Comunidade])
SELECT [Pais]
      ,[Descricao]
      ,[IntrastatPais]
      ,[Idioma]
      ,[DataUltimaActualizacao]
      ,[SiglaIVA]
      ,[SiglaDeclIntracom]
      ,[SiglaTributacao]
      ,[Codigo]
      ,[Zona]
      ,[ISOA2]
      ,[ISOA3]
      ,[ISON]
      ,[Comunidade]
  FROM [PRIMED15_RECUP].[dbo].[Paises]
  WHERE Pais NOT IN (SELECT Pais From [PRIMED23]..Paises)

--SELECT * FROM [PRIMED23]..GruposContas
--00
	-- grupos de contas
		insert into [PRIMED23]..GruposContas
		([Grupo]
		  ,[Descricao]
		  ,[Resultados]
		  ,[MedioPrazo]
		  ,[LongoPrazo]
		  ,[NaoAgrupaMovimentos]
		  ,[NaturezaEsperada]
		  ,[DataCriacao]
		  ,[Ano]
		  )
	SELECT  [Grupo]
		  ,[Descricao]
		  ,[Resultados]
		  ,[MedioPrazo]
		  ,[LongoPrazo]
		  ,[NaoAgrupaMovimentos]
		  ,[NaturezaEsperada]
		  ,[DataCriacao]
		  ,[Ano]
	  FROM [PRIMED15_RECUP].[dbo].[GruposContas]
	  where concat(Grupo, ano) not in  (select concat(grupo,ano) from [PRIMED15_RECUP]..GruposContas)

	-- execrcicios
--SELECT * FROM [[PRIMED23]]..[ExerciciosCBL]	
INSERT INTO [PRIMED23]..[ExerciciosCBL]
           ([Ano]
           ,[MesContab]
           ,[DiaContab]
           ,[CTBAnalitica]
           ,[CTBCustos]
           ,[CTBFuncoes]
           ,[CTBFluxos]
           ,[TrataTransIntrac]
           ,[TrataPedidosIVA]
           ,[PrefDespesas]
           ,[PrefReceitas]
           ,[CapitDespesas]
           ,[CapitReceitas]
           ,[MostraPrefClass]
           ,[PrefClOrganDesp]
           ,[PrefClOrganRec]
           ,[MostraPrefClassOrgan]
           ,[OrcDespesa1]
           ,[OrcDespesa2]
           ,[OrcDespesa3]
           ,[OrcDespesa4]
           ,[OrcDespesa5]
           ,[OrcReceita1]
           ,[OrcReceita2]
           ,[OrcReceita3]
           ,[OrcReceita4]
           ,[OrcReceita5]
           ,[OrcFiltroDespesa1]
           ,[OrcFiltroDespesa2]
           ,[OrcFiltroDespesa3]
           ,[OrcFiltroDespesa4]
           ,[OrcFiltroDespesa5]
           ,[OrcFiltroReceita1]
           ,[OrcFiltroReceita2]
           ,[OrcFiltroReceita3]
           ,[OrcFiltroReceita4]
           ,[OrcFiltroReceita5]
           ,[OrcPlanoOrganico]
           ,[OrcPlanoEconomico]
           ,[OrcPlanoContas]
           ,[PrefExtraOrc]
           ,[TrataCC]
           ,[TrataRetencao]
           ,[TrataIMO]
           ,[AlteraOutrosModulos]
           ,[Bloqueado]
           ,[EuroContaCredito]
           ,[EuroContaDebito]
           ,[PrefixoContasFluxo]
           ,[PrefixoContasIVA]
           ,[PrefixoContasSelo]
           ,[ContaRecap01]
           ,[ContaRecap02]
           ,[ContaRecap03]
           ,[ContaRecap04]
           ,[ContaRecap05]
           ,[ContaRecap06]
           ,[ContaRecap07]
           ,[ContaRecap08]
           ,[ContaRecap09]
           ,[ContaRecap10]
           ,[ContaRecap11]
           ,[ContaRecap12]
           ,[ContaRecap13]
           ,[ContaRecap14]
           ,[ContaRecap15]
           ,[ContaCli01]
           ,[ContaCli02]
           ,[ContaCli03]
           ,[ContaCli04]
           ,[ContaCli05]
           ,[ContaCli06]
           ,[ContaFor01]
           ,[ContaFor02]
           ,[ContaFor03]
           ,[ContaFor04]
           ,[ContaFor05]
           ,[ContaFor06]
           ,[ContaOtrd01]
           ,[ContaOtrd02]
           ,[ContaOtrd03]
           ,[ContaOtrd04]
           ,[ContaOtrd05]
           ,[ContaOtrd06]
           ,[ContaOtrc01]
           ,[ContaOtrc02]
           ,[ContaOtrc03]
           ,[ContaOtrc04]
           ,[ContaOtrc05]
           ,[ContaOtrc06]
           ,[EuroContaCreditoAnalitica]
           ,[EuroContaDebitoAnalitica]
           ,[PrefixoContaOrdem]
           ,[PrefixoContaAnalitica]
           ,[PrefixoContasRetencao]
           ,[EstornaOutrosModulos]
           ,[TrataProjectoWBS]
           ,[PrefixosContasCOPE]
           ,[IvaCaixa]
           ,[IvaCaixaPeriodoIni]
           ,[IvaCaixaPeriodoFim]
           ,[TrataTesouraria]
           ,[TipoExercicioCBL]
           ,[PlanoAltTaxonomia]
           ,[TA_TaxaAgravada]
           ,[GrupoDefault])
     select
			[Ano]
           ,[MesContab]
           ,[DiaContab]
           ,[CTBAnalitica]
           ,[CTBCustos]
           ,[CTBFuncoes]
           ,[CTBFluxos]
           ,[TrataTransIntrac]
           ,[TrataPedidosIVA]
           ,[PrefDespesas]
           ,[PrefReceitas]
           ,[CapitDespesas]
           ,[CapitReceitas]
           ,[MostraPrefClass]
           ,[PrefClOrganDesp]
           ,[PrefClOrganRec]
           ,[MostraPrefClassOrgan]
           ,[OrcDespesa1]
           ,[OrcDespesa2]
           ,[OrcDespesa3]
           ,[OrcDespesa4]
           ,[OrcDespesa5]
           ,[OrcReceita1]
           ,[OrcReceita2]
           ,[OrcReceita3]
           ,[OrcReceita4]
           ,[OrcReceita5]
           ,[OrcFiltroDespesa1]
           ,[OrcFiltroDespesa2]
           ,[OrcFiltroDespesa3]
           ,[OrcFiltroDespesa4]
           ,[OrcFiltroDespesa5]
           ,[OrcFiltroReceita1]
           ,[OrcFiltroReceita2]
           ,[OrcFiltroReceita3]
           ,[OrcFiltroReceita4]
           ,[OrcFiltroReceita5]
           ,[OrcPlanoOrganico]
           ,[OrcPlanoEconomico]
           ,[OrcPlanoContas]
           ,[PrefExtraOrc]
           ,[TrataCC]
           ,[TrataRetencao]
           ,[TrataIMO]
           ,[AlteraOutrosModulos]
           ,[Bloqueado]
           ,[EuroContaCredito]
           ,[EuroContaDebito]
           ,[PrefixoContasFluxo]
           ,[PrefixoContasIVA]
           ,[PrefixoContasSelo]
           ,[ContaRecap01]
           ,[ContaRecap02]
           ,[ContaRecap03]
           ,[ContaRecap04]
           ,[ContaRecap05]
           ,[ContaRecap06]
           ,[ContaRecap07]
           ,[ContaRecap08]
           ,[ContaRecap09]
           ,[ContaRecap10]
           ,[ContaRecap11]
           ,[ContaRecap12]
           ,[ContaRecap13]
           ,[ContaRecap14]
           ,[ContaRecap15]
           ,[ContaCli01]
           ,[ContaCli02]
           ,[ContaCli03]
           ,[ContaCli04]
           ,[ContaCli05]
           ,[ContaCli06]
           ,[ContaFor01]
           ,[ContaFor02]
           ,[ContaFor03]
           ,[ContaFor04]
           ,[ContaFor05]
           ,[ContaFor06]
           ,[ContaOtrd01]
           ,[ContaOtrd02]
           ,[ContaOtrd03]
           ,[ContaOtrd04]
           ,[ContaOtrd05]
           ,[ContaOtrd06]
           ,[ContaOtrc01]
           ,[ContaOtrc02]
           ,[ContaOtrc03]
           ,[ContaOtrc04]
           ,[ContaOtrc05]
           ,[ContaOtrc06]
           ,[EuroContaCreditoAnalitica]
           ,[EuroContaDebitoAnalitica]
           ,[PrefixoContaOrdem]
           ,[PrefixoContaAnalitica]
           ,[PrefixoContasRetencao]
           ,[EstornaOutrosModulos]
           ,[TrataProjectoWBS]
           ,[PrefixosContasCOPE]
           ,[IvaCaixa]
           ,[IvaCaixaPeriodoIni]
           ,[IvaCaixaPeriodoFim]
           ,[TrataTesouraria]
           ,[TipoExercicioCBL]
           ,[PlanoAltTaxonomia]
           ,0
           ,[GrupoDefault]
		   from [PRIMED15_RECUP]..ExerciciosCBL
		   where Ano not in ( select ano from [PRIMED23]..ExerciciosCBL)
GO



--01 CopiaDiarios
--SELECT * FROM [[PRIMED23]]..DIARIOS
INSERT INTO [PRIMED23]..diarios ( Diario, Descricao, DataCriacao, TipoTransacao )
Select Diario, Descricao, DataCriacao, TipoTransacao from [PRIMED15_RECUP]..Diarios
	where Diario not in (select diario from  [PRIMED23]..diarios);




--02 Copia NumetadoresDiarios
--SELECT * FROM [[PRIMED23]]..NumeradoresDiarios
INSERT INTO [PRIMED23]..NumeradoresDiarios( Ano, Diario, Numerador01, Numerador02, Numerador03, Numerador04, Numerador05, Numerador06, Numerador07, Numerador08, Numerador09, Numerador10, Numerador11, Numerador12, Numerador13, Numerador14, Numerador15, TipoLancamento )
SELECT ExerciciosCBL.Ano, Diarios.Diario
	, '0100000' AS str01, '0200000' AS str02, '0300000' AS str03, '0400000' AS str04, '0500000' AS str05, '0600000' AS str06, '0700000' AS str07, '0800000' AS str08, '0900000' AS str09, '1000000' AS str10, '1100000' AS str11, '1200000' AS str12, '1300000' AS str13, '1400000' AS str14, '1500000' AS str15, '000' AS TpLan
	FROM  [PRIMED15_RECUP]..ExerciciosCBL CROSS JOIN [PRIMED15_RECUP]..Diarios
	WHERE concat(ano,diario) not in (select concat (ano, Diario) from [PRIMED23]..NumeradoresDiarios);


--03 copia planocontas
--SELECT * FROM [[PRIMED23]]..PlanoContas
insert into [PRIMED23]..PlanoContas 
([Conta]
      ,[Descricao]
      ,[ClasseIva]
      ,[ClasseSelo]
      ,[TipoConta]
      ,[ContaDB]
      ,[ContaDBRep]
      ,[ContaCR]
      ,[ContaCRRep]
      ,[ContaRep]
      ,[ContaRepFunc]
      ,[ChvRep]
      ,[ChvRepFunc]
      ,[CustoFixo]
      ,[PedeOrcam]
      ,[ContaCorrente]
      ,[Retencao]
      ,[Natureza]
      ,[Categoria]
      ,[TrataIMO]
      ,[CorrecaoMonetaria]
      ,[MoedaValores]
      ,[Ano]
      ,[CAE]
      ,[Coeficiente]
      ,[Diario]
      ,[TaxaRetencao]
      ,[Linha]
      ,[SujeitoRetencao]
      ,[DesagregaNatureza]
      ,[NaturezaConta]
      ,[ContaDifCFavoraveis]
      ,[ContaDifCDesfavoraveis]
      ,[ContaDifCContrapartida]
      ,[IntegraCCT]
      ,[TipoContaCCT]
      ,[EstadoContaCCT]
      ,[TipoEntidade]
      ,[Entidade]
      ,[Inactivo]
      ,[Grupo]
      ,[ContaAjusteNatureza]
      ,[ContaAjusteMedioPrazo]
      ,[ContaAjusteLongoPrazo]
      ,[ContaContrapartidaAjustes]
      ,[ItemTesouraria]
      ,[PodeAlterarItem]
      ,[ContaAlternativa]
      ,[DescricaoAlternativa]
      ,[PodeAlterarEntidade]
      ,[PodeAlterarCCT]
      ,[Projecto]
      ,[WBSItem]
      ,[DataCriacao]
      ,[Actividade]
      ,[DescricaoActividade]
      ,[Unidade]
      ,[TipoCalculo]
      ,[ContaDebito]
      ,[MotivoTributacao])
SELECT  [Conta]
      ,[Descricao]
      ,[ClasseIva]
      ,[ClasseSelo]
      ,[TipoConta]
      ,[ContaDB]
      ,[ContaDBRep]
      ,[ContaCR]
      ,[ContaCRRep]
      ,[ContaRep]
      ,[ContaRepFunc]
      ,[ChvRep]
      ,[ChvRepFunc]
      ,[CustoFixo]
      ,[PedeOrcam]
      ,[ContaCorrente]
      ,[Retencao]
      ,[Natureza]
      ,[Categoria]
      ,[TrataIMO]
      ,[CorrecaoMonetaria]
      ,[MoedaValores]
      ,[Ano]
      ,[CAE]
      ,[Coeficiente]
      ,[Diario]
      ,[TaxaRetencao]
      ,[Linha]
      ,[SujeitoRetencao]
      ,[DesagregaNatureza]
      ,[NaturezaConta]
      ,[ContaDifCFavoraveis]
      ,[ContaDifCDesfavoraveis]
      ,[ContaDifCContrapartida]
      ,[IntegraCCT]
      ,[TipoContaCCT]
      ,[EstadoContaCCT]
      ,[TipoEntidade]
      ,[Entidade]
      ,[Inactivo]
      ,[Grupo]
      ,[ContaAjusteNatureza]
      ,[ContaAjusteMedioPrazo]
      ,[ContaAjusteLongoPrazo]
      ,[ContaContrapartidaAjustes]
      ,[ItemTesouraria]
      ,[PodeAlterarItem]
      ,[ContaAlternativa]
      ,[DescricaoAlternativa]
      ,[PodeAlterarEntidade]
      ,[PodeAlterarCCT]
      ,[Projecto]
      ,[WBSItem]
      ,[DataCriacao]
      ,[Actividade]
      ,[DescricaoActividade]
      ,[Unidade]
      ,[TipoCalculo]
      ,[ContaDebito]
      ,[MotivoTributacao]
  FROM [PRIMED15_RECUP].[dbo].[PlanoContas]
  where CONCAT(conta,ano) not in (select concat(conta,ano) from [PRIMED23]..PlanoContas )

  --06 criar plano iva

  --select *  from [PRIMED15_RECUP]..planoiva
  --select * from [PRIMED23]..[PlanoIva]
  INSERT INTO [PRIMED23]..[PlanoIva]
           ([EspacoFiscal]
           ,[Factor]
           ,[IVA]
           ,[Descricao]
           ,[ContaIva]
           ,[TaxaIva]
           ,[TipoConta]
           ,[PosDecPInc]
           ,[PosDecPIva]
           ,[PosDecANInc]
           ,[PosDecANIva]
           ,[PosDecAOInc]
           ,[PosDecAOIva]
           ,[RecolhaTerc]
           ,[Ano]
           ,[ContaRecargo]
           ,[TaxaRecargo]
           ,[PosDecPIncIntra]
           ,[PosDecPIvaIntra]
           ,[ReflexaoClasseIva]
           ,[PercNDedutivel]
           ,[LivrosRegIva]
           ,[PrefixoRC]
           ,[TipoOperacao]
           ,[DataCriacao]
           ,[ClasseIVACaixa]
           ,[MotivoIsencao]
           ,[PrefixoReembolsos]
           ,[TipoConsignacao])
     SELECT 
			[EspacoFiscal]
           ,[Factor]
           ,[IVA]
           ,[Descricao]
           ,[ContaIva]
           ,[TaxaIva]
           ,[TipoConta]
           ,[PosDecPInc]
           ,[PosDecPIva]
           ,[PosDecANInc]
           ,[PosDecANIva]
           ,[PosDecAOInc]
           ,[PosDecAOIva]
           ,[RecolhaTerc]
           ,[Ano]
           ,[ContaRecargo]
           ,[TaxaRecargo]
           ,[PosDecPIncIntra]
           ,[PosDecPIvaIntra]
           ,[ReflexaoClasseIva]
           ,[PercNDedutivel]
           ,[LivrosRegIva]
           ,[PrefixoRC]
           ,[TipoOperacao]
           ,[DataCriacao]
           ,[ClasseIVACaixa]
           ,[MotivoIsencao]
           ,[PrefixoReembolsos]
           ,[TipoConsignacao]
		FROM [PRIMED15_RECUP]..PlanoIva 
		where concat(ano,iva) not in (select concat( ano,iva) from [PRIMED23]..planoiva)

/*
-- Passo 1: Criar a tabela temporária e selecionar os dados nela
SELECT 
    [EspacoFiscal],
    [Factor],
    [IVA],
    [Descricao],
    [ContaIva],
    [TaxaIva],
    [TipoConta],
    [PosDecPInc],
    [PosDecPIva],
    [PosDecANInc],
    [PosDecANIva],
    [PosDecAOInc],
    [PosDecAOIva],
    [RecolhaTerc],
    [Ano],
    [ContaRecargo],
    [TaxaRecargo],
    [PosDecPIncIntra],
    [PosDecPIvaIntra],
    [ReflexaoClasseIva],
    [PercNDedutivel],
    [LivrosRegIva],
    [PrefixoRC],
    [TipoOperacao],
    [DataCriacao],
    [ClasseIVACaixa],
    [MotivoIsencao],
    [PrefixoReembolsos],
    [TipoConsignacao]
INTO #temp
FROM [PRIMED15_RECUP]..PlanoIva
WHERE concat(Ano, IVA) NOT IN (SELECT concat(Ano, IVA) FROM [PRIMED23]..PlanoIva);

-- Passo 2: Eliminar o segundo registro duplicado da tabela temporária
WITH CTE AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY [Ano], [IVA] ORDER BY [DataCriacao]) AS RowNum
    FROM #temp
)
DELETE FROM CTE
WHERE RowNum > 1;

-- Passo 3: Inserir os dados na tabela [PRIMED23]..PlanoIva a partir da tabela temporária
INSERT INTO [PRIMED23]..[PlanoIva]
           ([EspacoFiscal],
           [Factor],
           [IVA],
           [Descricao],
           [ContaIva],
           [TaxaIva],
           [TipoConta],
           [PosDecPInc],
           [PosDecPIva],
           [PosDecANInc],
           [PosDecANIva],
           [PosDecAOInc],
           [PosDecAOIva],
           [RecolhaTerc],
           [Ano],
           [ContaRecargo],
           [TaxaRecargo],
           [PosDecPIncIntra],
           [PosDecPIvaIntra],
           [ReflexaoClasseIva],
           [PercNDedutivel],
           [LivrosRegIva],
           [PrefixoRC],
           [TipoOperacao],
           [DataCriacao],
           [ClasseIVACaixa],
           [MotivoIsencao],
           [PrefixoReembolsos],
           [TipoConsignacao])
SELECT 
           [EspacoFiscal],
           [Factor],
           [IVA],
           [Descricao],
           [ContaIva],
           [TaxaIva],
           [TipoConta],
           [PosDecPInc],
           [PosDecPIva],
           [PosDecANInc],
           [PosDecANIva],
           [PosDecAOInc],
           [PosDecAOIva],
           [RecolhaTerc],
           [Ano],
           [ContaRecargo],
           [TaxaRecargo],
           [PosDecPIncIntra],
           [PosDecPIvaIntra],
           [ReflexaoClasseIva],
           [PercNDedutivel],
           [LivrosRegIva],
           [PrefixoRC],
           [TipoOperacao],
           [DataCriacao],
           [ClasseIVACaixa],
           [MotivoIsencao],
           [PrefixoReembolsos],
           [TipoConsignacao]
FROM #temp;

*/

  --06 criar tabela tmp para importar registos

  /****** Object:  Table [dbo].[CabecMovCBL]    Script Date: 14/01/2025 16:55:38 ******/
if not exists (select * from sysobjects where name='tmp_CabecMovCBL' and xtype='U')

	CREATE TABLE [dbo].[tmp_CabecMovCBL](
		[Diario] [nvarchar](5) NOT NULL,
		[NumDiario] [int] NOT NULL,
		[Documento] [nvarchar](5) NOT NULL,
		[NumDoc] [int] NOT NULL,
		[Dia] [smallint] NOT NULL,
		[Mes] [smallint] NOT NULL,
		[Ano] [smallint] NOT NULL,
		[Descricao] [nvarchar](60) NULL,
		[Terceiro] [nvarchar](12) NULL,
		[TipoTerc] [nvarchar](1) NULL,
		[IdAquisicao] [uniqueidentifier] NULL,
		[IdAlienacao] [uniqueidentifier] NULL,
		[IdAbate] [uniqueidentifier] NULL,
		[Id] [uniqueidentifier] NOT NULL,
		[Modulo] [nvarchar](1) NOT NULL,
		[Serie] [nvarchar](5) NOT NULL,
		[Moeda] [nvarchar](3) NOT NULL,
		[Cambio] [money] NOT NULL,
		[Utilizador] [nvarchar](20) NULL,
		[TipoOperacao] [tinyint] NULL,
		[AlowDocChanges] [bit] NOT NULL,
		[IdDocOrig] [uniqueidentifier] NOT NULL,
		[NaturezaOper] [smallint] NULL,
		[NumDocExterno] [nvarchar](20) NULL,
		[TipoLancamento] [varchar](3) NOT NULL,
		[Indice] [int] NOT NULL,
		[DataCriacao] [datetime] NULL,
		[DataDoc] [datetime] NOT NULL,
		[Classificacao] [nvarchar](15) NULL,
		[IdEstorno] [uniqueidentifier] NULL,
		[IdGDOC] [uniqueidentifier] NULL,
		[Observacoes] [nvarchar](100) NULL,
		[TipoAlteracao] [varchar](5) NULL,
		[Alteracao] [varchar](5) NULL,
		[TipoOpPendente] [smallint] NULL,
		[DataOperacao] [datetime] NULL,
		[DataExpedicao] [datetime] NULL,
		[DataRecepcao] [datetime] NULL,
		[NumContribuinte] [nvarchar](20) NULL,
		[NomeFiscalEntidade] [nvarchar](150) NULL,
		[Pais] [nvarchar](2) NULL,
		[DocRetificado] [nvarchar](60) NULL,
		[IdCabecTesouraria] [uniqueidentifier] NULL,
	 CONSTRAINT [tmp_CabecMovCBL01] PRIMARY KEY CLUSTERED 
	(
		[Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	 CONSTRAINT [tmp_CabecMovCBL02] UNIQUE NONCLUSTERED 
	(
		[TipoLancamento] ASC,
		[Ano] ASC,
		[Diario] ASC,
		[NumDiario] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY]
	GO

--07 insert cabecmovcbl

insert into [PRIMED23]..ClassificacaoDocumentos (id, Classificacao, Descricao, DataCriacao)
select distinct newid(), Classificacao, 'Inderminada', getdate() from  [PRIMED15_RECUP]..ClassificacaoDocumentos
where Classificacao not in (select classificacao from [PRIMED23]..ClassificacaoDocumentos)

select t1.id as OrigID, t2.Id as DestID, T1.Diario, T1.NumDiario, T1.Ano, t1.Documento, t1.NumDoc
 into #tempRegistosDuplicados from [PRIMED15_RECUP]..CabecMovCBL T1
full outer join [PRIMED23]..CabecMovCBL T2 on T1.Diario = T2.Diario and T1.Ano = T2.Ano and T1.Documento = t2.Documento and t1.NumDoc = t2.NumDoc
where t1.Id <> t2.Id
select * from #tempRegistosDuplicados

--select count(*) from [PRIMED23]..cabecmovcbl 
--select count(*) from  [PRIMED15_RECUP]..CabecMovCBL

select * from [PRIMED15_RECUP]..CabecMovCBL where TipoLancamento='000' and ano=2023 and Diario=41 and NumDiario='80012' union
select * from [PRIMED23]..CabecMovCBL where TipoLancamento='000' and ano=2023 and Diario=41 and NumDiario='80012'

drop table #tempRegistosDuplicados

select * into #tempRegistosDuplicados from
(select t1.id as OrigID, t2.Id as DestID, T1.Diario, T1.NumDiario, T1.Ano, t1.Documento, t1.NumDoc
 from [PRIMED15_RECUP]..CabecMovCBL T1
full outer join [PRIMED23]..CabecMovCBL T2 on T1.Diario = T2.Diario and T1.Ano = T2.Ano and T1.Documento = t2.Documento and t1.NumDoc = t2.NumDoc
where t1.Id <> t2.Id 
union
select t1.id as OrigID, t2.Id as DestID, T1.Diario, T1.NumDiario, T1.Ano, t1.Documento, t1.NumDoc
 from [PRIMED15_RECUP]..CabecMovCBL T1
full outer join [PRIMED23]..CabecMovCBL T2 on T1.Diario = T2.Diario and T1.Ano = T2.Ano and T1.Documento = t2.Documento and t1.NumDiario = t2.NumDiario
where t1.Id <> t2.Id
union
select t1.id as OrigID, t2.Id as DestID, T1.Diario, T1.NumDiario, T1.Ano, t1.Documento, t1.NumDoc
 from [PRIMED15_RECUP]..CabecMovCBL T1
full outer join [PRIMED23]..CabecMovCBL T2 on T1.Diario = T2.Diario and T1.Ano = T2.Ano and T1.Documento <> t2.Documento and t1.NumDiario = t2.NumDiario
where t1.Id <> t2.Id)
x



Declare @ciclos as int
Declare @nRegis as int
Declare @cur as int

select @nRegis= count(*) from [PRIMED15_RECUP]..cabecmovcbl where Id not in (select id from [PRIMED23]..CabecMovCBL) group by ano
set @ciclos=@nRegis/5000
Set @cur=1

WHILE  @cur<5000
	
BEGIN
	print concat ('CabecocMovCBL Insert Ciclo:',( @cur))

	INSERT INTO [PRIMED23]..[CabecMovCBL]
           ([Diario]
           ,[NumDiario]
           ,[Documento]
           ,[NumDoc]
           ,[Dia]
           ,[Mes]
           ,[Ano]
           ,[Descricao]
           ,[Terceiro]
           ,[TipoTerc]
           ,[IdAquisicao]
           ,[IdAlienacao]
           ,[IdAbate]
           ,[Id]
           ,[Modulo]
           ,[Serie]
           ,[Moeda]
           ,[Cambio]
           ,[Utilizador]
           ,[TipoOperacao]
           ,[AlowDocChanges]
           ,[IdDocOrig]
           ,[NaturezaOper]
           ,[NumDocExterno]
           ,[TipoLancamento]
           ,[Indice]
           ,[DataCriacao]
           ,[DataDoc]
           ,[Classificacao]
           ,[IdEstorno]
           ,[IdGDOC]
           ,[Observacoes]
           ,[TipoAlteracao]
           ,[Alteracao]
           ,[TipoOpPendente]
           ,[DataOperacao]
           ,[DataExpedicao]
           ,[DataRecepcao]
           ,[NumContribuinte]
           ,[NomeFiscalEntidade]
           ,[Pais]
           ,[DocRetificado]
           ,[IdCabecTesouraria])
		SELECT  distinct top (5000)			
            [Diario]
           ,[NumDiario]
           ,[Documento]
           ,[NumDoc]
           ,[Dia]
           ,[Mes]
           ,[Ano]
           ,[Descricao]
           ,[Terceiro]
           ,[TipoTerc]
           ,[IdAquisicao]
           ,[IdAlienacao]
           ,[IdAbate]
           ,[Id]
           ,[Modulo]
           ,[Serie]
           ,[Moeda]
           ,[Cambio]
           ,[Utilizador]
           ,[TipoOperacao]
           ,[AlowDocChanges]
           ,[IdDocOrig]
           ,[NaturezaOper]
           ,[NumDocExterno]
           ,[TipoLancamento]
           ,[Indice]
           ,[DataCriacao]
           ,[DataDoc]
           ,[Classificacao]
           ,[IdEstorno]
           ,[IdGDOC]
           ,[Observacoes]
           ,[TipoAlteracao]
           ,[Alteracao]
           ,[TipoOpPendente]
           ,[DataOperacao]
           ,[DataExpedicao]
           ,[DataRecepcao]
           ,[NumContribuinte]
           ,[NomeFiscalEntidade]
           ,[Pais]
           ,[DocRetificado]
           ,[IdCabecTesouraria]

			from [PRIMED15_RECUP]..CabecMovCBL
			where 
			id not in (select id from [PRIMED23]..CabecMovCBL)
			--and Id not in (select OrigID from #tempRegistosDuplicados)
			--and diario <> 
			and Id not in (select OrigID from #tempRegistosDuplicados)
			-- and ano = 2013
			-- and mes =9 or mes= 8
			--and diario = 99
			--and NumDiario not in (select NumDiario from [PRIMED23]..CabecMovCBL where Diario=99 and Ano=2023)
			order by ano, NumDiario;

	set @cur=@cur+1
	select count(*) from  [PRIMED23]..CabecMovCBL
END

--Violation of UNIQUE KEY constraint 'CabecMovCBL02'. Cannot insert duplicate key in object
--'dbo.CabecMovCBL'. The duplicate key value is (000, 2023, 21, 80001).

select id, TipoLancamento, ano, Diario, NumDiario from [PRIMED23]..cabecmovcbl where ano=2023 and Diario=21 and NumDiario=80001


--08 insert movimentos

--select count(*) from [PRIMED23]..movimentos
--select count(*), (COUNT(*)/5000) from  [PRIMED15_RECUP]..Movimentos

--drop table #tmp_duplicados
select id  from [PRIMED23]..Movimentos group by id having count(*)>1;
select id  from [PRIMED23]..CabecDoc group by id having count(*)>1;
select id into #tmp_duplicados from [PRIMED15_RECUP]..Movimentos group by id having count(*)>1;

go

Declare @ciclos as int ;
Declare @nRegis as int ;
Declare @cur as int ;


select @nRegis= count(*) from [PRIMED15_RECUP]..movimentos WHERE ID not in (select id from [PRIMED23]..Movimentos)
set @ciclos=CONVERT (INT, @nRegis/5000)

Set @cur=1

PRINT @NREGIS
PRINT @CICLOS

WHILE  @cur<=1 --@ciclos --@cur<=@ciclos  or @cur=10
	
BEGIN
	print concat ('Movimentos Insert Ciclo:',( @cur))

	--valida se exite na movimentos mas sem cabecmovcbl
	
	DECLARE @List AS nvarchar(max);
	SELECT   @List = CONCAT(COALESCE(@List + ', ',''), /*p.IdCabec*/ concat('{', p.IdCabec,'}'))
	FROM [PRIMED15_RECUP]..Movimentos  AS p
	WHERE id not in (select id from [PRIMED23]..Movimentos) 
		and IdCabec not in  (select id from [PRIMED23]..CabecMovCBL);
	SELECT @List;


	INSERT INTO [PRIMED23]..[Movimentos]
			   ([Conta]
			   ,[ValorAlt]
			   ,[Mes]
			   ,[Dia]
			   ,[Diario]
			   ,[NumDiario]
			   ,[Documento]
			   ,[NumDoc]
			   ,[ContaOrigem]
			   ,[Lote]
			   ,[Descricao]
			   ,[Valor]
			   ,[Natureza]
			   ,[Iva]
			   ,[Selo]
			   ,[QuantidadeSelo]
			   ,[Fluxo]
			   ,[TipoConta]
			   ,[Entidade]
			   ,[Recapitulativo]
			   ,[TipoEntidade]
			   ,[Modulo]
			   ,[Moeda]
			   ,[Estado]
			   ,[ClassOrgan]
			   ,[ClassEcon]
			   ,[ContaOrc]
			   ,[Terceiro]
			   ,[TipoTerceiro]
			   ,[MesRecolha]
			   ,[TipoOperacao]
			   ,[ReflexaoAnalitica]
			   ,[Cambio]
			   ,[Utilizador]
			   ,[DataGravacao]
			   ,[Ano]
			   ,[Serie]
			   ,[TipoEstado]
			   ,[Id]
			   ,[Linha]
			   ,[Pendente]
			   ,[IdCabec]
			   ,[ValorOrigem]
			   ,[CambioOrigem]
			   ,[EmpresaOrigem]
			   ,[DE_IL]
			   ,[CambioMAlt]
			   ,[TipoAfectacao]
			   ,[SeloNaturezaInversa]
			   ,[NumeroGuiaSelo]
			   ,[SujeitoRetencao]
			   ,[ValorIvaAlt]
			   ,[ValorSeloAlt]
			   ,[ValorRetencaoAlt]
			   ,[ValorRetencao]
			   ,[ValorIva]
			   ,[ValorSelo]
			   ,[AnoRecolha]
			   ,[IvaAutoLiquidacao]
			   ,[PercNDedutivel]
			   ,[TipoLancamento]
			   ,[IdHistPendenteCCT]
			   ,[ItemTesouraria]
			   ,[IDApuraMBase]
			   ,[IDApuraMAlt]
			   ,[Prefixo]
			   ,[IdLinhaDocOrig]
			   ,[Liquidado]
			   ,[ValorLiquidado]
			   ,[Projecto]
			   ,[WBSItem]
			   ,[ValorIncIVA]
			   ,[ValorIVANDedutivel]
			   ,[ValorIncIVAOrigem]
			   ,[ValorIVANDedutivelOrigem]
			   ,[ValorIncIVAAlt]
			   ,[ValorIVANDedutivelAlt]
			   ,[TaxaIva]
			   ,[ModoPag]
			   ,[RecolhaTerc]
			   ,[EntidadeNIF]
			   ,[EntidadePais]
			   ,[EntidadeNomeFiscal]
			   ,[TerceiroNIF]
			   ,[TerceiroPais]
			   ,[TerceiroNomeFiscal]
			   ,[IdLinhaTesouraria]
			   ,[IdCabecMovCblOrig]
			   ,[MotivoTributacao]
			   ,[IgnoraTributacao]
			   ,[IgnoraAcrescimos]
			   ,[LocalOperacao]
			   ,[TipoConsignacao]
			   )
			select TOP (5000) 
				mv.[Conta]
			   ,mv.[ValorAlt]
			   ,mv.[Mes]
			   ,mv.[Dia]
			   ,mv.[Diario]
			   ,mv.[NumDiario]
			   ,mv.[Documento]
			   ,mv.[NumDoc]
			   ,mv.[ContaOrigem]
			   ,mv.[Lote]
			   ,mv.[Descricao]
			   ,mv.[Valor]
			   ,mv.[Natureza]
			   ,mv.[Iva]
			   ,mv.[Selo]
			   ,mv.[QuantidadeSelo]
			   ,mv.[Fluxo]
			   ,mv.[TipoConta]
			   ,mv.[Entidade]
			   ,mv.[Recapitulativo]
			   ,mv.[TipoEntidade]
			   ,mv.[Modulo]
			   ,mv.[Moeda]
			   ,mv.[Estado]
			   ,mv.[ClassOrgan]
			   ,mv.[ClassEcon]
			   ,mv.[ContaOrc]
			   ,mv.[Terceiro]
			   ,mv.[TipoTerceiro]
			   ,mv.[MesRecolha]
			   ,mv.[TipoOperacao]
			   ,mv.[ReflexaoAnalitica]
			   ,mv.[Cambio]
			   ,mv.[Utilizador]
			   ,mv.[DataGravacao]
			   ,mv.[Ano]
			   ,mv.[Serie]
			   ,mv.[TipoEstado]
			   ,mv.[Id]
			   ,mv.[Linha]
			   ,mv.[Pendente]
			   ,mv.[IdCabec]
			   ,mv.[ValorOrigem]
			   ,mv.[CambioOrigem]
			   ,mv.[EmpresaOrigem]
			   ,mv.[DE_IL]
			   ,mv.[CambioMAlt]
			   ,mv.[TipoAfectacao]
			   ,mv.[SeloNaturezaInversa]
			   ,mv.[NumeroGuiaSelo]
			   ,mv.[SujeitoRetencao]
			   ,mv.[ValorIvaAlt]
			   ,mv.[ValorSeloAlt]
			   ,mv.[ValorRetencaoAlt]
			   ,mv.[ValorRetencao]
			   ,mv.[ValorIva]
			   ,mv.[ValorSelo]
			   ,mv.[AnoRecolha]
			   ,mv.[IvaAutoLiquidacao]
			   ,mv.[PercNDedutivel]
			   ,mv.[TipoLancamento]
			   ,mv.[IdHistPendenteCCT]
			   ,mv.[ItemTesouraria]
			   ,mv.[IDApuraMBase]
			   ,mv.[IDApuraMAlt]
			   ,mv.[Prefixo]
			   ,mv.[IdLinhaDocOrig]
			   ,mv.[Liquidado]
			   ,mv.[ValorLiquidado]
			   ,mv.[Projecto]
			   ,mv.[WBSItem]
			   ,mv.[ValorIncIVA]
			   ,mv.[ValorIVANDedutivel]
			   ,mv.[ValorIncIVAOrigem]
			   ,mv.[ValorIVANDedutivelOrigem]
			   ,mv.[ValorIncIVAAlt]
			   ,mv.[ValorIVANDedutivelAlt]
			   ,mv.[TaxaIva]
			   ,mv.[ModoPag]
			   ,mv.[RecolhaTerc]
			   ,mv.[EntidadeNIF]
			   ,mv.[EntidadePais]
			   ,mv.[EntidadeNomeFiscal]
			   ,mv.[TerceiroNIF]
			   ,mv.[TerceiroPais]
			   ,mv.[TerceiroNomeFiscal]
			   ,mv.[IdLinhaTesouraria]
			   ,mv.[IdCabecMovCblOrig]
			   ,mv.[MotivoTributacao]
			   ,isnull(mv.[IgnoraTributacao], 1)
			   ,isnull(mv.[IgnoraAcrescimos], 1)
			   ,mv.[LocalOperacao]
			   ,mv.[TipoConsignacao]
			   from 
				[PRIMED15_RECUP]..Movimentos mv INNER JOIN [PRIMED15_RECUP]..CabecMovCBL CD ON mv.IdCabec=CD.Id
			   where 
			   mv.Id not in (select id from [PRIMED23]..Movimentos)
			   AND   mv.Ano>='2018'
			   AND   mv.Ano<='2022'
			   -- AND mv.Diario = 33
			   -- AND mv.NumDiario<40010
			   and CD.Id not in (select OrigID from #tempRegistosDuplicados)
			   order by mv.id, mv.diario, mv.NumDiario, mv.Linha

	set @cur=@cur+1
	select count(*) from  [PRIMED23]..Movimentos 
	select ano,count(*) from [PRIMED23]..Movimentos where Ano>='2018' and Ano<='2022' group by ano
	select ano, count(*) from  [PRIMED15_RECUP]..Movimentos where Ano>='2018' and Ano<='2022' group by ano

END

--Tratar os registos com linhas nos movimentos mas sem cabeçalho

drop table if exists #tmp_Movimentos ;
drop table if exists #tmp_MovimentosSemCabec ;
select * into #tmp_Movimentos from  [PRIMED15_RECUP]..Movimentos where IdCabec not in (select id from  [PRIMED15_RECUP]..CabecMovCBL nolock ) ;

select 
	tmp1.IdCabec as tmpIDCabec, tmp1.Id as tmpId, tmp1.conta as tmpConta, tmp1.Valor as tmpValor, tmp1.Natureza as tmpNatureza ,tmp1.ano,  tmp1.mes as tmpMes,
	tmp1.dia as tmpDia, tmp1.Diario as tmpDiario, tmp1.NumDiario as tmpNumDiario, tmp1.NumDoc as tmpNumDoc, tmp1.DataGravacao,
	mv.Id as PriMov_Orig_ID, mv.conta, mv.Valor, mv.Natureza ,  mv.mes, mv.dia, mv.Diario, mv.NumDiario,mv.NumDoc
	--into #tmp_MovimentosSemCabec
	from #tmp_Movimentos tmp1 
	left outer join [PRIMED15_RECUP]..Movimentos mv 
		on tmp1.Documento=mv.Documento and tmp1.NumDoc=mv.NumDoc and tmp1.Ano=mv.Ano and tmp1.Conta=mv.Conta and tmp1.Valor=mv.Valor and tmp1.Natureza=mv.Natureza 
		and tmp1.Id<>mv.Id ; --devolve registos duplicados 


INSERT INTO [PRIMED23]..[CabecMovCBL]
           ([Diario]
           ,[NumDiario]
           ,[Documento]
           ,[NumDoc]
           ,[Dia]
           ,[Mes]
           ,[Ano]
           ,[Descricao]
           ,[Terceiro]
           ,[TipoTerc]
           ,[Id]
           ,[Modulo]
           ,[Serie]
           ,[Moeda]
           ,[Cambio]
           ,[Utilizador]
           ,[TipoOperacao]
           ,[TipoLancamento]
           ,[Indice]
           ,[DataCriacao]
           ,[DataDoc]
           ,[Classificacao]
           )

		select distinct
			tp2.[Diario]
           ,tp2.[NumDiario]
           ,tp2.[Documento]
           ,tp2.[NumDoc]
           ,tp2.[Dia]
           ,tp2.[Mes]
           ,tp2.[Ano]
           ,'Doc.Sap'	--tp2.[Descricao]
           ,tp2.[Terceiro]
           ,tp2.[TipoConta] --tp2.[TipoTerc]
           ,tp2.[IdCabec]
           ,tp2.[Modulo]
           ,tp2.[Serie]
           ,tp2.[Moeda]
           ,tp2.[Cambio]
           ,tp2.[Utilizador]
           ,tp2.[TipoOperacao]
           ,tp2.[TipoLancamento]
		   ,'0' --indice
           ,  CONVERT(DATE,concat(ano,'-',case when mes=0 then 1 else mes end,'-',dia)) 	--tp2.[DataCriacao]
           ,  CONVERT(DATE,concat(ano,'-',case when mes=0 then 1 else mes end,'-',dia)) 	--tp2.[DataDoc]
           ,'N/A'	--tp2.[Classificacao]
		
		from #tmp_Movimentos  tp2  
		where IdCabec in (select distinct tmpIDCabec from #tmp_MovimentosSemCabec) and tp2.IdCabec not in (select id from [PRIMED23]..CabecMovCBL)
		--and IdCabec not in ('2A6F22D1-24AC-11EE-9E02-5065F34D2FAF','FF30D57F-19A1-11EE-9C14-5065F331F12F')--registio esta duplicado avaliar depois
		
	
	select * from [PRIMED15_RECUP]..CabecMovCBL 
	select * from [PRIMED23]..CabecMovCBL 
	select * from #tmp_Movimentos
	select * from [PRIMED23]..CabecMovCBL where TipoLancamento='000' and ano='2023' and diario='10' and NumDiario ='1'