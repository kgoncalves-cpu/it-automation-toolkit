-- MIGRAÇÃO --


--00
	-- grupos de contas
		insert into PRILBR12F..GruposContas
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
	  FROM [PRILBR12].[dbo].[GruposContas]
	  where concat(Grupo, ano) not in  (select concat(grupo,ano) from priLBR12f..GruposContas)

	-- execrcicios
	
INSERT INTO [PRILBR12F]..[ExerciciosCBL]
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
           ,[TA_TaxaAgravada]
           ,[GrupoDefault]
		   from PRILBR12..ExerciciosCBL
		   where Ano not in ( select ano from PRILBR12F..ExerciciosCBL)
GO



--01 CopiaDiarios

INSERT INTO PRILBR12F..diarios ( Diario, Descricao, DataCriacao, TipoTransacao )
Select Diario, Descricao, DataCriacao, TipoTransacao from PRILBR12..Diarios
	where Diario not in (select diario from  PRILBR12F..diarios) ;




--02 Copia NumetadoresDiarios

INSERT INTO PRILBR12F..NumeradoresDiarios( Ano, Diario, Numerador01, Numerador02, Numerador03, Numerador04, Numerador05, Numerador06, Numerador07, Numerador08, Numerador09, Numerador10, Numerador11, Numerador12, Numerador13, Numerador14, Numerador15, TipoLancamento )
SELECT ExerciciosCBL.Ano, Diarios.Diario
	, '0100000' AS str01, '0200000' AS str02, '0300000' AS str03, '0400000' AS str04, '0500000' AS str05, '0600000' AS str06, '0700000' AS str07, '0800000' AS str08, '0900000' AS str09, '1000000' AS str10, '1100000' AS str11, '1200000' AS str12, '1300000' AS str13, '1400000' AS str14, '1500000' AS str15, '000' AS TpLan
	FROM  PRILBR12..ExerciciosCBL CROSS JOIN PRILBR12..Diarios
	WHERE concat(ano,diario) not in (select concat (ano, Diario) from priLBR12f..NumeradoresDiarios);


--03 copia planocontas

insert into PRILBR12F..PlanoContas 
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
  FROM [PRILBR12].[dbo].[PlanoContas]
  where CONCAT(conta,ano) not in (select concat(conta,ano) from priLBR12f..PlanoContas )

  --06 criar plano iva

  --select *  from priLBR12..planoiva

  INSERT INTO PRILBR12F..[PlanoIva]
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
		   FROM PRILBR12..PlanoIva where concat(ano,iva) not in (select concat( ano,iva) from PRILBR12f..planoiva)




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

insert into PRILBR12F..ClassificacaoDocumentos (id, Classificacao, Descricao, DataCriacao)
select distinct newid(), Classificacao, 'Inderminada', getdate() from  PRILBR12..ClassificacaoDocumentos
where Classificacao not in (select classificacao from PRILBR12F..ClassificacaoDocumentos)


			--select count(*) from cabecmovcbl ** 369907
--select count(*) from  PRILBR12..CabecMovCBL

Declare @ciclos as int
Declare @nRegis as int
Declare @cur as int

select @nRegis= count(*) from PRILBR12..cabecmovcbl
set @ciclos=@nRegis/1000
Set @cur=1




WHILE  @cur<10
	
BEGIN
	print concat ('CabecocMovCBL Insert Ciclo:',( @cur))

	INSERT INTO PRILBR12F..[CabecMovCBL]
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
			from PRILBR12..CabecMovCBL
			where id not in (select id from PRILBR12F..CabecMovCBL)
			order by ano, NumDiario;

	set @cur=@cur+1
	select count(*) from  PRILBR12F..CabecMovCBL
END





--08 insert movimentos

			--select count(*) from priLBR12..movimentos ** 1960450
		--select count(*) from  PRILBR12..Movimentos

Declare @ciclos as int ;
Declare @nRegis as int ;
Declare @cur as int ;


select @nRegis= count(*) from priLBR12..movimentos WHERE ID not in (select id from PRILBR12F..Movimentos)
set @ciclos=CONVERT (INT, @nRegis/5000)

Set @cur=1


PRINT @NREGIS
PRINT @CICLOS

WHILE  @cur=1 --@ciclos --@cur<=@ciclos  or @cur=10
	
BEGIN
	print concat ('Movimentos Insert Ciclo:',( @cur))

	--valida se exite na movimentos mas sem cabecmovcbl
	
	DECLARE @List AS nvarchar(max);
	SELECT   @List = CONCAT(COALESCE(@List + ', ',''), /*p.IdCabec*/ concat('{', p.IdCabec,'}'))
	FROM PRILBR12..Movimentos  AS p
	WHERE id not in (select id from PRILBR12F..Movimentos) 
		and IdCabec not in  (select id from PRILBR12F..CabecMovCBL);
	SELECT @List;



	INSERT INTO [PRILBR12F]..[Movimentos]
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
			select top (5000) 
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
			   ,mv.[IgnoraTributacao]
			   ,mv.[IgnoraAcrescimos]
			   ,mv.[LocalOperacao]
			   ,mv.[TipoConsignacao]
			   from --PRILBR12..Movimentos 
				PRILBR12..Movimentos mv INNER JOIN PRILBR12..CabecMovCBL CD ON mv.IdCabec=CD.Id
			   where 
			   mv.Id not in (select id from PRILBR12F..Movimentos)
			   /*AND   Ano='2019' */
			   --and
			   --IdCabec not in 	(select @List) 
			   order by mv.id, mv.diario, mv.NumDiario, mv.Linha

	set @cur=@cur+1
	select count(*) from  PRILBR12F..Movimentos
	
END

--1959821
	select count(*) from  PRILBR12..Movimentos --1960432

--Tratar os registos com linhas nos movimentos mas sem cabeçalho

drop table if exists #tmp_Movimentos ;
drop table if exists #tmp_MovimentosSemCabec ;
select * into #tmp_Movimentos from  PRILBR12..Movimentos where IdCabec not in (select id from  PRILBR12..CabecMovCBL nolock ) ;

select 
	tmp1.IdCabec as tmpIDCabec, tmp1.Id as tmpId, tmp1.conta as tmpConta, tmp1.Valor as tmpValor, tmp1.Natureza as tmpNatureza ,tmp1.mes as tmpMes, tmp1.dia as tmpDia, tmp1.Diario as tmpDiario, tmp1.NumDiario as tmpNumDiario, tmp1.NumDoc as tmpNumDoc,
	mv.Id as PriMov_Orig_ID, mv.conta, mv.Valor, mv.Natureza ,  mv.mes, mv.dia, mv.Diario, mv.NumDiario,mv.NumDoc
	into #tmp_MovimentosSemCabec
	from #tmp_Movimentos tmp1 
	left outer join PRILBR12..Movimentos mv 
		on tmp1.Documento=mv.Documento and tmp1.NumDoc=mv.NumDoc and tmp1.Ano=mv.Ano and tmp1.Conta=mv.Conta and tmp1.Valor=mv.Valor and tmp1.Natureza=mv.Natureza 
		and tmp1.Id<>mv.Id ; --devolve registos duplicados 


INSERT INTO [PRILBR12F]..[CabecMovCBL]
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
		
		from #tmp_Movimentos  tp2  where IdCabec in (select distinct tmpIDCabec from #tmp_MovimentosSemCabec) and tp2.IdCabec not in (select id from PRILBR12F..CabecMovCBL)
		and IdCabec<>'83EE88EA-32EC-11EE-9C20-5065F331F12F' --registio esta duplicado avaliar depois
		

					select top (10) * from PRILBR12..CabecMovCBL 
					select * from #tmp_Movimentos
					select * from PRILBR12f..CabecMovCBL where TipoLancamento='000' and ano='2022' and diario='99' and NumDiario ='120001'
						--Msg 2627, Level 14, State 1, Line 910
						--Violation of UNIQUE KEY constraint 'CabecMovCBL02'. Cannot insert duplicate key in object 'dbo.CabecMovCBL'. The duplicate key value is (000, 2022, 99, 120001).