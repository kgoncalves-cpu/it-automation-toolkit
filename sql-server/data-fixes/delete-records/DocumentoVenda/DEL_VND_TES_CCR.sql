/***************************************************************************************************************************************
***************************************************************************************************************************************
***************************************************************************************************************************************
ELIMINAR DOCUMENTOS DE VENDAS E SEUS RASTROS EM TESOURARIA, CONTAS CORRENTES E MOVIMENTOS CONTABILIDADE
AUTOR: KEVIN GONÇALVES
UTILIZAR COM CAUTELA E RESPONSABILIDADE
***************************************************************************************************************************************
***************************************************************************************************************************************
****************************************************************************************************************************************/

/****************************************************************************************************************************************
				0. SELECIONAR O ID DO DOUMENTO ALVO
****************************************************************************************************************************************/

SELECT Id,* FROM CabecDoc WHERE NumDoc='372' AND Serie='2025' AND TipoDoc='FR'
--8A4610CD-1173-11F1-937E-901B0EA225B4


/****************************************************************************************************************************************
				1. ELIMINAR REGISTROS EM LinhasDocStatus
****************************************************************************************************************************************/
SELECT * FROM LinhasDocStatus
	WHERE IdLinhasDoc IN 
	(SELECT ID FROM LinhasDoc WHERE IdCabecDoc IN 
		(SELECT Id FROM CabecDoc WHERE NumDoc='372' AND Serie='2025' AND TipoDoc='FR'))
/*
IdLinhasDoc	Quantidade	QuantReserv	QuantTrans	EstadoTrans	Estrategia	Fechado	VersaoUltAct	QuantCopiada	eGAR_APADocCodeID	EstadoIMO	Observacoes
3DBC21E7-1174-11F1-937E-901B0EA225B4	20	0	0	P	NULL	0	0x000000000047C07C	0	NULL	0	NULL
3DBC21E8-1174-11F1-937E-901B0EA225B4	1	0	0	P	NULL	0	0x000000000047C07D	0	NULL	0	NULL
3DBC21E9-1174-11F1-937E-901B0EA225B4	0	0	0	P	NULL	0	0x000000000047C07B	0	NULL	0	NULL

*/

DELETE FROM LinhasDocStatus
	WHERE IdLinhasDoc IN 
	(SELECT ID FROM LinhasDoc WHERE IdCabecDoc IN 
		(SELECT Id FROM CabecDoc WHERE NumDoc='372' AND Serie='2025' AND TipoDoc='FR'))


/****************************************************************************************************************************************
			2. ELIMINAR REGISTROS EM LinhasDoc
****************************************************************************************************************************************/
SELECT * FROM LinhasDoc 
	WHERE IdCabecDoc='8A4610CD-1173-11F1-937E-901B0EA225B4'
/*
NumLinha	Artigo	Desconto1	Desconto2	Desconto3	TaxaIva	CodIva	Quantidade	PCM	PrecUnit	RegimeIva	Data	TipoLinha	Seccao	Armazem	MovSTK	FactorConv	NumLinhaSTKGerada	DataSaida	DescontoComercial	Formula	VariavelA	VariavelB	VariavelC	QntFormula	Comissao	Lote	PrecoLiquido	Vendedor	IntrastatPautal	IntrastatMassaLiq	IntrastatRegiao	IntrastatValorLiq	Descricao	SujeitoRetencao	VersaoUltAct	IdCabecDoc	Id	Unidade	DataEntrega	IdHistorico	Arred	Devolucao	PCMDevolucao	ContaCBL	CCustoCBL	AnaliticaCBL	FuncionalCBL	OrganicaCBL	ContaOrcamCBL	ObraID	ClasseID	SubEmpID	CategoriaID	DifPCMedio	PercIvaDedutivel	IvaNaoDedutivel	Ecotaxa	Localizacao	IdLinhaPai	ModuloOrigemCopia	IdLinhaOrigemCopia	TaxaRecargo	PercIncidenciaIVA	TotalIliquido	TotalDA	TotalDC	TotalDF	TotalRecargo	TotalIva	TipoCustoPrevisto	CustoPrevisto	Margem	PercentagemMargem	TipoAuto	AutoID	IDB2BLinhaOrig	B2BNumLinhaOrig	CodIvaEcotaxa	TaxaIvaEcotaxa	TotalEcotaxa	CDU_LinVar1	CDU_LinVar2	CDU_LinVar3	CDU_LinVar4	CDU_LinVar5	CDU_LinVar1ENC	CDU_LinVar2ENC	CDU_LinVar3ENC	CDU_LinVar4ENC	CDU_LinVar5ENC	IntrastatPaisOrigem	IvaRegraCalculo	MotivoEstorno	IDLinhaEstorno	EstadoPendente	CodIvaIEC	TaxaIvaIEC	TotalIEC	ValorIEC	ItemId	ItemCod	ItemDesc	TipoOperacao	WBSItem	AlternativaGPR	BaseIncidencia	BaseCalculoIncidencia	RegraCalculoIncidencia	MoedaDocOrig	CambioDocOrig	CambioMBaseDocOrig	CambioMAltDocOrig	DifCambioMAlt	DifCambioMBase	DifArredondamentoMAlt	DifArredondamentoMBase	EstadoAdi	Ano	Selo	IncidenciaIS	ValorIS	ContratoID	ValorLiquidoDesconto	IvaValorDesconto	ProcessoID	CDU_UnidadeAlternativa	CDU_QuantidadeAlternativa	CDU_FactorConversaoAlternativa	NumCompromisso	FonteFinancCBL	ActividadeCBL	ProgMedidaCBL	ClassEcon	Processo	LinhaProcesso	AcertoProcesso	ValorProcessoComIva	NumEstado	ValorAnoN	ValorAnoN1	ValorAnoN2	ValorAnoN3	ValorAnoN4	ValorAnoNSeg	VariacaoCusto	EstadoOrigem	EstadoDestino	IDReserva	CustoMercadoriasMBase	CustoMercadoriasMAlt	VariacaoCustoMBase	VariacaoCustoMAlt	TotalIvaInversaoSujPassivo	CDU_QtdBonus	PrestacaoId	CDU_Observacoes
2	VD2504.M	47	0	0	15	15	20	420,64489	848,7	1	2025-12-31 20:26:50.000	10	1	A2	S	1	0	2025-12-31 20:26:50.000	7978	NULL	0	0	0	0	0	<L01>	7823	NULL	NULL	0	NULL	0	Luvas de Exame em Latex sem pó (M	0	0x000000000047C07A	8A4610CD-1173-11F1-937E-901B0EA225B4	3DBC21E7-1174-11F1-937E-901B0EA225B4	UN	NULL	NULL	2	0	0	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	0	100	0	0	A2	NULL	NULL	NULL	0	100	15801	7978	0	0	0	1173	0	0	0	0	NULL	NULL	NULL	0	NULL	0	0	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	0	NULL	NULL	NULL	NULL	0	0	0	NULL	NULL	NULL	NULL	NULL	NULL	0	0	0	NULL	0	0	0	0	0	0	0	NULL	0	NULL	0	0	NULL	0	0	NULL	NULL	0	0	NULL	NULL	NULL	NULL	NULL	NULL	0	0	0	0	0	0	0	0	0	0	NULL	DISP	NULL	NULL	8413.0000000000	76.3000000000	0.0000000000	0.0000000000	0	0	NULL	NULL
3	NULL	0	0	0	0	00	1	0	154	1	2025-12-31 20:26:50.000	51	1	NULL	NULL	0	0	2025-12-31 20:26:50.000	0	NULL	0	0	0	0	0	<L01>	154	NULL	NULL	0	NULL	0	serviço entrega	0	0x000000000047C079	8A4610CD-1173-11F1-937E-901B0EA225B4	3DBC21E8-1174-11F1-937E-901B0EA225B4	NULL	NULL	NULL	NULL	0	0	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	0	100	0	0	NULL	NULL	NULL	NULL	0	100	154	0	0	0	0	0	0	0	0	0	NULL	NULL	NULL	0	NULL	0	0	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	0	NULL	NULL	NULL	NULL	0	0	0	NULL	NULL	NULL	NULL	NULL	NULL	0	0	0	NULL	0	0	0	0	0	0	0	NULL	0	NULL	0	0	NULL	0	0	NULL	NULL	0	0	NULL	NULL	NULL	NULL	NULL	NULL	0	0	0	0	0	0	0	0	0	0	NULL	NULL	NULL	NULL	0.0000000000	0.0000000000	0.0000000000	0.0000000000	0	0	NULL	NULL
1	NULL	0	0	0	0	NULL	0	0	0	1	2025-12-31 20:26:50.000	60	1	NULL	NULL	0	0	2025-12-31 20:26:50.000	0	NULL	0	0	0	0	0	<L01>	0	NULL	NULL	0	NULL	0	FP N.º382/2025 de 18/12/2025 12:50:00	0	0x000000000047C077	8A4610CD-1173-11F1-937E-901B0EA225B4	3DBC21E9-1174-11F1-937E-901B0EA225B4	NULL	NULL	NULL	NULL	0	0	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	0	0	0	0	NULL	NULL	NULL	NULL	0	0	0	0	0	0	0	0	0	0	0	0	NULL	NULL	NULL	0	NULL	0	0	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	0	NULL	NULL	NULL	NULL	0	0	0	NULL	NULL	NULL	NULL	NULL	NULL	0	0	0	NULL	0	0	0	0	0	0	0	NULL	0	NULL	0	0	NULL	0	0	NULL	NULL	0	0	NULL	NULL	NULL	NULL	NULL	NULL	0	0	0	0	0	0	0	0	0	0	NULL	NULL	NULL	NULL	0.0000000000	0.0000000000	0.0000000000	0.0000000000	0	0	NULL	NULL

*/

DELETE FROM LinhasDoc 
	WHERE IdCabecDoc='8A4610CD-1173-11F1-937E-901B0EA225B4'


/****************************************************************************************************************************************
			3. ELIMINAR REGISTROS EM LinhasRascunhos
****************************************************************************************************************************************/
SELECT * FROM LinhasDocRascunhos 
	WHERE IdCabecDoc='8A4610CD-1173-11F1-937E-901B0EA225B4'
-- Sem registos


/****************************************************************************************************************************************
			4. ELIMINAR REGISTROS EM Historico
****************************************************************************************************************************************/
SELECT * FROM Historico 
	WHERE NumDoc='372' AND Serie='2025' AND TipoDoc='FR'
/**
Modulo	TipoEntidade	Entidade	TipoDoc	NumDoc	NumDocint	DataDoc	DataVenc	DataLiq	ValorTotal	ValorDesconto	ModoPag	CondPag	Vendedor	Moeda	Cambio	NumAvisos	TipoConta	Impresso	NumPrestacao	DifCambio	Filial	Serie	MoedaDaUEM	DifArredondamento	NumAceite	Conta	TotalIva	CodIva	Diario	NumDiario	ContraValor	EntidadeRemessa	MoedaConta	CambioMoedaConta	TaxaJuro	Comissao	Plafond	Percentagem	ImpostoSelo	ImpostoSeloLivrancas	Portes	Postecipado	MovContab	EstadoActual	DataUltimaActualizacao	Avalista	NumContribAvalista	NIB	ContaAmortizacao	ValorAmortizacao	EfectuaRegularizacoes	RespCobranca	Utilizador	Posto	TotalAdiantamentosCC	Texto	NumTransferencia	PercentagemRetencao	ValorRetencao	TipoContaDestino	TransferenciaEstado	TipoEntidadeDestino	EntidadeDestino	VersaoUltAct	Id	IdDoc	DataExtracto	ContaCBL	DataIntroducao	Origem	AnoCBL	IdGDOC	ValorOrig	IdHistOrig	TipoEncargo	EstadoCBLEntidade	ObraID	RegimeIva	LocalOperacao	DE_IL	CambioMBase	CambioMAlt	CorreccaoMonetaria	ValorRetencaoGarantia	DifArredondamentoMAlt	IdCabecMovCbl	TotalRecargo	ContaDomiciliacao	NumRemessa	TipoMov	TipoLancamento	EntidadeComercial	TipoEntidadeComercial	IdLinhaDoc	Descricao	IdMovCBL	ItemId	RegimeIvaReembolsos	EspacoFiscal	TipoOperacao	WBSItem	Estorno	CambioADataDoc	DifCambioMAlt	IdCessao	IdPlano	NumPagamento	TrataIvaCaixa	IvaIndiferido	IdDocB2B	B2BTrataTrans	B2BEnvioNaGravacao	ATDocCodeID	PercentagemCativacao	TipoTerceiro	Anulado	ContratoFactoring	NumContribuinte	DocEnviadoEmail	DataEnviadoEmail
V	C	C00051	FR	372	372	2025-12-31 20:26:50.000	2026-01-30 10:26:50.000	2025-12-31 00:00:00.000	9150	0	DEP	2	NULL	CVE	1	0	CCC	0	1	0	000	2025	0	0	NULL	NULL	1173	NULL	NULL	NULL	0	NULL	NULL	0	0	0	0	0	0	0	0	0	0	NULL	2026-02-24 10:48:38.000	NULL	NULL	NULL	NULL	0	0	NULL	Crismyriam.carvalho	NULL	0	NULL	0	0	0	NULL	0	NULL	NULL	0x000000000047C093	CF43634B-1176-11F1-937E-901B0EA225B4	8A4610CD-1173-11F1-937E-901B0EA225B4	2025-12-31 20:26:50.000	NULL	2025-12-31 20:26:50.000	0	NULL	NULL	0	NULL	0	0	NULL	NULL	0	NULL	1	110,265	0	0	0	NULL	0	NULL	0	NULL	000	C00051	C	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	0	0	0	NULL	NULL	NULL	0	0	NULL	0	0	NULL	NULL	NULL	0	NULL	260362824	0	NULL

*/
DELETE FROM Historico 
	WHERE NumDoc='372' AND Serie='2025' AND TipoDoc='FR'


/****************************************************************************************************************************************
			5. ELIMINAR REGISTROS EM CabecDocStatus
****************************************************************************************************************************************/
SELECT * FROM CabecDocStatus 
	WHERE IdCabecDoc='8A4610CD-1173-11F1-937E-901B0EA225B4'

/*
IdCabecDoc	DocImp	MovContab	MovImobilizado	Estado	LigacaoCBLLote	EstadoCBLEntidade	Anulado	Fechado	VersaoUltAct	EstadoIEC	DataImp	ATTrataTrans	ATDocCodeID	MotivoAnulacao	DataAnulacao	UtilizadorAnulacao	CalculoManual	ExportadoSAFTAuditoria	MotivoEmissao	DescricaoMotivoEmissao	OcultaCargaDescarga	DocEnviadoEmail	DataEnviadoEmail
8A4610CD-1173-11F1-937E-901B0EA225B4	1	0	0	P	0	0	0	0	0x000000000047C0AD	NULL	2026-02-24 10:49:44.983	0	NULL	NULL	NULL	NULL	0	0	NULL	NULL	0	0	NULL
*/
DELETE FROM CabecDocStatus 
	WHERE IdCabecDoc='8A4610CD-1173-11F1-937E-901B0EA225B4'


/****************************************************************************************************************************************
			6. ELIMINAR REGISTROS EM CabecDocExtended
****************************************************************************************************************************************/
SELECT * FROM CabecDocExtended 
	WHERE IdCabecDoc='8A4610CD-1173-11F1-937E-901B0EA225B4'
/*
IdCabecDoc	TipoEntidadeTransporte	EntidadeTransporte	TransportePropriaEntidade	VersaoUltAct	Template	ATCUD	RefCodFiscalDocOrig
8A4610CD-1173-11F1-937E-901B0EA225B4	NULL	NULL	0	0x000000000047C08A	NULL	NULL	NULL
*/
DELETE FROM CabecDocExtended 
	WHERE IdCabecDoc='8A4610CD-1173-11F1-937E-901B0EA225B4'


/****************************************************************************************************************************************
			7. ELIMINAR REGISTROS EM CabecDocTaxFree
****************************************************************************************************************************************/
SELECT * FROM CabecDocTaxFree 
	WHERE IdCabecDoc='8A4610CD-1173-11F1-937E-901B0EA225B4'
/*
8A4610CD-1173-11F1-937E-901B0EA225B4	0	NULL	NULL	0	0	0	2001-01-01 00:00:00.000	NULL	NULL

*/
DELETE FROM CabecDocTaxFree 
	WHERE IdCabecDoc='8A4610CD-1173-11F1-937E-901B0EA225B4'


/****************************************************************************************************************************************
			8. ELIMINAR REGISTROS EM CabecDocRascunhos
****************************************************************************************************************************************/
SELECT * FROM CabecDocRascunhos 
	WHERE NumDoc='372' AND Serie='2025' AND TipoDoc='FR'
-- Sem Registos

/****************************************************************************************************************************************
			9. ELIMINAR REGISTROS EM LigacaoMaquinasFiscais
****************************************************************************************************************************************/
SELECT * FROM LigacaoMaquinasFiscais 
	WHERE IdCabecOrig='8A4610CD-1173-11F1-937E-901B0EA225B4'
/*
IdCabecDoc='8A4610CD-1173-11F1-937E-901B0EA225B4'
*/
DELETE FROM LigacaoMaquinasFiscais 
	WHERE IdCabecOrig='8A4610CD-1173-11F1-937E-901B0EA225B4'


/****************************************************************************************************************************************
			10. ELIMINAR REGISTROS EM CabecDoc
****************************************************************************************************************************************/
SELECT * FROM CabecDoc 
	WHERE ID='8A4610CD-1173-11F1-937E-901B0EA225B4'
/*
Data	Zona	Entidade	TipoDoc	NumDoc	CondPag	DescPag	TotalMerc	TotalIva	TotalDesc	TotalOutros	ModoExp	ModoPag	UtilizaMoradaAltEntrega	MoradaAltEntrega	Seccao	RegimeIva	Moeda	Cambio	Requisicao	DataVencimento	LocalCarga	HoraCarga	LocalDescarga	HoraDescarga	Matricula	Filial	Serie	MoedaDaUEM	Arredondamento	ArredondamentoIva	IntrastatNatA	IntrastatNatB	IntrastatCondEnt	IntrastatModoTransp	IntrastatPorto	Diario	NumDiario	DataUltimaActualizacao	RespCobranca	NumContribuinte	Nome	Morada	Localidade	CodPostal	CodPostalLocalidade	Utilizador	Posto	DocsOriginais	Observacoes	PercentagemRetencao	TotalRetencao	DataCarga	DataDescarga	TipoOperacao	VersaoUltAct	Id	IdCabecTesouraria	TipoEntidade	DescEntidade	Responsavel	Referencia	FluxoDocumental	AnoCBL	IdGDOC	ObraID	IdCabecEstorno	IdDocB2B	LocalOperacao	TotalEcotaxa	DE_IL	CambioMBase	CambioMAlt	IDDiarioCaixa	TipoEntidadeEntrega	EntidadeEntrega	NomeEntrega	MoradaEntrega	LocalidadeEntrega	CodPostalEntrega	CodPostalLocalidadeEntrega	IdCabecMovCbl	TotalRecargo	TotalRetencaoGarantia	Grupo	Origem	OrigemPOS	Versao	IDAvenca	ContaDomiciliacao	Distrito	DistritoEntrega	CDU_CabVar1	CDU_CabVar2	CDU_CabVar3	CDU_CabVar4	CDU_CabVar5	CDU_CabVar1ENC	CDU_CabVar2ENC	CDU_CabVar3ENC	CDU_CabVar4ENC	CDU_CabVar5ENC	IntrastatRegEstatistico	Morada2	TipoLancamento	TipoEntidadeFac	EntidadeFac	NomeFac	MoradaFac	Morada2Fac	LocalidadeFac	CodigoPostalFac	LocalidadeCodigoPostalFac	NumContribuinteFac	DistritoFac	EntidadeDescarga	TotalIEC	DataGravacao	PendentePorLinha	Assinatura	VersaoAssinatura	RegimeIvaReembolsos	EspacoFiscal	Morada2Entrega	IdOportunidade	NumProposta	PaisFac	Pais	RefDocOrig	Certificado	IdDocOrigem	ModuloOrigem	WBSItem	B2BTrataTrans	B2BEnvioNaGravacao	CambioADataDoc	PaisEntrega	MoradaCarga	Morada2Carga	LocalidadeCarga	CodPostalCarga	CodPostalLocalidadeCarga	DistritoCarga	PaisCarga	CAE	Resumo	IDRegularizacao	TotalIS	TrataIvaCaixa	ContratoID	Documento	RefTipoDocOrig	RefSerieDocOrig	TotalDocumento	CertificadoRecuperacao	MargemDoc	CDU_CodigoLocalizacao	TipoFiscal	PercentagemCativacao	ServContinuados	TipoTerceiro	Desatualizado	DataHoraCarga	DataHoraDescarga	LastIndexDate	ValorEntregue	CriadoPor	EstadoIM
2025-12-31 20:26:50.000	NULL	C00051	FR	372	2	0	15801	1173	7978	154	NULL	DEP	0	NULL	1	1	CVE	1	NULL	2026-01-30 10:26:50.000	N/ Morada	NULL	V/ Morada	NULL	NULL	000	2025	0	0	0	NULL	NULL	NULL	NULL	NULL	NULL	0	2026-02-24 10:48:38.000	NULL	260362824	CLINICA ODONTO - ESTOMATOLOGICA ERNESTO RODOLFO MENDES BARBOSA, SOCIEDADE UNIPESSOAL, LDA	Largo Europa,14- Achada S.Antonio,Praia-Cabo Verde	MORADA	NULL	NULL	Crismyriam.carvalho	NULL	NULL	NULL	0	0	NULL	NULL	NULL	0x000000000047C0A7	8A4610CD-1173-11F1-937E-901B0EA225B4	NULL	C	0	NULL	NULL	NULL	0	NULL	NULL	NULL	NULL	0	0	NULL	1	110,265	NULL	C	C00051	NULL	Largo Europa,14- Achada S.Antonio,Praia-Cabo Verde	MORADA	NULL	NULL	NULL	0	0	NULL	NULL	0	09.03	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	000	C	C00051	CLINICA ODONTO - ESTOMATOLOGICA ERNESTO RODOLFO MENDES BARBOSA SOCIEDADE UNIPESSOAL LDA	Largo Europa,14- Achada S.Antonio,Praia-Cabo Verde	NULL	MORADA	NULL	NULL	260362824	NULL	C00051	0	2026-02-24 10:49:01.000	0	CV1251231267188390000320200000037209052988091	NULL	0	0	NULL	NULL	NULL	CV	CV	NULL	NULL	NULL	NULL	NULL	0	0	0	CV	Santiago	NULL	Palmarejo * Av. Santiago	NULL	NULL	NULL	NULL	NULL	0	NULL	0	0	NULL	FR 2025/372	NULL	NULL	9150	NULL	0	NULL	NULL	0	0	NULL	0	2026-02-24 10:50:00.000	NULL	NULL	9150	Crismyriam.carvalho	NULL
*/
DELETE FROM CabecDoc 
	WHERE ID='8A4610CD-1173-11F1-937E-901B0EA225B4'


/****************************************************************************************************************************************
			11. ELIMINAR REGISTROS EM LinhasTesourariaRubricas
****************************************************************************************************************************************/
SELECT * FROM LinhasTesourariaRubricas 
	WHERE IdLinhasTesouraria IN (
		SELECT Id FROM LinhasTesouraria WHERE IdDocOriginal='8A4610CD-1173-11F1-937E-901B0EA225B4')
/*
Id	IdLinhasTesouraria	Rubrica	Valor	Observacao	VersaoUltAct
CF436354-1176-11F1-937E-901B0EA225B4	CF436351-1176-11F1-937E-901B0EA225B4	71-VENDAS-MN	9150	NULL	0x000000000047C0A4

*/
DELETE FROM LinhasTesourariaRubricas 
	WHERE IdLinhasTesouraria IN (
		SELECT Id FROM LinhasTesouraria 
			WHERE IdDocOriginal='8A4610CD-1173-11F1-937E-901B0EA225B4') /* erro IdLinhasTesouraria em dbo.LinhasTesourariaRubricas*/


/****************************************************************************************************************************************
			12. ELIMINAR REGISTROS EM LinhasTesouraria
****************************************************************************************************************************************/
SELECT * FROM LinhasTesouraria 
	WHERE IdDocOriginal='8A4610CD-1173-11F1-937E-901B0EA225B4'
/*
Id	IdCabecTesouraria	Linha	ContaDestino	Movim	Descricao	DtMov	DtValor	Numero	Rubrica	PreDatado	SerieCheques	Moeda	Cambio	MoedaDaUEM	Arredondamento	Credito	Debito	Natureza	Juro	BalcaoCheque	IdMovimentosBancos	IdAplicacoes	TipoEntidade	Entidade	Emitido	IdTransferencia	IdChequeOrigem	VersaoUltAct	ObraID	ClasseID	SubEmpID	CategoriaID	CambioMBase	CambioMAlt	MovimentoDividido	ComissaoMB	Hora	ContaCBL	CCustoCBL	AnaliticaCBL	FunctionalCBL	CustoBancario	CobrarCusto	Selo	Iva	ValorPendente	ValorDebitado	ValorIva	IdDocOriginal	IdLinhaLiq	ItemId	ItemCod	ItemDesc	WBSItem	Quantidade	ValorIS	AnoCBL	IncidenciaIS	IdMovCBL	Comissao
CF436351-1176-11F1-937E-901B0EA225B4	CF436350-1176-11F1-937E-901B0EA225B4	1	BIA	TRB	FR Nº372	2025-12-31 00:00:00.000	2026-01-02 00:00:00.000	NULL	71-VENDAS-MN	0	NULL	CVE	1	0	0	0	9150	D	0	BI	CF436352-1176-11F1-937E-901B0EA225B4	NULL	C	C00051	0	NULL	NULL	0x000000000047C0A3	NULL	NULL	NULL	NULL	1	110,265	0	0	1900-01-01 10:49:01.000	NULL	NULL	NULL	NULL	0	0	NULL	NULL	0	NULL	0	8A4610CD-1173-11F1-937E-901B0EA225B4	NULL	NULL	NULL	NULL	NULL	0	0	0	0	NULL	0
*/
DELETE FROM LinhasTesouraria 
	WHERE IdDocOriginal='8A4610CD-1173-11F1-937E-901B0EA225B4'


/****************************************************************************************************************************************
			13. ELIMINAR REGISTROS EM ExtractoRubricas
****************************************************************************************************************************************/
SELECT * FROM ExtractoRubricas 
	WHERE IdMovimentosBancos IN (
		SELECT Id FROM MovimentosBancos 
			WHERE TipoDocOriginal='FR' AND NumDocOriginal='372' AND SerieOriginal='2025') 
/*
Id	IdMovimentosBancos	Rubrica	Valor	VersaoUltAct
CF436353-1176-11F1-937E-901B0EA225B4	CF436352-1176-11F1-937E-901B0EA225B4	71-VENDAS-MN	9150	0x000000000047C0A0

*/
DELETE FROM ExtractoRubricas 
	WHERE IdMovimentosBancos IN (
		SELECT Id FROM MovimentosBancos 
			WHERE TipoDocOriginal='FR' AND NumDocOriginal='372' AND SerieOriginal='2025')



/****************************************************************************************************************************************
			14. ELIMINAR REGISTROS EM MovimentosBancos
****************************************************************************************************************************************/
SELECT TipoDocOriginal,NumDocOriginal,Id,* FROM MovimentosBancos 
	WHERE TipoDocOriginal='FR' AND NumDocOriginal='372' AND SerieOriginal='2025'
/*
TipoDocOriginal	NumDocOriginal	Conta	Rubrica	Movim	Valor	Entidade	DtMov	DtValor	DtRecon	SerieCheques	Obsv	Estado	TipoMov	BalcaoCheque	Emitido	Juro	Modulo	TipoEntidade	Numero	Retencao	FilialOriginal	SerieOriginal	TipoDocOriginal	NumDocOriginal	Hora	Utilizador	Posto	Descricao	ComissaoMB	VersaoUltAct	OutroMov	IdExportacaoPS2	Id	IdMovimentosBancos	IdReconciliacoes	IdTalaoDeposito	AnoCBL	IdDiarioCaixa	IdTransferencia	IdChequeOrigem	ObraID	IdLinhasExtractoBancario	ReconciliadoPorExtracto	ClasseID	SubEmpID	CategoriaID	CambioMBase	CambioMAlt	ResultadoAgrupamento	MovimentoDividido	ContaCBL	CCustoCBL	AnaliticaCBL	FunctionalCBL	IdTEServicosBancarios	NumLinhaPS2	TipoLancamentoOrigem	CustoBancario	CobrarCusto	Selo	Iva	ValorPendente	ValorDebitado	DataIntroducao	WBSItem	NIBExportaPS2	IdMovCBL	Comissao
FR	372	BIA	71-VENDAS-MN	TRB	9150	C00051	2025-12-31 00:00:00.000	2026-01-02 00:00:00.000	NULL	NULL	Documento de VendaFR 2025/372	1	D	BI	0	0	V	C	NULL	0	000	2025	FR	372	1900-01-01 10:49:01.000	Crismyriam.carvalho	NULL	FR Nº372	0	0x000000000047C09F	0	NULL	CF436352-1176-11F1-937E-901B0EA225B4	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	0	NULL	NULL	NULL	1	110,265	0	0	NULL	NULL	NULL	NULL	NULL	NULL	000	0	0	NULL	NULL	0	NULL	2025-12-31 20:26:50.000	NULL	NULL	NULL	0

*/
DELETE FROM MovimentosBancos 
	WHERE TipoDocOriginal='FR' AND NumDocOriginal='372' AND SerieOriginal='2025' --ERROR FK IdMovimentosBancos table "dbo.ExtractoRubricas"



/****************************************************************************************************************************************
			15. ELIMINAR REGISTROS EM CabecTesouraria
****************************************************************************************************************************************/
SELECT IdDocOriginal,* FROM CabecTesouraria 
	WHERE  IdDocOriginal='8A4610CD-1173-11F1-937E-901B0EA225B4'
/*
IdDocOriginal	Id	Filial	TipoDoc	Serie	NumDoc	ContaOrigem	ContaDestino	ValorNumerario	Data	Hora	Entidade	TipoEntidade	TotalDebito	TotalCredito	DocImp	MovContab	AnoCBL	Diario	NumDiario	CaixaPosto	Observacoes	Utilizador	DataUltimaActualizacao	IdDocOriginal	ModuloOriginal	AgrupaMovimentos	Numero	Moeda	Cambio	MoedaDaUEM	ValorMovimento	NDiasAPL	TaxaJuroAPL	JuroCalculadoAPL	RetencaoAPL	TaxaRetencaoAPL	IdGDOC	MovBalancTrfCheques	IdDiarioFecho	VersaoUltAct	ObraID	ClasseID	SubEmpID	CategoriaID	CambioMBase	CambioMAlt	IDDiarioCaixa	IdCabecMovCbl	IdTEServicosBancarios	TipoLancamento	TotalIva	DataIntroducao	WBSItem	DocEnviadoEmail	DataEnviadoEmail
8A4610CD-1173-11F1-937E-901B0EA225B4	CF436350-1176-11F1-937E-901B0EA225B4	000	MOV	2025	1280	BIA	NULL	0	2025-12-31 00:00:00.000	NULL	C00051	C	9150	0	0	0	0	NULL	0	NULL	Documento de VendaFR 2025/372	Crismyriam.carvalho	2026-02-24 10:49:04.097	8A4610CD-1173-11F1-937E-901B0EA225B4	V	0	NULL	CVE	1	0	0	0	0	0	0	0	NULL	NULL	NULL	0x000000000047C09B	NULL	NULL	NULL	NULL	1	110,265	NULL	NULL	NULL	000	0	2025-12-31 20:26:50.000	NULL	0	NULL

*/
DELETE FROM CabecTesouraria 
	WHERE  IdDocOriginal='8A4610CD-1173-11F1-937E-901B0EA225B4'



/****************************************************************************************************************************************
			16. ELIMINAR REGISTROS EM LinhasLiq
****************************************************************************************************************************************/
SELECT * FROM LinhasLiq 
	WHERE TipoDocOrig='FR' AND NumDocOrig='372' AND SerieOrig='2025'
/*
TipoEntidade	Entidade	TipoDoc	NumDoc	DataDoc	ValorOrig	ValorRec	ValorPend	ValorDesconto	ModuloOrig	TipoDocOrig	NumDocOrig	NumDocOrigInt	NumPrestacao	PendenteGerado	Filial	Serie	FilialOrig	SerieOrig	ValorRecMoedaOrig	ValorDescMoedaOrig	Estado	TipoConta	MoedaDocOrig	CambioDocOrig	ContaBNCOrig	MoedaDaUEMDocOrig	NumTransferencia	ValorRetencao	VersaoUltAct	Id	IdCabLiq	DifArredondamento	DifCambio	TransfereEntidade	ContaCBL	TipoOrig	CambioMBaseDocOrig	CambioMAltDocOrig	CorreccaoMonetaria	ValorRetencaoPendente	ValorRetencaoGarantia	ValorRetencaoGarantiaPendente	IdHistorico	DifArredondamentoMAlt	ValorRetRecMoedaOrig	ValorRetGarRecMoedaOrig	ObraId	IdMovCBLOrig	WBSItem	CambioMBaseLiq	CambioMAltLiq	CambioLiq	DifCambioMAlt	DataCobranca	ObservacoesSEPA	Mandato	ContaDomiciliacao	Financiada	AssinaturaDocOrig
C	C00051	VDR	511	2025-12-31 00:00:00.000	9150	9150	0	0	V	FR	372	372	1	0	000	2025	000	2025	9150	0	PEN	CCC	CVE	1	NULL	0	0	0	0x000000000047C0AA	CF43634D-1176-11F1-937E-901B0EA225B4	CF43634E-1176-11F1-937E-901B0EA225B4	0	0	0	NULL	P	1	110,265	0	0	0	0	CF43634B-1176-11F1-937E-901B0EA225B4	0	0	0	NULL	NULL	NULL	1	110,265	1	0	NULL	NULL	NULL	NULL	0	CV1251231267188390000320200000037209052988091
*/
DELETE FROM LinhasLiq 
	WHERE TipoDocOrig='FR' AND NumDocOrig='372' AND SerieOrig='2025'


/****************************************************************************************************************************************
			17. ELIMINAR REGISTROS EM CabLiqExtended
****************************************************************************************************************************************/
SELECT * FROM CabLiqExtended 
	WHERE IdCabLiq='CF43634E-1176-11F1-937E-901B0EA225B4'
/*
IdCabLiq	ATCUD	VersaoUltAct	ATTrataTrans	RefTipoDocOrig	RefSerieDocOrig	RefDocOrig
CF43634E-1176-11F1-937E-901B0EA225B4	NULL	0x000000000047C090	0	NULL	NULL	NULL

*/
DELETE FROM CabLiqExtended 
	WHERE IdCabLiq='CF43634E-1176-11F1-937E-901B0EA225B4'



/****************************************************************************************************************************************
			18. ELIMINAR REGISTROS EM CabLiq
****************************************************************************************************************************************/
SELECT 
    CL.*
FROM CabLiq CL
WHERE CL.Id IN (
    SELECT LL.IdCabLiq 
    FROM LinhasLiq LL
		WHERE LL.NumDocOrig = 372 
		AND LL.SerieOrig = '2025' 
		AND LL.TipoDocOrig = 'FR'
)
SELECT * FROM CabLiq 
	WHERE Id='CF43634E-1176-11F1-937E-901B0EA225B4'
/*
TipoEntidade	Entidade	TipoDoc	NumDoc	DataDoc	ValorRec	ValorDesconto	Impresso	TipoConta	Moeda	DifCambio	MovContab	MovGesconta	Cambio	Filial	Serie	MoedaDaUEM	DifArredondamento	TaxaJuro	Comissao	Plafond	Percentagem	ImpostoSelo	ImpostoSeloLivrancas	Portes	Postecipado	Diario	NumDiario	DataUltimaActualizacao	ContaAmortizacao	ValorAmortizacao	EfectuaRegularizacoes	ModoPag	DocLiq	Conta	Balcao	Utilizador	Posto	Observacoes	ValorRetencao	TipoContaDestino	TipoEntidadeDestino	EntidadeDestino	VersaoUltAct	Id	EstadoDestino	TransferenciaEstado	AnoCBL	IdGDOC	EstadoCBLEntidade	FolhaVenc	IdGuiaReceita	CambioMBase	CambioMAlt	CorreccaoMonetaria	ValorRetencaoGarantia	DifArredondamentoMAlt	IdCabecMovCbl	ObraId	NumRemessa	GeradoMagnetico	DataMagnetico	FormatoMagnetico	MantemEntidadePendentes	TipoLancamento	DeduzLiquidaIVA	DataIntroducao	WBSItem	Estorno	DifCambioMAlt	IdCessao	SAFTTipoDocumento	MotivoEstorno	MoradaAlt	B2BTrataTrans	IDDocB2B	EntidadeFinanceira	B2BEnvioNaGravacao	Financiada	Assinatura	Documento	ATTrataTrans	Anulado	DataAnulacao	UtilizadorAnulacao	TipoTerceiroDestino	ContratoFactoring	DocEnviadoEmail	DataEnviadoEmail
C	C00051	VDR	511	2025-12-31 00:00:00.000	9150	0	0	C	CVE	0	0	0	1	000	2025	0	0	0	0	0	0	0	0	0	0	NULL	0	2026-02-24 10:49:03.477	NULL	0	0	DEP	NULL	NULL	NULL	Crismyriam.carvalho	NULL	NULL	0	NULL	NULL	NULL	0x000000000047C094	CF43634E-1176-11F1-937E-901B0EA225B4	NULL	0	0	NULL	0	0	NULL	1	110,265	0	0	0	NULL	NULL	0	0	NULL	NULL	0	000	0	2025-12-31 00:00:00.000	NULL	0	0	NULL	NULL	NULL	NULL	NULL	NULL	NULL	0	0	NULL	VDR 2025/511	0	0	NULL	NULL	NULL	NULL	0	NULL

*/
DELETE FROM CabLiq 
	WHERE Id='CF43634E-1176-11F1-937E-901B0EA225B4'


/****************************************************************************************************************************************
			19. ELIMINAR REGISTROS EM Historico
****************************************************************************************************************************************/
SELECT * FROM Historico 
	WHERE IdDoc='CF43634E-1176-11F1-937E-901B0EA225B4'	--======= ATENÇÃO!!!========= Historico.IdDoc É A FK CabLiq.Id 
SELECT * FROM Historico 
	WHERE Descricao= 'VDR 2025/511'
SELECT * FROM Pendentes 
	WHERE /*NumDoc='372' AND Serie='2025' AND */ TipoDoc='FR'
-- Sem Registos

/****************************************************************************************************************************************
			20. ATUALIZAR NUMERADOR Documento
			ATENÇÃO!!!! ESTE PASSO SÓ FOI EXECUTADO PORQUE O DOCUMENTO REMOVIDO ERA O ÚLTIMO DOCUMENTO DA SÉRIE
****************************************************************************************************************************************/
SELECT * FROM SeriesVendas 
	WHERE Serie= '2025' AND TipoDoc='fr'
	
UPDATE SeriesVendas 
	SET Numerador = 371 WHERE Serie= '2025' AND TipoDoc='fr'