/*

    OpenDBDiff 0.13.0.191
    https://github.com/OpenDBDiff/OpenDBDiff

    Script created by P07-NADIA-HPDSK\user on 26/11/2024 at 12:21:08.

    Created on:  P07-NADIA-HPDSK
    Source:      PRIDBR10FIN on P07-NADIA-HPDSK\LP915SQL2019
    Destination: PRITBR08 on P07-NADIA-HPDSK\LP915SQL2019

    ### This script performs actions to change the Destination schema to the Source schema. ###

*/

USE [PRITBR08]
GO

ALTER PROCEDURE [dbo].[CBL_DIAGNOSTICO_RE_INDEXACAO]
(
	@RestricaoTipoLanc	nvarchar(100),
	@AnoI				int,
	@MesI				int,
	@AnoF				int,
	@MesF				int         
)
AS
BEGIN

DECLARE @indice			int
DECLARE @indiceCabec	int
DECLARE @Erro			bit
DECLARE @strSQL			varchar(200)

	SET NOCOUNT ON

	SET @Erro = 0
	
	CREATE TABLE #TL(TipoLancamento varchar(3))  
	
	SET @strSQL = 'INSERT INTO #TL SELECT TipoLancamento FROM TiposLancamento M '
	IF LEN(@RestricaoTipoLanc) > 0 
		SET @strSQL = @strSQL + ' WHERE ' + @RestricaoTipoLanc
	
	EXEC (@strSQL)
	
	SELECT TOP 1 @Indice = C.Indice
	FROM CabecMovCbl C WITH(NOLOCK)
	INNER JOIN #TL ON C.TipoLancamento = #TL.TipoLancamento
	WHERE CAST(C.Ano AS varchar(4)) + RIGHT('00' + CAST(C.Mes AS varchar(2)), 2)
	BETWEEN CAST(@AnoI AS varchar(4)) + RIGHT('00' + CAST(@MesI AS varchar(2)), 2)
	AND CAST(@AnoF AS varchar(4)) + RIGHT('00' + CAST(@MesF AS varchar(2)), 2)
	ORDER BY C.TipoLancamento, C.Mes, C.Dia, C.DataCriacao, C.Indice

	DECLARE processes_cursor CURSOR
		FORWARD_ONLY READ_ONLY
	FOR

	SELECT C.Indice
	  FROM CabecMovCbl C WITH(NOLOCK)
	 INNER JOIN #TL ON C.TipoLancamento = #TL.TipoLancamento
     WHERE CAST(C.Ano AS varchar(4)) + RIGHT('00' + CAST(C.Mes AS varchar(2)), 2) 
			BETWEEN CAST(@AnoI AS varchar(4)) + RIGHT('00' + CAST(@MesI AS varchar(2)), 2) 
				AND	CAST(@AnoF AS varchar(4)) + RIGHT('00' + CAST(@MesF AS varchar(2)), 2)
     ORDER BY C.TipoLancamento, C.Mes, C.Dia, C.DataCriacao, C.Indice

	OPEN processes_cursor
	FETCH NEXT FROM processes_cursor INTO @indiceCabec

	WHILE (@@fetch_status = 0) AND (@Erro = 0)
	BEGIN
		IF @Indice <> @IndiceCabec
			SET @Erro = 1
		ELSE
		BEGIN
			SET @Indice = @Indice + 1
			FETCH NEXT FROM processes_cursor INTO @indiceCabec
		END
	END

	CLOSE processes_cursor
	DEALLOCATE processes_cursor

	SELECT 1 AS Erro WHERE @Erro = 1
END
GO
ALTER PROCEDURE [dbo].[COP_Precos_CompCategoriaUpdate]
	@SPType	int = 0,
	@CompCatId	int = -1 output,
	@ParentId	int = -1,
	@CompTipoId	int = -1,
	@Tipo		int = 0, 
	@Codigo		nvarchar (48) = '',
	@Desig		nvarchar (100) = ''
AS
BEGIN
	DECLARE @IDObjeto AS UNIQUEIDENTIFIER
	DECLARE @IDObjetoPai AS UNIQUEIDENTIFIER

	IF @SPType = 1			/* -=- Insert -=- */
	BEGIN

		SET @IDObjeto = NEWID()

		INSERT INTO COP_Precos_Objetos (ID,Tipo,Codigo,Desig,DesigLonga,TipoValor)
								VALUES (@IDObjeto, 0, @Codigo, @Desig, @Desig, 0)


		SET @CompCatId = SCOPE_IDENTITY()

		SELECT @IDObjetoPai = ID FROM COP_Precos_Objetos WHERE ObjetoId = @ParentId

		IF @IDObjetoPai IS NOT NULL
		BEGIN

			INSERT INTO COP_Precos_Estrutura (ID,ObjetoID,ImportId,Posicao)
			                          VALUES (NEWID(),@IDObjetoPai,@IDObjeto,0)
		
		END

	END

	ELSE IF @SPType = 2		/* -=- Update -=- */
	BEGIN

		UPDATE COP_Precos_Objetos
		   SET Codigo = @Codigo
		, Desig = @Desig
		, DesigLonga = @Desig
		 WHERE ObjetoId = @CompCatId

	END

	ELSE IF @SPType = 3		/* -=- Delete -=- */
	BEGIN

	    SELECT @IDObjeto = ID FROM COP_Precos_Objetos WHERE ObjetoId = @CompCatId

		-- APAGA AS REFERENCIAS À PASTA NA ESTRUTURA
		DELETE FROM COP_Precos_Estrutura_Rendimento
		 WHERE EstruturaID IN (SELECT ID FROM COP_Precos_Estrutura WHERE ImportId = @IDObjeto)

        DELETE FROM COP_Precos_Estrutura WHERE ImportId = @IDObjeto

		-- APAGA A PASTA
		DELETE FROM COP_Precos_Objetos WHERE ObjetoId = @CompCatId

	END
END
GO
ALTER PROCEDURE [dbo].[CBL_EXP_EXTRACTOS_CCUSTOS_SALDOS_ANTERIORES]
(
	@AnoInicial					SMALLINT,
	@MesInicial					SMALLINT,
	@DiaInicial					SMALLINT,
	@MesInicioCBL				SMALLINT,
	@CambioTrabalho				TINYINT,
	@CambioMoedaBase			FLOAT,
	@CambioMoedaAlt				FLOAT,
	@MoedaTrabalho				VARCHAR(3),
	@MoedaBase					VARCHAR(3),
	@MoedaAlternativa			VARCHAR(3),
	@MoedaReferencia			VARCHAR(3),
	@TabelaTemporaria			NVARCHAR(200),
	@RestricaoTLancamento		NVARCHAR(MAX) = '',
	@RestricaoCentro			NVARCHAR(MAX) = '',
	@RestricaoMoeda				NVARCHAR(MAX) = '',
	@RestricaoContaOrigem       NVARCHAR(MAX) = '',
	@RestricaoGrupoCentro		NVARCHAR(MAX) = '',
	@RestricaoGrupoConta		NVARCHAR(MAX) = '',
	@ContasSemMovimentos		BIT = 0,
	@MTrabDecArredonda			SMALLINT,
	@SentidoCambios				BIT = 0,
	@FiltroRascunho				TINYINT = 0,
	@IncluirEstornados		    BIT = 1
)
AS
	
BEGIN
	--@AnoInicial, @MesInicial, @DiaInicial: Data inicial a partir do qual serão listados os movimentos;
	--@MesInicioCBL : Mês início da CBL
	--@CambioTrabalho: Cambio de trabalho: 0 - Actual, 1 - Historico, no caso de não se visualizar os valores ao câmbio histórico este valor deve ser zero				
	--@CambioMoedaBase: Câmbio da Moeda Base;				
	--@CambioMoedaAlt: Câmbio da Moeda Alternativa;			
	--@@MoedaTrabalho: Identificador da moeda de trabalho;
	--@MoedaBase: Identificador da moeda base;
	--@MoedaAlternativa: Identificador da moeda de alternativa;
	--@MoedaReferencia: Identificador da moeda de referência;
	--@TabelaTemporaria: Nome da tabela temporária;
	--@RestricaoTLancamento: Restrição do Tipo de Lançamento;
	--@RestricaoCentro: Restrição do Centro;
	--@RestricaoMoeda: Restrição da Moeda;
	--@RestricaoContaOrigem: Restrição da Conta Origem;
	--@ContasSemMovimentos: 0 - devlve apenas contas movimentadas;  1 - devolve contas sem movimento ;
	--@MTrabDecArredonda: Casas decimais para arredondamento da Moeda de trabalho
	--@SentidoCambios: indica o sentido dos cambios (directo ou indirecto)
	--@FiltroRascunho: Indica como serão tratados os documentos de rascunho. Valores possíveis: 0 - Todos os documentos, 1 - Apenas rascunhos, 2 - Não incluir rascunhos
	--@IncluirEstornados: Indica se deve ou não trazer documentos estornados e de estorno.
	
	SET NOCOUNT ON
	
	DECLARE @strSQL						NVARCHAR(MAX),
			@strSQLWhere				NVARCHAR(MAX),
			@strFiltrosJoin				NVARCHAR(MAX),
			@strMesCivil				NVARCHAR(200),
			@strAnoCivil				NVARCHAR(200),
			@strJoin					NVARCHAR(6),
			@camposSelect				NVARCHAR(MAX),
			@strSqlSelectValor			NVARCHAR(200),
			@strSQLEstorno				NVARCHAR(500)
	
	-- LIMPA A TABELA COM DADOS DA SESSÃO ANTERIOR
	EXEC STD_DropTempTable @TabelaTemporaria

	---- CONTAS SEM VALORES
	IF @ContasSemMovimentos = 1
		SET @strJoin = 'LEFT '
	ELSE
		SET @strJoin = 'INNER '
			
	-- MAPEAMENTO DAS DATAS
	IF @MesInicioCBL <> 1
	BEGIN
		SET @strMesCivil = 'dbo.CBL_MapeiaMesContabilisticoMesCivil('+ STR(@MesInicioCBL,2) +',M.Mes)'
		SET @strAnoCivil = 'dbo.CBL_MapeiaMesContabilisticoAnoCivil('+ @strMesCivil + ', ' + STR(@MesInicioCBL,2) +',M.Ano)'
	END 
	ELSE
	BEGIN 
		SET @strMesCivil = 'M.Mes'
		SET @strAnoCivil = 'M.Ano'
	END 
	

	-- Devolve Campo Valor 
	SET @strSqlSelectValor = dbo.CBL_Extracto_DaCampoValor(@CambioTrabalho,@CambioMoedaBase,@CambioMoedaAlt,@MoedaTrabalho,@MoedaBase,@MoedaAlternativa,@MoedaReferencia,@MTrabDecArredonda,@SentidoCambios)

	
	-- CAMPOS SELECT
	SET @camposSelect = ' M.TipoLancamento,P.Centro,P.Descricao, ' + CHAR(13) +
						' CAST(SUM(CASE M.Natureza WHEN ''D'' THEN '+ @strSqlSelectValor +' ELSE 0 END) AS MONEY) AS Debito, ' + CHAR(13) +
						' CAST(SUM(CASE M.Natureza WHEN ''C'' THEN '+ @strSqlSelectValor +' ELSE 0 END) AS MONEY) AS Credito,  ' + CHAR(13) +
						' CAST(ABS(SUM(CASE M.Natureza WHEN ''D'' THEN '+ @strSqlSelectValor +' ELSE 0 END) - ' +
						'          SUM(CASE M.Natureza WHEN ''C'' THEN '+ @strSqlSelectValor +' ELSE 0 END)) AS MONEY) AS Saldo,'  + CHAR(13) +
						' CAST(SUM(CASE M.Natureza WHEN ''D'' THEN M.ValorOrigem ELSE 0 END) AS MONEY) AS DebitoMOrigem, ' + CHAR(13) +
						' CAST(SUM(CASE M.Natureza WHEN ''C'' THEN M.ValorOrigem ELSE 0 END) AS MONEY) AS CreditoMOrigem,  ' + CHAR(13) +
						' CAST(ABS(SUM(CASE M.Natureza WHEN ''D'' THEN M.ValorOrigem ELSE 0 END) - ' +
						'          SUM(CASE M.Natureza WHEN ''C'' THEN M.ValorOrigem ELSE 0 END)) AS MONEY) AS SaldoMOrigem ' 

-- ## QUERY PRINCIPAL ##
	SET @strSQL =	'SELECT ' +  @camposSelect

-- ## JOINS : Filtros aplicado a Movimentos devem vir no JOIN para o LEFT JOIN devolver registos sem movimentos ##

	-- Apenas Rascunhos 
	IF @FiltroRascunho = 1 
		SET @strFiltrosJoin = ' M.Rascunho = 1 AND ' + CHAR(13) 
	ELSE 
		-- Sem Rascunhos
		IF @FiltroRascunho = 2 
			SET @strFiltrosJoin = ' M.Rascunho = 0 AND ' + CHAR(13) 
		-- Todos os documentos
		ELSE
			SET @strFiltrosJoin = ''

	SET @strFiltrosJoin = @strFiltrosJoin +
						  ' M.Ano = P.Ano AND M.Conta = P.Centro ' + CHAR(13) +
						  ' AND M.TipoConta = ''O''' + CHAR(13) +
						  ' AND (M.Ano * 10000 + M.Mes * 100 + M.Dia) >= (' + LTRIM(@AnoInicial) + ' * 10000 + 1) ' + CHAR(13) +
						  ' AND (M.Ano * 10000 + M.Mes * 100 + M.Dia) < (' + LTRIM(@AnoInicial) + ' * 10000 + ' + LTRIM(@MesInicial) + ' * 100 + ' + LTRIM(@DiaInicial) + ') ' + CHAR(13)
						  
	-- RESTRIÇÕES DO TIPO DE LANÇAMENTO
	IF LEN(@RestricaoTLancamento) > 0 
		SET @strFiltrosJoin = @strFiltrosJoin + ' AND ' + @RestricaoTLancamento + CHAR(13) 
		
	-- RESTRIÇÕES DA MOEDA
	IF LEN(@RestricaoMoeda) > 0 
		SET @strFiltrosJoin = @strFiltrosJoin + ' AND ' + @RestricaoMoeda + CHAR(13) 	

	-- RESTRIÇÕES DA CONTA ORIGEM
	IF LEN(@RestricaoContaOrigem) > 0 
		SET @strFiltrosJoin = @strFiltrosJoin + ' AND ' + @RestricaoContaOrigem + CHAR(13) 

	-- RESTRIÇÕES TIPO DE AFECTAÇÃO
	IF @MoedaTrabalho = @MoedaAlternativa AND @CambioTrabalho = 1
		BEGIN
			SET @strFiltrosJoin = @strFiltrosJoin + ' AND (M.TipoAfectacao IN (0,2)) '
		END
	ELSE
		BEGIN
			SET @strFiltrosJoin = @strFiltrosJoin + ' AND (M.TipoAfectacao IN (0,1,NULL)) '
		END

	-- RESTRIÇÃO PARA OS DOCUMENTOS DE ABERTURA/ TODOS OS DOCUMENTOS
	--Vai sempre somar o saldo de abertura para o cálculo dos saldos anteriores
	SET @strFiltrosJoin = @strFiltrosJoin + ' AND (M.Mes <> 0 OR (M.Ano = ' + CONVERT(varchar,@AnoInicial, 112) + ' AND M.Mes = 0)) '

	IF @IncluirEstornados = 0
		SET @strSQLEstorno = ' AND Cab.IDEstorno IS NULL '
	ELSE
		SET @strSQLEstorno = ''
	
	SET @strSQL = @strSQL + 'INTO ' + @TabelaTemporaria + CHAR(13) +
							' FROM PlanoCentros P (NOLOCK)' + CHAR(13) +
							@RestricaoGrupoCentro + CHAR(13) +
							@strJoin + ' JOIN V_MovimentosCBL M ' + CHAR(13) +
							@RestricaoGrupoConta + CHAR(13) +
							' ON ' + @strFiltrosJoin + CHAR(13) +
							@strJoin + ' JOIN V_CabecMovCBL Cab ON M.IDCabec = Cab.ID ' + @strSQLEstorno + CHAR(13) +
							@strJoin + ' JOIN Moedas (NOLOCK) ON Moedas.Moeda = M.Moeda ' + CHAR(13) 

	-- ## CLÁUSULA WHERE : Filtros aplicado a PlanoCentros devem vir no WHERE por causa do LEFT JOIN ##
	SET @strSQLWhere =	'WHERE P.Ano = ' + CONVERT(VARCHAR,@AnoInicial, 4) + CHAR(13) +
						'  AND P.TipoConta = ''M''' + CHAR(13)
	
	-- RESTRIÇÕES DO CENTRO
	IF LEN(@RestricaoCentro) > 0 
		SET @strSQLWhere = @strSQLWhere + ' AND ' + @RestricaoCentro + CHAR(13) 

	-- ## INSERE NA TABELA TEMPORARIA ##	
	SET @strSQL = @strSQL + @strSQLWhere + CHAR(13) +
				 ' GROUP BY  M.TipoLancamento, P.Centro, P.Descricao ' + CHAR(13) +
				 ' ORDER BY  M.TipoLancamento, P.Centro' 
	EXECUTE (@strSQL)	
	
END
GO
ALTER PROCEDURE [dbo].[CBL_EXP_EXTRACTOS_CONTA_SALDOS_ANTERIORES]
(
	@AnoInicial					SMALLINT,
	@MesInicial					SMALLINT,
	@DiaInicial					SMALLINT,
	@MesInicioCBL				SMALLINT,
	@CambioTrabalho				TINYINT,
	@CambioMoedaBase			FLOAT,
	@CambioMoedaAlt				FLOAT,
	@MoedaTrabalho				VARCHAR(3),
	@MoedaBase					VARCHAR(3),
	@MoedaAlternativa			VARCHAR(3),
	@MoedaReferencia			VARCHAR(3),
	@TabelaTemporaria			NVARCHAR(200),
	@RestricaoTLancamento		NVARCHAR(MAX) = '',
	@RestricaoConta				NVARCHAR(MAX) = '',
	@RestricaoMoeda				NVARCHAR(MAX) = '',
	@RestricaoGrupoConta		NVARCHAR(MAX) = '',
	@ContasSemMovimentos		BIT = 0,
	@MTrabDecArredonda			SMALLINT,
	@SentidoCambios				BIT = 0,
	@FiltroRascunho				TINYINT = 0,
	@IncluirEstornados		    BIT = 1
)
AS
	
BEGIN
	--@AnoInicial, @MesInicial, @DiaInicial: Data inicial a partir do qual serão listados os movimentos;
	--@MesInicioCBL : Mês início da CBL
	--@CambioTrabalho: Cambio de trabalho: 0 - Actual, 1 - Historico, no caso de não se visualizar os valores ao câmbio histórico este valor deve ser zero				
	--@CambioMoedaBase: Câmbio da Moeda Base;				
	--@CambioMoedaAlt: Câmbio da Moeda Alternativa;			
	--@@MoedaTrabalho: Identificador da moeda de trabalho;
	--@MoedaBase: Identificador da moeda base;
	--@MoedaAlternativa: Identificador da moeda de alternativa;
	--@MoedaReferencia: Identificador da moeda de referência;
	--@TabelaTemporaria: Nome da tabela temporária;
	--@RestricaoTLancamento: Restrição do Tipo de Lançamento;
	--@RestricaoConta: Restrição da Conta;
	--@RestricaoMoeda: Restrição da Moeda;
	--@ContasSemMovimentos: 0 - devlve apenas contas movimentadas;  1 - devolve contas sem movimento ;
	--@MTrabDecArredonda: Casas decimais para arredondamento da Moeda de trabalho
	--@SentidoCambios: indica o sentido dos cambios (directo ou indirecto)
	--@FiltroRascunho: Indica como serão tratados os documentos de rascunho. Valores possíveis: 0 - Todos os documentos, 1 - Apenas rascunhos, 2 - Não incluir rascunhos
	--@IncluirEstornados: Indica se deve ou não trazer documentos estornados e de estorno.
	
	SET NOCOUNT ON
	
	DECLARE @strSQL						NVARCHAR(MAX),
			@strSQLWhere				NVARCHAR(MAX),
			@strFiltrosJoin				NVARCHAR(MAX),
			@strMesCivil				NVARCHAR(200),
			@strAnoCivil				NVARCHAR(200),
			@strDiarioAbertura			NVARCHAR(10),
			@strJoin					NVARCHAR(6),
			@camposSelect				NVARCHAR(MAX),
			@strSqlSelectValor			NVARCHAR(200),
			@strSQLEstorno				NVARCHAR(500)
	
	-- LIMPA A TABELA COM DADOS DA SESSÃO ANTERIOR
	EXEC STD_DropTempTable @TabelaTemporaria

	-- CONTAS SEM VALORES
	IF @ContasSemMovimentos = 1
		SET @strJoin = 'LEFT '
	ELSE
		SET @strJoin = 'INNER '
			
	-- MAPEAMENTO DAS DATAS
	IF @MesInicioCBL <> 1
	BEGIN
		SET @strMesCivil = 'dbo.CBL_MapeiaMesContabilisticoMesCivil('+ STR(@MesInicioCBL,2) +',M.Mes)'
		SET @strAnoCivil = 'dbo.CBL_MapeiaMesContabilisticoAnoCivil('+ @strMesCivil + ', ' + STR(@MesInicioCBL,2) +',M.Ano)'
	END 
	ELSE
	BEGIN 
		SET @strMesCivil = 'M.Mes'
		SET @strAnoCivil = 'M.Ano'
	END 
	
	-- Devolve Campo Valor 
	SET @strSqlSelectValor = dbo.CBL_Extracto_DaCampoValor(@CambioTrabalho,@CambioMoedaBase,@CambioMoedaAlt,@MoedaTrabalho,@MoedaBase,@MoedaAlternativa,@MoedaReferencia,@MTrabDecArredonda,@SentidoCambios)	
	
	-- CAMPOS SELECT
	SET @camposSelect = ' M.TipoLancamento, P.Conta, ' + CHAR(13) +
						' (SELECT TOP 1 Descricao FROM PlanoContas (NOLOCK) WHERE Conta = P.Conta AND Ano = ' + CONVERT(VARCHAR,@AnoInicial, 4) + ') As Descricao, ' + CHAR(13) + --,M.Moeda
						' CAST(SUM(CASE M.Natureza WHEN ''D'' THEN '+ @strSqlSelectValor +' ELSE 0 END) AS money) AS Debito, ' + CHAR(13) +
						' CAST(SUM(CASE M.Natureza WHEN ''C'' THEN '+ @strSqlSelectValor +' ELSE 0 END) AS money) AS Credito,  ' + CHAR(13) +
						' CAST(ABS(SUM(CASE M.Natureza WHEN ''D'' THEN '+ @strSqlSelectValor +' ELSE 0 END) - ' +
						'          SUM(CASE M.Natureza WHEN ''C'' THEN '+ @strSqlSelectValor +' ELSE 0 END)) AS money) AS Saldo,'  + CHAR(13) +
						' CAST(SUM(CASE M.Natureza WHEN ''D'' THEN M.ValorOrigem ELSE 0 END) AS money) AS DebitoMOrigem, ' + CHAR(13) +
						' CAST(SUM(CASE M.Natureza WHEN ''C'' THEN M.ValorOrigem ELSE 0 END) AS money) AS CreditoMOrigem,  ' + CHAR(13) +
						' CAST(ABS(SUM(CASE M.Natureza WHEN ''D'' THEN M.ValorOrigem ELSE 0 END) - ' +
						'          SUM(CASE M.Natureza WHEN ''C'' THEN M.ValorOrigem ELSE 0 END)) AS money) AS SaldoMOrigem '
						

-- ## QUERY PRINCIPAL ##
	SET @strSQL =	'SELECT ' +  @camposSelect
		
-- ## JOINS : Filtros aplicado a Movimentos devem vir no JOIN para o LEFT JOIN devolver registos sem movimentos ##

	-- Apenas Rascunhos 
	IF @FiltroRascunho = 1 
		SET @strFiltrosJoin = ' M.Rascunho = 1 AND ' + CHAR(13) 
	ELSE 
		-- Sem Rascunhos
		IF @FiltroRascunho = 2 
			SET @strFiltrosJoin = ' M.Rascunho = 0 AND ' + CHAR(13) 
		-- Todos os documentos
		ELSE
			SET @strFiltrosJoin = ''

	SET @strFiltrosJoin = @strFiltrosJoin +
						  ' M.Ano = P.Ano AND M.Conta = P.Conta ' + CHAR(13) +
						  ' AND (M.TipoConta IN (''F'',''A'')) ' + CHAR(13) +
						  ' AND (M.Ano * 10000 + M.Mes * 100 + M.Dia) >= (' + LTRIM(@AnoInicial) + ' * 10000 + 1) ' + CHAR(13) +
						  ' AND (M.Ano * 10000 + M.Mes * 100 + M.Dia) < (' + LTRIM(@AnoInicial) + ' * 10000 + ' + LTRIM(@MesInicial) + ' * 100 + ' + LTRIM(@DiaInicial) + ') ' + CHAR(13)
						  
	-- RESTRIÇÕES DO TIPO DE LANÇAMENTO
	IF LEN(@RestricaoTLancamento) > 0 
		SET @strFiltrosJoin = @strFiltrosJoin + ' AND ' + @RestricaoTLancamento + CHAR(13) 
		
	-- RESTRIÇÕES DA MOEDA
	IF LEN(@RestricaoMoeda) > 0 
		SET @strFiltrosJoin = @strFiltrosJoin + ' AND ' + @RestricaoMoeda + CHAR(13) 
	
	-- RESTRIÇÕES TIPO DE AFECTAÇÃO
	IF @MoedaTrabalho = @MoedaAlternativa AND @CambioTrabalho = 1
		BEGIN
			SET @strFiltrosJoin = @strFiltrosJoin + ' AND (M.TipoAfectacao IN (0,2)) '
		END
	ELSE
		BEGIN
			SET @strFiltrosJoin = @strFiltrosJoin + ' AND (M.TipoAfectacao IN (0,1,NULL)) '
		END
		
	-- RESTRIÇÃO PARA OS DOCUMENTOS DE ABERTURA/ TODOS OS DOCUMENTOS
	--Vai sempre somar o saldo de abertura para o cálculo dos saldos anteriores
	SET @strFiltrosJoin = @strFiltrosJoin + ' AND (M.Mes <> 0 OR (M.Ano = ' + CONVERT(varchar,@AnoInicial, 112) + ' AND M.Mes = 0)) '
	
	IF @IncluirEstornados = 0
		SET @strSQLEstorno = ' AND Cab.IDEstorno IS NULL '
	ELSE
		SET @strSQLEstorno = ''
	
	SET @strSQL = @strSQL + ' INTO ' + @TabelaTemporaria + CHAR(13) +
							' FROM PlanoContas P (NOLOCK)' + CHAR(13) +
							@RestricaoGrupoConta + CHAR(13) +
							@strJoin + ' JOIN V_MovimentosCBL M ON ' + @strFiltrosJoin + CHAR(13) +
							@strJoin + ' JOIN V_CabecMovCBL Cab ON M.IDCabec = Cab.ID ' + @strSQLEstorno + CHAR(13) +
							@strJoin + ' JOIN Moedas (NOLOCK) ON Moedas.Moeda = M.Moeda ' + CHAR(13) 

	-- ## CLÁUSULA WHERE : Filtros aplicado a PlanoContas devem vir no WHERE por causa do LEFT JOIN ##
	SET @strSQLWhere =	'WHERE P.Ano = ' + CONVERT(VARCHAR,@AnoInicial, 4) + CHAR(13) +
						' AND P.TipoConta = ''M''' + CHAR(13)

	-- RESTRIÇÕES DA CONTA
	IF LEN(@RestricaoConta) > 0 
		SET @strSQLWhere = @strSQLWhere + ' AND ' + @RestricaoConta + CHAR(13) 

-- ## INSERE NA TABELA TEMPORARIA ##	
	SET @strSQL = @strSQL + @strSQLWhere + CHAR(13) +
				 ' GROUP BY M.TipoLancamento, P.Conta ' + CHAR(13) +  --,M.Moeda
				 ' ORDER BY M.TipoLancamento, P.Conta ' 
	EXECUTE (@strSQL)	

END
GO
--  
-- [COP_Precos_TrabalhoUpdate] - Update, Insert and Delete data in table Precos_Trabalho.  
--    

ALTER PROCEDURE [dbo].[COP_Precos_TrabalhoUpdate]  @SPType			int = 0,
	@TrabalhoId		int = -1 output,
	@TrabCatId		int = -1,
	@Codigo			nvarchar (48) = '',
	@Desig			nvarchar (300) = '',
	@Un				nvarchar (5) = NULL,
	@ObservacaoId	int = -1, 
    @DesigLonga		varchar (4000) = '',
    @BC3ImportDate	datetime = null,
    @BC3Propriedade	nvarchar (50) = ''
AS  
BEGIN  
	DECLARE @IDObjeto AS UNIQUEIDENTIFIER
	DECLARE @IDObjetoPai AS UNIQUEIDENTIFIER

	IF @SPType = 1			/* -=- Insert -=- */
	BEGIN
		SET @IDObjeto = NEWID()

		INSERT INTO COP_Precos_Objetos (ID,Tipo,Codigo,Desig,DesigLonga,Un,ObservacaoId,TipoValor)
								VALUES (@IDObjeto, 5, @Codigo, @Desig, @DesigLonga, @Un, @ObservacaoId,0)


		SET @TrabalhoId = SCOPE_IDENTITY()

		SELECT @IDObjetoPai = ID FROM COP_Precos_Objetos WHERE ObjetoId = @TrabCatId

		IF @IDObjetoPai IS NOT NULL
		BEGIN

			INSERT INTO COP_Precos_Estrutura (ID,ObjetoID,ImportId,Posicao)
			                          VALUES (NEWID(),@IDObjetoPai,@IDObjeto,0)
		
		END
	END

	ELSE IF @SPType = 2		/* -=- Update -=- */
	BEGIN

		UPDATE COP_Precos_Objetos
		   SET Codigo = @Codigo
		, Desig = @Desig
		, Un = @Un
		, ObservacaoId = @ObservacaoId
		, DesigLonga = @DesigLonga
		 WHERE ObjetoId = @TrabalhoId

	END

	ELSE IF @SPType = 3		/* -=- Delete -=- */
	BEGIN
	    SELECT @IDObjeto = ID FROM COP_Precos_Objetos WHERE ObjetoId = @TrabalhoId

		-- APAGA AS REFERENCIAS DO RECURSO NA ESTRUTURA
		DELETE FROM COP_Precos_Estrutura_Rendimento
		 WHERE EstruturaID IN (SELECT ID FROM COP_Precos_Estrutura WHERE ImportId = @IDObjeto)

        DELETE FROM COP_Precos_Estrutura WHERE ImportId = @IDObjeto

		-- APAGA O RECURSO
		DELETE FROM COP_Precos_Objetos WHERE ObjetoId = @TrabalhoId
	END  

END
GO
ALTER PROCEDURE [dbo].[COP_Precos_TrabCategoriaUpdate]
	@SPType		int = 0,
	@TrabCatId	int = -1 output,
	@ParentId	int = -1,
	@Codigo		nvarchar (48) = '',
	@Desig		nvarchar (300) = ''
AS 
	DECLARE @IDObjeto AS UNIQUEIDENTIFIER
	DECLARE @IDObjetoPai AS UNIQUEIDENTIFIER

	IF @SPType = 1			/* -=- Insert -=- */
	BEGIN
		SET @IDObjeto = NEWID()

		INSERT INTO COP_Precos_Objetos (ID,Tipo,Codigo,Desig,DesigLonga,TipoValor)
								VALUES (@IDObjeto, 5, @Codigo, @Desig, @Desig,0)


		SET @TrabCatId = SCOPE_IDENTITY()

		SELECT @IDObjetoPai = ID FROM COP_Precos_Objetos WHERE ObjetoId = @ParentId

		IF @IDObjetoPai IS NOT NULL
		BEGIN

			INSERT INTO COP_Precos_Estrutura (ID,ObjetoID,ImportId,Posicao)
			                          VALUES (NEWID(),@IDObjetoPai,@IDObjeto,0)
		
		END
	END

	ELSE IF @SPType = 2		/* -=- Update -=- */
	BEGIN

		UPDATE COP_Precos_Objetos
		   SET Codigo = @Codigo
		, Desig = @Desig
		, DesigLonga = @Desig
		 WHERE ObjetoId = @TrabCatId

	END

	ELSE IF @SPType = 3		/* -=- Delete -=- */
	BEGIN

	    SELECT @IDObjeto = ID FROM COP_Precos_Objetos WHERE ObjetoId = @TrabCatId

		-- APAGA AS REFERENCIAS À PASTA NA ESTRUTURA
		DELETE FROM COP_Precos_Estrutura_Rendimento
		 WHERE EstruturaID IN (SELECT ID FROM COP_Precos_Estrutura WHERE ImportId = @IDObjeto)

        DELETE FROM COP_Precos_Estrutura WHERE ImportId = @IDObjeto

		-- APAGA A PASTA
		DELETE FROM COP_Precos_Objetos WHERE ObjetoId = @TrabCatId

	END
GO
ALTER PROCEDURE [dbo].[COP_Precos_TrabFactorUpdate]
	@SPType			int = 0,
	@TrabFactorId	int = -1 output,
	@TrabalhoId		int = -1,
	@Desig			nvarchar (75) = '',
	@Factor			decimal (30,10) = 0
AS 
	IF @SPType = 1			/* -=- Insert -=- */
		BEGIN
			DECLARE @MaxId int
			SELECT @MaxId = ISNULL(MAX(TrabFactorId),0)+1
			FROM Precos_TrabFactor
			INSERT INTO Precos_TrabFactor
			(TrabFactorId, TrabalhoId, Desig, Factor)
			VALUES (@MaxId, @TrabalhoId, @Desig, @Factor)
			SET @TrabFactorId = @MaxId
		END
	ELSE IF @SPType = 2		/* -=- Update -=- */
		BEGIN
			UPDATE Precos_TrabFactor
			SET TrabalhoId = @TrabalhoId
			, Desig = @Desig
			, Factor = @Factor
			WHERE TrabFactorId = @TrabFactorId
		END
	ELSE IF @SPType = 3		/* -=- Delete -=- */
		BEGIN
			DELETE FROM Precos_TrabFactor
			WHERE TrabFactorId = @TrabFactorId
		END
GO
--  
-- [COP_Precos_TrabItemRendUpdate] - Update, Insert and Delete data in table Precos_TrabItemRend.  
--    

ALTER PROCEDURE [dbo].[COP_Precos_TrabItemRendUpdate]  @SPType		int = 0,
	@TrabItemRendId	int = -1 output,
	@TrabItemId		int = -1,
	@ZonaId			int = -1,
	@Rendimento		DECIMAL(30,10) = 0  
AS  
BEGIN  
	DECLARE @IDEstrutura AS UNIQUEIDENTIFIER

	SELECT @IDEstrutura = ID FROM COP_Precos_Estrutura WHERE EstruturaId = @TrabItemId

	IF @IDEstrutura IS NOT NULL
	BEGIN
		IF @SPType = 1			/* -=- Insert -=- */
		BEGIN

			INSERT INTO COP_Precos_Estrutura_Rendimento (ID,EstruturaID,ZonaId,Rendimento)
												 VALUES (NEWID(),@IDEstrutura,@ZonaId,@Rendimento)

			SET @TrabItemRendId = SCOPE_IDENTITY()

		END

		ELSE IF @SPType = 2		/* -=- Update -=- */
		BEGIN

			UPDATE COP_Precos_Estrutura_Rendimento
			   SET EstruturaID = @IDEstrutura
				, ZonaId = @ZonaId
				, Rendimento = @Rendimento
			 WHERE EstruturaRendimentoId = @TrabItemRendId

		END

		ELSE IF @SPType = 3		/* -=- Delete -=- */
		BEGIN

			DELETE FROM COP_Precos_Estrutura_Rendimento
			 WHERE EstruturaRendimentoId = @TrabItemRendId

		END  
	END

	ELSE
		SET @TrabItemRendId = NULL
END
GO
--  
-- [COP_Precos_TrabItemUpdate] - Update, Insert and Delete data in table Precos_TrabItem  
--    

ALTER PROCEDURE [dbo].[COP_Precos_TrabItemUpdate]  @SPType	int = 0,
	@TrabItemId	int = -1 output,
	@TrabalhoId	int = -1,
	@Tipo		int = -1,
	@ImportId	int = -1,
	@Posicao	int = 0
AS  
BEGIN  
    DECLARE @IDObjetoPai AS UNIQUEIDENTIFIER	
	DECLARE @IDObjeto AS UNIQUEIDENTIFIER		
	DECLARE @IDEstrutura AS UNIQUEIDENTIFIER
		
	SELECT @IDObjetoPai = ID FROM COP_Precos_Objetos WHERE ObjetoId = @TrabalhoId
	SELECT @IDObjeto = ID FROM COP_Precos_Objetos WHERE ObjetoId = @ImportId

	SELECT @IDEstrutura = ID FROM COP_Precos_Estrutura WHERE EstruturaId = @TrabItemId

	IF @IDObjeto IS NOT NULL
	BEGIN

		IF @SPType = 1			/* -=- Insert -=- */
		BEGIN
			INSERT INTO COP_Precos_Estrutura(ID,ObjetoID,ImportId,Posicao)
								      VALUES(NEWID(), @IDObjetoPai, @IDObjeto, @Posicao)

			SET @TrabItemId = SCOPE_IDENTITY()

		END
	
		ELSE IF @SPType = 2		/* -=- Update -=- */
		BEGIN
			UPDATE COP_Precos_Estrutura
			   SET ObjetoID = @IDObjetoPai
				, ImportId = @IDObjeto
				, Posicao  = @Posicao
				WHERE EstruturaId = @TrabItemId
		END
	
		ELSE IF @SPType = 3		/* -=- Delete -=- */
		BEGIN

			DELETE FROM COP_Precos_Estrutura_Rendimento
			 WHERE EstruturaId = @IDEstrutura

			DELETE FROM COP_Precos_Estrutura
			 WHERE EstruturaId = @TrabItemId

		END  
	END
	
	ELSE
		SET @TrabItemId = NULL

END
GO
ALTER PROCEDURE [dbo].[RHP_RepBase_ApagarMesesSubsequentes] @Func AS NVARCHAR(10),@Ano AS SMALLINT,@Mes AS SMALLINT,@Debito AS TINYINT,@NomeTabela AS NVARCHAR(50) 
AS 
BEGIN 
	DECLARE @SQL1 AS NVARCHAR(1000) 

    SET NOCOUNT ON 

    CREATE TABLE #TEMP 
    ( 
		MesFiscal   SMALLINT, 
		AnoFiscal   SMALLINT, 
		Funcionario NVARCHAR(10), 
		Debito      TINYINT, 
		TESTE       SMALLINT 
    ) 

    IF @NomeTabela = 'FuncCCusto' 
    BEGIN 
        INSERT #TEMP 
        SELECT F.MesFiscal, F.AnoFiscal, F.Funcionario, Debito = 0,
			   Teste = (
						SELECT COUNT(IdDocRHPCBL) 
                        FROM MovimentosFuncionarios M 
                        WHERE F.Funcionario = M.Funcionario 
                          AND M.NumPeriodoProcessado = F.MesFiscal 
                          AND F.AnoFiscal = M.Ano
                       ) 
        FROM FuncCCusto F 
        WHERE F.Funcionario = @Func 
          AND F.MesCBL > @Mes 
          AND F.Ano = @Ano 
    END 
    ELSE IF @NomeTabela = 'FuncPlanoFuncional' 
    BEGIN
        INSERT #TEMP 
        SELECT F.MesFiscal, F.AnoFiscal, F.Funcionario, Debito = 0,
			   Teste = (
						SELECT COUNT(IdDocRHPCBL) 
                        FROM MovimentosFuncionarios M 
                        WHERE F.Funcionario = M.Funcionario 
                          AND M.NumPeriodoProcessado = F.MesFiscal 
                          AND F.AnoFiscal = M.Ano
                       ) 
          FROM FuncPlanoFuncional F 
          WHERE  F.Funcionario = @Func 
             AND F.MesCBL > @Mes 
             AND F.Ano = @Ano 
    END 
    ELSE 
    BEGIN 
		INSERT #TEMP 
        SELECT F.MesFiscal, F.AnoFiscal, F.Funcionario, F.Debito,
			   Teste = (
						SELECT COUNT(IdDocRHPCBL) 
                        FROM MovimentosFuncionarios M 
                        WHERE F.Funcionario = M.Funcionario 
                          AND M.NumPeriodoProcessado = F.MesFiscal 
                          AND F.AnoFiscal = M.Ano
                       ) 
        FROM FuncAnalitica F 
        WHERE F.Funcionario = @Func 
          AND F.MesCBL > @Mes 
          AND F.Ano = @Ano 
          AND F.Debito = @Debito 
	END 

	IF @NomeTabela = 'FuncCCusto' OR @NomeTabela = 'FuncPlanoFuncional' 
		SET @SQL1 = 'DELETE F FROM ' + @NomeTabela + ' F INNER JOIN #TEMP T ON F.Funcionario = T.Funcionario AND F.Mesfiscal = T.MesFiscal AND F.AnoFiscal = T.AnoFiscal AND Teste = 0' 
	ELSE 
		SET @SQL1 = 'DELETE F FROM ' + @NomeTabela + ' F INNER JOIN #TEMP T ON F.Funcionario = T.Funcionario AND F.Mesfiscal = T.MesFiscal AND F.AnoFiscal = T.AnoFiscal AND F.Debito = T.Debito AND Teste = 0' 

	EXECUTE SP_EXECUTESQL @SQL1 

	DROP TABLE [#TEMP] 

	SET NOCOUNT OFF 
END
GO
ALTER PROCEDURE [dbo].[COP_RecalcAutos] (
	@ObraID varchar(40)
, @InitialDate datetime
, @Decimals Integer = 2 
) AS 
BEGIN 
    DECLARE @TpObra as nvarchar(1) 
    DECLARE @AutoID as UniqueIdentifier 
    DECLARE @dtDataAuto as datetime 
    DECLARE @QuantAcum as DECIMAL(30,10) 
    DECLARE @QuantAcumExec as DECIMAL(30,10) 
	DECLARE @QuantOrc as DECIMAL(30,10) 
    DECLARE @QuantOrcExec as DECIMAL(30,10) 
    DECLARE @QuantFact as DECIMAL(30,10) 
    DECLARE @QuantFactExec as DECIMAL(30,10) 
    DECLARE @QuantTMenos as DECIMAL(30,10) 
    DECLARE @QuantTMenosExec as DECIMAL(30,10) 
    DECLARE @Fechado as bit
    DECLARE @PU as DECIMAL(30,10) 
    DECLARE @PUExec as DECIMAL(30,10) 
    DECLARE @ValorFactAM as DECIMAL(30,10) 
    DECLARE @ValorFactTM as DECIMAL(30,10) 
    DECLARE @ValorFactExecAM as DECIMAL(30,10) 
    DECLARE @ValorFactExecTM as DECIMAL(30,10) 
    DECLARE @ValorTMenos as DECIMAL(30,10) 
    DECLARE @ValorTMenosExec as DECIMAL(30,10) 
    DECLARE @ItemID AS UniqueIdentifier 
    DECLARE @QuantAM AS DECIMAL(30,10) 
    DECLARE @QuantTM AS DECIMAL(30,10) 
    DECLARE @QuantExecAM AS DECIMAL(30,10) 
    DECLARE @QuantExecTM AS DECIMAL(30,10)
    DECLARE @ValorFactTMenos AS DECIMAL(30,10)
    DECLARE @ValorFactTMenosExec AS DECIMAL(30,10)
    DECLARE @RegistoQuantidades AS Integer
	DECLARE @Facturado BIT

	SELECT @TpObra = Tipo FROM COP_Obras WHERE [ID] = @ObraID 
	
	DECLARE @DecDC SmallINT
	DECLARE @DecDUO SmallINT
	DECLARE @DecDEC SmallINT
	DECLARE @DecDES SmallINT
	DECLARE @DecDI SmallINT
	DECLARE @DecDS SmallINT
	DECLARE @DecDRS SmallINT
	DECLARE @DecDN SmallINT
	DECLARE @DecDD SmallINT

	SELECT  @DecDC = O.DecDC, @DecDUO = O.DecDUO, @DecDEC = O.DecDEC, @DecDES = O.DecDES
		, @DecDI = O.DecDI, @DecDS = O.DecDS, @DecDRS = O.DecDRS, @DecDN = O.DecDN, @DecDD = O.DecDD
	  FROM Orcamentos_Orcamento O


	--Obter a lista de autos da obra com data igual ou superior à data a partir da qual se pretende efectuar o recálculo  
	--e que ainda não tenham sido facturados 
	IF @TpObra = 'S' 
		DECLARE AutosToRecalcCursor CURSOR FOR  
			SELECT DISTINCT A.ID, A.Data, CASE WHEN LC.ObraID IS NULL THEN 0 ELSE 1 END
			  FROM COP_Autos A
			       LEFT JOIN LinhasCompras LC ON A.ObraID = LC.ObraID AND A.ID = LC.AutoID
			 WHERE A.ObraID = @ObraID AND A.Data >= @InitialDate 
		     ORDER BY A.Data ASC
	ELSE 
		-- e para os quais ainda não tenham sido gravadas as retenções. 
        DECLARE AutosToRecalcCursor CURSOR FOR  
			SELECT DISTINCT A.ID, A.Data, CASE WHEN AD.AutoID IS NULL THEN 0 ELSE 1 END 
			  FROM COP_Autos A
			       LEFT JOIN COP_AutoDeducoes AD ON A.ID = AD.AutoID 
			 WHERE A.ObraID = @ObraID AND A.Data >= @InitialDate AND (AMCabecDocID IS NULL AND TMCabecDocID IS NULL) 
             ORDER BY Data ASC 

	OPEN AutosToRecalcCursor 
	FETCH NEXT FROM AutosToRecalcCursor INTO @AutoID, @dtDataAuto, @Facturado
	WHILE (@@fetch_status = 0)  
	BEGIN 
		-- Reinicializar variaveis a zero 
		SELECT @QuantAcum = 0.0, @QuantAcumExec = 0.0, @QuantOrc = 0.0, @QuantOrcExec = 0.0, @QuantFact  = 0.0 
			, @QuantFactExec = 0.0, @QuantTMenos = 0.0, @QuantTMenosExec = 0.0, @Fechado  = 0 
			, @PU = 0.0, @PUExec = 0.0, @ValorFactAM = 0.0, @ValorFactTM = 0.0, @ValorFactExecAM = 0.0 
			, @ValorFactExecTM = 0.0, @ValorTMenos = 0.0, @ValorTMenosExec = 0.0 
			, @ValorTMenos = 0.0, @ValorTMenosExec = 0.0 
			, @QuantAM  = 0.0, @QuantTM = 0.0, @QuantExecAM = 0.0, @QuantExecTM = 0.0
			, @ValorFactTMenos = 0.0, @ValorFactTMenosExec = 0.0, @RegistoQuantidades = 0


        --Recalcular todas as linhas do auto 
        DECLARE ITEMSCURSOR CURSOR LOCAL FOR  
			SELECT COP_AutoItems.ID
				, COP_AutoItems.Fechado 
				, ISNULL(AI.QuantAcum,0.0) QuantAcum 
				, ISNULL(AI.QuantAcumExec,0.0) QuantAcumExec 
				, ISNULL(AI.TMenosAcum,0.0) TMenosAcum 
				, ISNULL(AI.TMenosAcumExec,0.0) TMenosAcumExec 
				, ISNULL(QuantFact,0.0) QuantFact 
				, ISNULL(QuantFactExec,0.0) QuantFactExec 
				, ISNULL(PrecoUnitario,0) PU 
				, ISNULL(PrecoUnitarioExec,0.0) PUExec 
				, ISNULL(OI.Quant,0.0) Quant 
				, ISNULL(OI.QuantExec,0.0) QuantExec 
				, OI.RegistoQuantidades RegistoQuantidades
             FROM COP_AutoItems   
                  LEFT JOIN 
					(SELECT AI.ItemID
					, ISNULL(SUM(AI.QuantFact), 0.0) AS QuantAcum
					, ISNULL(SUM(AI.QuantFactExec), 0.0) AS QuantAcumExec
					, ISNULL(SUM(AI.TMenosQuant), 0.0) AS TMenosAcum
					, ISNULL(SUM(AI.TMenosQuantExec), 0.0) AS [TMenosAcumExec] 
                       FROM COP_Autoitems AI  
						    INNER JOIN COP_Autos A  ON A.ID=AI.AutoID   
                      WHERE A.Data< @dtDataAuto AND A.ObraID=@ObraID   
                      GROUP BY AI.ItemID) AI ON AI.ItemID=COP_AutoItems.ItemID 
                  INNER JOIN  
					(SELECT OI.ItemId, ISNULL(OI.Quant, 0.0) AS Quant, ISNULL(OI.QuantExec, 0.0) AS QuantExec
					, PU = CASE WHEN @TpObra = 'S' THEN ISNULL(OI.PrecoCustoFormula, 0.0) ELSE ISNULL(OIV.Material+OIV.Pessoal+OIV.Equipamento+OIV.Diverso, 0.0) END
					,  ISNULL(OI.PrecoExecFormula, 0.0) AS PUExec, TCI.RegistoQuantidades AS RegistoQuantidades
                       FROM Orcamentos_Item OI  
                            INNER JOIN Orcamentos_ItemValores OIV ON CASE WHEN OI.TIPO = 1 THEN OI.ParentId ELSE OI.ItemID END = OIV.ParentID AND Modo = (CASE WHEN @TpObra = 'S' THEN 0 ELSE 1 END)
			                INNER JOIN COP_TipoControloItem TCI ON TCI.ID = OI.TipoControloItemID
                      WHERE IsGroup = 0) OI  ON OI.ItemID=COP_AutoItems.ItemID  




            WHERE COP_AutoItems.AutoID = @AutoID  

		OPEN ITEMSCURSOR 
        FETCH NEXT FROM ITEMSCURSOR INTO @ItemID, @Fechado, @QuantAcum, @QuantAcumExec, @QuantTMenos, @QuantTMenosExec 
, @QuantFact, @QuantFactExec, @PU, @PUExec, @QuantOrc, @QuantOrcExec, @RegistoQuantidades

        WHILE @@FETCH_STATUS = 0 
        BEGIN 

			IF @RegistoQuantidades = 1    -- Se do TipoControloItem vem indicações para não separar em TM
			BEGIN
				SET @QuantAM = @QuantFact
				SET @QuantTM = 0
                SET @QuantExecAM = @QuantFactExec
                SET @QuantExecTM = 0					

			END ELSE BEGIN
				IF @QuantOrc >= 0 BEGIN
					IF @QuantFact > 0.0 
					BEGIN 
						SET @QuantAM = CASE WHEN @QuantAcum >= @QuantOrc THEN 0.0 WHEN @QuantAcum + @QuantFact <= @QuantOrc THEN @QuantFact ELSE @QuantOrc - @QuantAcum END 
						SET @QuantTM = @QuantFact - @QuantAM  
					END ELSE 
					BEGIN 
						SET @QuantTM = CASE WHEN @QuantAcum <= @QuantOrc THEN 0.0 WHEN @QuantAcum + @QuantFact >= @QuantOrc THEN @QuantFact ELSE -(@QuantAcum - @QuantOrc) END  
						SET @QuantAM = @QuantFact - @QuantTM 
					END 

				END ELSE BEGIN
					IF @QuantFact < 0.0 
					BEGIN 
						SET @QuantAM = CASE WHEN @QuantAcum <= @QuantOrc THEN 0.0 WHEN @QuantAcum + @QuantFact >= @QuantOrc THEN @QuantFact ELSE @QuantOrc - @QuantAcum END 
						SET @QuantTM = @QuantFact - @QuantAM  
					END ELSE 
					BEGIN 
						SET @QuantTM = CASE WHEN @QuantAcum >= @QuantOrc THEN 0.0 WHEN @QuantAcum + @QuantFact <= @QuantOrc THEN @QuantFact ELSE -(@QuantAcum - @QuantOrc) END  
						SET @QuantAM = @QuantFact - @QuantTM 
					END 
				END

				If @QuantOrcExec >= 0 BEGIN
					IF @QuantFactExec > 0.0 
					BEGIN 
						SET @QuantExecAM = CASE WHEN @QuantAcumExec >= @QuantOrcExec THEN 0.0 WHEN @QuantAcumExec + @QuantFactExec <= @QuantOrcExec THEN @QuantFactExec ELSE @QuantOrcExec - @QuantAcumExec END 
						SET @QuantExecTM = @QuantFactExec - @QuantExecAM 
					END ELSE 
					BEGIN 
						SET @QuantExecTM = CASE WHEN @QuantAcumExec <= @QuantOrcExec THEN 0.0 WHEN @QuantAcumExec + @QuantFactExec >= @QuantOrcExec THEN @QuantFactExec ELSE -(@QuantAcumExec - @QuantOrcExec) END  
						SET @QuantExecAM = @QuantFactExec - @QuantExecTM 
					END 

				END ELSE BEGIN
					IF @QuantFactExec < 0.0 
					BEGIN 
						SET @QuantExecAM = CASE WHEN @QuantAcumExec <= @QuantOrcExec THEN 0.0 WHEN @QuantAcumExec + @QuantFactExec >= @QuantOrcExec THEN @QuantFactExec ELSE @QuantOrcExec - @QuantAcumExec END 
						SET @QuantExecTM = @QuantFactExec - @QuantExecAM 
					END ELSE 
					BEGIN 
						SET @QuantExecTM = CASE WHEN @QuantAcumExec >= @QuantOrcExec THEN 0.0 WHEN @QuantAcumExec + @QuantFactExec <= @QuantOrcExec THEN @QuantFactExec ELSE -(@QuantAcumExec - @QuantOrcExec) END  
						SET @QuantExecAM = @QuantFactExec - @QuantExecTM 
					END 		
				END
            END  

			IF @FECHADO = 1  
			BEGIN 
				PRINT @FECHADO
				SET @QuantTMenos = @QuantOrc - (@QuantAcum + @QuantFact) 
				SET @QuantTMenosExec = @QuantOrcExec - (@QuantAcumExec + @QuantFactExec) 
				SET @ValorTMenos = @ValorTMenos + ROUND(@QuantTMenos * @PU, @DecDC) 
				SET @ValorTMenosExec = @ValorTMenosExec + ROUND(@QuantTMenosExec * @PUExec, @DecDC)
			END 
			ELSE BEGIN
				SET @QuantTMenos = 0.0
				SET @QuantTMenosExec = 0.0
				SET @ValorTMenos = 0.0
				SET @ValorTMenosExec = 0.0
			END

			SET @ValorFactAM = @ValorFactAM + ROUND(@QuantAM * @PU, @DecDC) 
			SET @ValorFactTM = @ValorFactTM + ROUND(@QuantTM * @PU, @DecDC) 
			SET @ValorFactExecAM = @ValorFactExecAM + ROUND(@QuantExecAM * @PUExec, @DecDC) 
			SET @ValorFactExecTM = @ValorFactExecTM + ROUND(@QuantExecTM * @PUExec, @DecDC) 
			SET @ValorTMenos = @ValorTMenos + ROUND(@QuantTMenos * @PU, @DecDC) 
			SET @ValorTMenosExec = @ValorTMenosExec + ROUND(@QuantTMenosExec * @PUExec, @DecDC) 
			SET @ValorFactTMenos = @ValorFactTMenos + ROUND(@QuantTMenos * @PU, @DecDC)
			SET @ValorFactTMenosExec = @ValorFactTMenosExec + ROUND(@QuantTMenosExec * @PUExec, @DecDC)
                  
			IF (@Facturado = 1)
			BEGIN
			
				UPDATE COP_AutoItems  
				  SET Acumulado = @QuantAcum + @QuantFact + @QuantTMenos 
					, Saldo     = CASE WHEN @QuantOrc > @QuantAcum + @QuantFact + @QuantTMenos THEN @QuantOrc - (@QuantAcum + @QuantFact + @QuantTMenos) ELSE 0.0 END 
					, Excesso   = CASE WHEN @QuantOrc <= @QuantAcum + @QuantFact + @QuantTMenos THEN (@QuantAcum + @QuantFact + @QuantTMenos) - @QuantOrc ELSE 0.0 END 
					, AcumuladoExec = @QuantAcumExec + @QuantFactExec + @QuantTMenosExec 
					, SaldoExec     = CASE WHEN @QuantOrcExec >= @QuantAcumExec + @QuantFactExec + @QuantTMenosExec THEN @QuantOrcExec - (@QuantAcumExec + @QuantFactExec + @QuantTMenosExec) ELSE 0.0 END 
					, ExcessoExec   = CASE WHEN @QuantOrcExec <= @QuantAcumExec + @QuantFactExec + @QuantTMenosExec THEN (@QuantAcumExec + @QuantFactExec + @QuantTMenosExec) - @QuantOrcExec ELSE 0.0 END 
				WHERE ID = @ItemID
				
			END 
            ELSE BEGIN
	            
				UPDATE COP_AutoItems  
				  SET AMQuant   = @QuantAM 
					, AMValor   = ROUND(@QuantAM * @PU, @DecDC) 
					, TMQuant   = @QuantTM 
					, TMValor   = ROUND(@QuantTM * @PU, @DecDC) 
					, Acumulado = @QuantAcum + @QuantFact + @QuantTMenos 
					, Saldo     = CASE WHEN @QuantOrc > @QuantAcum + @QuantFact + @QuantTMenos THEN @QuantOrc - (@QuantAcum + @QuantFact + @QuantTMenos) ELSE 0.0 END 
					, Excesso   = CASE WHEN @QuantOrc <= @QuantAcum + @QuantFact + @QuantTMenos THEN (@QuantAcum + @QuantFact + @QuantTMenos) - @QuantOrc ELSE 0.0 END 
					, ValorFact = ROUND(@QuantAM * @PU, @DecDC) + ROUND(@QuantTM * @PU, @DecDC) 
					, AMQuantExec   = @QuantExecAM 
					, AMValorExec   = ROUND(@QuantExecAM * @PUExec, @DecDC) 
					, TMQuantExec   = @QuantExecTM 
					, TMValorExec   = ROUND(@QuantExecTM * @PUExec, @DecDC) 
					, AcumuladoExec = @QuantAcumExec + @QuantFactExec + @QuantTMenosExec 
					, SaldoExec     = CASE WHEN @QuantOrcExec >= @QuantAcumExec + @QuantFactExec + @QuantTMenosExec THEN @QuantOrcExec - (@QuantAcumExec + @QuantFactExec + @QuantTMenosExec) ELSE 0.0 END 
					, ExcessoExec   = CASE WHEN @QuantOrcExec <= @QuantAcumExec + @QuantFactExec + @QuantTMenosExec THEN (@QuantAcumExec + @QuantFactExec + @QuantTMenosExec) - @QuantOrcExec ELSE 0.0 END 
					, ValorFactExec = ROUND(@QuantExecAM * @PUExec, @DecDC) + ROUND(@QuantExecTM * @PUExec, @DecDC) 
					, TMenosQuant = @QuantTMenos 
					, TMenosValor = ROUND(@QuantTMenos * @PU, @DecDC) 
					, TMenosQuantExec = @QuantTMenosExec 
					, TMenosValorExec = ROUND(@QuantTMenosExec * @PUExec, @DecDC) 
				WHERE ID = @ItemID 

			END

            FETCH NEXT FROM ITEMSCURSOR INTO @ItemID, @Fechado, @QuantAcum, @QuantAcumExec, @QuantTMenos, @QuantTMenosExec
, @QuantFact, @QuantFactExec, @PU, @PUExec, @QuantOrc, @QuantOrcExec,@RegistoQuantidades

		END 

        CLOSE ITEMSCURSOR 
        DEALLOCATE ITEMSCURSOR 

        --Actualizar os totalizadores do cabeçalho do auto. 
        IF (@Facturado = 0)
        BEGIN
			UPDATE COP_Autos  
			   SET AMValor = Round(@ValorFactAM, @Decimals)
				, TMValor = Round(@ValorFactTM, @Decimals)
				, AMValorExec = Round(@ValorFactExecAM, @Decimals)
				, TMValorExec = Round(@ValorFactExecTM, @Decimals)
				, TMenosValor = Round(@ValorFactTMenos, @Decimals)
				, TMenosValorExec = Round(@ValorFactTMenosExec, @Decimals)
			 WHERE ID = @AutoID 
		END
		FETCH NEXT FROM AutosToRecalcCursor INTO @AutoID, @dtDataAuto, @Facturado
	END 

    CLOSE AutosToRecalcCursor 
    DEALLOCATE AutosToRecalcCursor 
    
END
GO
ALTER PROCEDURE [dbo].[GCP_STK_ActualizaDocumentoStock_LinhasCopiadas] 
		@bitDocNovo			AS BIT
	,	@bitLinhasNovas		AS BIT
	,	@bitLinhasAlteradas	AS BIT
	,   @intOperacaoControlaQtdSatisfeita AS INT
AS 

	DECLARE @strERRO	VARCHAR(4000) 
	
	-------------------
	-- Nota: O objectivo dos ABS nos cálculos: --
	-- "ABS(LCSLinha.Quantidade) - ABS(XLCS.[QT])" --> Calcula-se a diferenca em valor absoluto, porque apenas queremos saber a diferença com o valor existente
	-- "(LDSOrigCopia.[Quantidade]  /ABS(LDSOrigCopia.[Quantidade])" --> Coloca o resultado da diferença com o mesmo sinal que a quantidade. 
	-------------------
	
	IF @bitDocNovo = 0 
	BEGIN 
	
		IF @bitLinhasAlteradas = 1
		BEGIN
		
			-- Actualiza as quantidades das linhas de Compras --
			UPDATE LDSOrigCopia SET 
				LDSOrigCopia.[QuantCopiada] = LDSOrigCopia.[QuantCopiada] - (((ABS(LCSLinha.Quantidade) * LCLinha.FactorConv) - (ABS(XLCS.[QT]) * XLCS.[FC])) / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
			FROM [dbo].[LinhasComprasStatus] LDSOrigCopia 
			INNER JOIN [dbo].[LinhasCompras] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinhasCompras
			INNER JOIN [dbo].[#TmpLinhasStk] XLCS ON LDSOrigCopia.[IdLinhasCompras] = XLCS.[IDOC] 
			INNER JOIN [dbo].[LinhasStkStatus] LCSLinha ON LCSLinha.[IDLinha] = XLCS.[ID]
			INNER JOIN [dbo].[LinhasStk] LCLinha ON LCLinha.[ID] = LCSLinha.[IDLinha]
			WHERE XLCS.[EBD] = 3 AND XLCS.[MOC] = 'C'
			
			-- Actualiza as quantidades das linhas de Vendas --
			UPDATE LDSOrigCopia SET 
				LDSOrigCopia.[QuantCopiada] = LDSOrigCopia.[QuantCopiada] - (((ABS(LCSLinha.Quantidade) * LCLinha.FactorConv) - (ABS(XLCS.[QT]) * XLCS.[FC])) / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
			FROM [dbo].[LinhasDocStatus] LDSOrigCopia 
			INNER JOIN [dbo].[LinhasDoc] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinhasDoc
			INNER JOIN [dbo].[#TmpLinhasStk] XLCS ON LDSOrigCopia.[IDLinhasDoc] = XLCS.[IDOC] 
			INNER JOIN [dbo].[LinhasStkStatus] LCSLinha ON LCSLinha.[IDLinha] = XLCS.[ID]
			INNER JOIN [dbo].[LinhasStk] LCLinha ON LCLinha.[ID] = LCSLinha.[IDLinha]
			WHERE XLCS.[EBD] = 3 AND XLCS.[MOC] = 'V'
			
			-- Actualiza as quantidades das linhas de Internos --
			UPDATE LDSOrigCopia SET 
				LDSOrigCopia.[QuantCopiada] = LDSOrigCopia.[QuantCopiada] - (((ABS(LCSLinha.Quantidade) * LCLinha.FactorConv) - (ABS(XLCS.[QT]) * XLCS.[FC])) / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
			FROM [dbo].[LinhasInternosStatus] LDSOrigCopia 
			INNER JOIN [dbo].[LinhasInternos] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinha
			INNER JOIN [dbo].[#TmpLinhasStk] XLCS ON LDSOrigCopia.[IDLinha] = XLCS.[IDOC] 
			INNER JOIN [dbo].[LinhasStkStatus] LCSLinha ON LCSLinha.[IDLinha] = XLCS.[ID]
			INNER JOIN [dbo].[LinhasStk] LCLinha ON LCLinha.[ID] = LCSLinha.[IDLinha]
			WHERE XLCS.[EBD] = 3 AND XLCS.[MOC] = 'N'
			
			-- Actualiza as quantidades das linhas de Stocks --
			UPDATE LDSOrigCopia SET 
				LDSOrigCopia.[QuantCopiada] = LDSOrigCopia.[QuantCopiada] - (((ABS(LCSLinha.Quantidade) * LCLinha.FactorConv) - (ABS(XLCS.[QT]) * XLCS.[FC])) / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
			FROM [dbo].[LinhasStkStatus] LDSOrigCopia 
			INNER JOIN [dbo].[LinhasStk] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinha
			INNER JOIN [dbo].[#TmpLinhasStk] XLCS ON LDSOrigCopia.[IDLinha] = XLCS.[IDOC] 
			INNER JOIN [dbo].[LinhasStkStatus] LCSLinha ON LCSLinha.[IDLinha] = XLCS.[ID]
			INNER JOIN [dbo].[LinhasStk] LCLinha ON LCLinha.[ID] = LCSLinha.[IDLinha]
			WHERE XLCS.[EBD] = 3 AND XLCS.[MOC] = 'S'
			
			IF @@ERROR <> 0 
			BEGIN 
				SET @strERRO = 'Erro ao actualizar as quantidades copiadas da cópia de linhas.' 
				EXEC [dbo].[GCP_InsereErro] 'E', 204006, @strERRO 
				GOTO ERRO 
			END 
			
		END
		
	END 

	IF @bitLinhasNovas = 1
	BEGIN
	
		-- Actualiza as quantidades das linhas de Compras --
		UPDATE LDSOrigCopia SET 
			LDSOrigCopia.[QuantCopiada] = LDSOrigCopia.[QuantCopiada] + (ABS(XLCS.[QT]) * XLCS.[FC] / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
		FROM [dbo].[LinhasComprasStatus] LDSOrigCopia 
		INNER JOIN [dbo].[LinhasCompras] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinhasCompras
		INNER JOIN [dbo].[#TmpLinhasStk] XLCS ON LDSOrigCopia.[IdLinhasCompras] = XLCS.[IDOC]
		WHERE (XLCS.[EBD] = 2 OR (XLCS.[EBD] = 3 AND @bitDocNovo = 1)) AND XLCS.[MOC] = 'C'
		
		-- Actualiza as quantidades das linhas de Vendas --
		UPDATE LDSOrigCopia SET 
			LDSOrigCopia.[QuantCopiada] = LDSOrigCopia.[QuantCopiada] + (ABS(XLCS.[QT]) * XLCS.[FC] / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
		FROM [dbo].[LinhasDocStatus] LDSOrigCopia 
		INNER JOIN [dbo].[LinhasDoc] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinhasDoc
		INNER JOIN [dbo].[#TmpLinhasStk] XLCS ON LDSOrigCopia.[IDLinhasDoc] = XLCS.[IDOC] 
		WHERE (XLCS.[EBD] = 2 OR (XLCS.[EBD] = 3 AND @bitDocNovo = 1)) AND XLCS.[MOC] = 'V'
		
		-- Actualiza as quantidades das linhas de Internos --
		UPDATE LDSOrigCopia SET 
			LDSOrigCopia.[QuantCopiada] = LDSOrigCopia.[QuantCopiada] + (ABS(XLCS.[QT]) * XLCS.[FC] / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
		FROM [dbo].[LinhasInternosStatus] LDSOrigCopia 
		INNER JOIN [dbo].[LinhasInternos] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinha
		INNER JOIN [dbo].[#TmpLinhasStk] XLCS ON LDSOrigCopia.[IDLinha] = XLCS.[IDOC] 
		WHERE (XLCS.[EBD] = 2 OR (XLCS.[EBD] = 3 AND @bitDocNovo = 1)) AND XLCS.[MOC] = 'N'
		
		-- Actualiza as quantidades das linhas de Stocks --
		UPDATE LDSOrigCopia SET 
			LDSOrigCopia.[QuantCopiada] = LDSOrigCopia.[QuantCopiada] + (ABS(XLCS.[QT]) * XLCS.[FC] / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
		FROM [dbo].[LinhasStkStatus] LDSOrigCopia 
		INNER JOIN [dbo].[LinhasSTK] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinha
		INNER JOIN [dbo].[#TmpLinhasStk] XLCS ON LDSOrigCopia.[IDLinha] = XLCS.[IDOC] 
		WHERE (XLCS.[EBD] = 2 OR (XLCS.[EBD] = 3 AND @bitDocNovo = 1)) AND XLCS.[MOC] = 'S'
		
		IF @@ERROR <> 0 
		BEGIN 
		
			SET @strERRO = 'Erro ao actualizar as quantidades copiadas da cópia de linhas.' 
			EXEC [dbo].[GCP_InsereErro] 'E', 204006, @strERRO 
			GOTO ERRO 
			
		END 
		
	END
	
	/* Validação das quantidades copiadas */
	SET @strERRO = ''
	 
	IF EXISTS		(
						SELECT		TOP 1 1
						FROM		[dbo].[LinhasComprasStatus]	LDSOrigCopia
						INNER JOIN	[dbo].[#TmpLinhasStk]		XLCS ON LDSOrigCopia.[IdLinhasCompras] = XLCS.[IDOC]
						WHERE		XLCS.[MOC] = 'C'
								AND	(ROUND(ABS(LDSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LDSOrigCopia.[Quantidade]), 10))
					)

		SET @strERRO = 'Existem quantidades copiadas que ultrapassam a quantidade da linha do documento original.'
	
	ELSE IF EXISTS	(
						SELECT		TOP 1 1
						FROM		[dbo].[LinhasDocStatus]	LDSOrigCopia
						INNER JOIN	[dbo].[#TmpLinhasStk]	XLCS ON LDSOrigCopia.[IdLinhasDoc] = XLCS.[IDOC]
						WHERE		XLCS.[MOC] = 'V'
								AND	(ROUND(ABS(LDSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LDSOrigCopia.[Quantidade]), 10))
					)
	
		SET @strERRO = 'Existem quantidades copiadas que ultrapassam a quantidade da linha do documento original.'
		
	ELSE IF EXISTS	(
						SELECT		TOP 1 1
						FROM		[dbo].[LinhasInternosStatus]	LDSOrigCopia
						INNER JOIN	[dbo].[#TmpLinhasStk]			XLCS ON LDSOrigCopia.[IdLinha] = XLCS.[IDOC]
						WHERE		XLCS.[MOC] = 'N'
								AND	(ROUND(ABS(LDSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LDSOrigCopia.[Quantidade]), 10))
					)
	
		SET @strERRO = 'Existem quantidades copiadas que ultrapassam a quantidade da linha do documento original.'
		
	ELSE IF EXISTS	(
						SELECT		TOP 1 1
						FROM		[dbo].[LinhasStkStatus]	LDSOrigCopia
						INNER JOIN	[dbo].[#TmpLinhasStk]	XLCS ON LDSOrigCopia.[IdLinha] = XLCS.[IDOC]
						WHERE		XLCS.[MOC] = 'S'
								AND	(ROUND(ABS(LDSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LDSOrigCopia.[Quantidade]), 10))
					)
	
		SET @strERRO = 'Existem quantidades copiadas que ultrapassam a quantidade da linha do documento original.'

	IF LEN(@strERRO) > 0 
	BEGIN
		IF @intOperacaoControlaQtdSatisfeita  = 0 -- Aviso 
			EXEC [dbo].[GCP_InsereErro] 'A', 204007, @strERRO 
 		ELSE IF  @intOperacaoControlaQtdSatisfeita  = 1 -- Erro 
			EXEC [dbo].[GCP_InsereErro] 'E', 204007, @strERRO 

		UPDATE [dbo].[LinhasComprasStatus]
		SET [QuantCopiada] = [Quantidade]
		FROM [dbo].[LinhasComprasStatus]	LDSOrigCopia
		INNER JOIN	[dbo].[#TmpLinhasStk]		XLCS ON LDSOrigCopia.[IdLinhasCompras] = XLCS.[IDOC]
		WHERE XLCS.[MOC] = 'C' AND (ROUND(ABS(LDSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LDSOrigCopia.[Quantidade]), 10))

		UPDATE [dbo].[LinhasDocStatus]
		SET [QuantCopiada] = [Quantidade]
		FROM [dbo].[LinhasDocStatus]	LDSOrigCopia
		INNER JOIN	[dbo].[#TmpLinhasStk]	XLCS ON LDSOrigCopia.[IdLinhasDoc] = XLCS.[IDOC]
		WHERE	XLCS.[MOC] = 'V' AND (ROUND(ABS(LDSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LDSOrigCopia.[Quantidade]), 10))

		UPDATE [dbo].[LinhasInternosStatus]
		SET [QuantCopiada] = [Quantidade]
		FROM [dbo].[LinhasInternosStatus]	LDSOrigCopia
		INNER JOIN	[dbo].[#TmpLinhasStk]	XLCS ON LDSOrigCopia.[IdLinha] = XLCS.[IDOC]
		WHERE XLCS.[MOC] = 'N' AND (ROUND(ABS(LDSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LDSOrigCopia.[Quantidade]), 10))

		UPDATE [dbo].[LinhasStkStatus]
		SET [QuantCopiada] = [Quantidade]
		FROM [dbo].[LinhasStkStatus]	LDSOrigCopia
		INNER JOIN	[dbo].[#TmpLinhasStk]	XLCS ON LDSOrigCopia.[IdLinha] = XLCS.[IDOC]
		WHERE XLCS.[MOC] = 'S' AND (ROUND(ABS(LDSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LDSOrigCopia.[Quantidade]), 10))

	END
 
ERRO:
GO
ALTER PROCEDURE [dbo].[RHP_RepOutrosMov_ApagarMesesSubsequentes] @ID AS UNIQUEIDENTIFIER, @Func AS NVARCHAR(10), @Ano AS SMALLINT, @Mes AS SMALLINT, @Debito AS TINYINT, @NomeTabela AS NVARCHAR(50)
AS
BEGIN
	DECLARE @SQL1 AS NVARCHAR(1000)

	SET NOCOUNT ON
      
	CREATE TABLE #TEMP 
	( 
		 MesFiscal   SMALLINT, 
		 AnoFiscal   SMALLINT, 
		 Funcionario NVARCHAR(10), 
		 Debito      TINYINT, 
		 ID          UNIQUEIDENTIFIER, 
		 Teste       SMALLINT 
	) 
	         
	IF @NomeTabela = 'FuncRemCBLCCusto' 
	BEGIN
		INSERT #TEMP 
		SELECT F.MesFiscal, F.AnoFiscal, F.Funcionario, Debito = 0, F.idRemuneracao, 
			   Teste = (
						SELECT COUNT(IdDocRHPCBL) 
						FROM MovimentosFuncionarios M 
						WHERE F.Funcionario = M.Funcionario 
						  AND M.NumPeriodoProcessado = F.MesFiscal 
						  AND F.AnoFiscal = M.Ano
						) 
		FROM FuncRemCBLCCusto F 
		WHERE F.Funcionario = @Func 
		  AND F.MesCBL > @Mes 
		  AND F.Ano = @Ano 
		  AND F.idRemuneracao = @ID 
	END
	ELSE IF @NomeTabela = 'FuncRemCBLPFuncional' 
	BEGIN
		INSERT #TEMP 
		SELECT F.MesFiscal, F.AnoFiscal, F.Funcionario, Debito = 0, F.idRemuneracao,
			   Teste = (
						SELECT COUNT(IdDocRHPCBL) 
						FROM MovimentosFuncionarios M 
						WHERE F.Funcionario = M.Funcionario 
						  AND M.NumPeriodoProcessado = F.MesFiscal 
						  AND F.AnoFiscal = M.Ano
						) 
		FROM FuncRemCBLPFuncional F 
		WHERE F.Funcionario = @Func 
		   AND F.MesCBL > @Mes 
		   AND F.Ano = @Ano 
		   AND F.idRemuneracao = @ID 
	END
	ELSE
	BEGIN
		INSERT #TEMP 
		SELECT F.MesFiscal, F.AnoFiscal, F.Funcionario, F.Debito, F.IDRemuneracao, 
			   Teste = (
						SELECT COUNT(IdDocRHPCBL) 
						FROM MovimentosFuncionarios M 
					    WHERE F.Funcionario = M.Funcionario 
						  AND M.NumPeriodoProcessado = F.MesFiscal 
						  AND F.AnoFiscal = M.Ano
						) 
		FROM FuncRemCBLAnalitica F 
		WHERE F.Funcionario = @Func 
		  AND F.MesCBL > @Mes 
		  AND F.Ano = @Ano 
		  AND F.Debito = @Debito 
		  AND F.idRemuneracao = @ID  
	END
      
    IF @NomeTabela = 'FuncRemCBLCCusto' OR @NomeTabela = 'FuncRemCBLPFuncional'
        SET @SQL1 = 'DELETE F FROM ' + @NomeTabela + ' F INNER JOIN #TEMP T ON F.Funcionario = T.Funcionario AND F.Mesfiscal = T.MesFiscal AND F.AnoFiscal = T.AnoFiscal AND F.IDRemuneracao = T.ID AND TESTE = 0'
    ELSE
        SET @SQL1 = 'DELETE F FROM ' + @NomeTabela + ' F INNER JOIN #TEMP T ON F.Funcionario = T.Funcionario AND F.Mesfiscal = T.MesFiscal AND F.AnoFiscal = T.AnoFiscal AND F.Debito = T.Debito AND F.IDremuneracao = T.ID AND TESTE = 0'
      
    EXECUTE SP_EXECUTESQL @SQL1

    SET NOCOUNT OFF
END
GO
--
-- [RHP_ValidaDesParams] - Create procedure
--
ALTER  PROCEDURE [dbo].[RHP_ValidaDesParams] @Desconto nvarchar(5) AS

 -- Declarações

 DECLARE @PodeEliminar bit
 DECLARE @CodIRS nvarchar(5)
 DECLARE @CodIRSRemNFixas nvarchar(5)
 DECLARE @CodSegSocial nvarchar(5)
 DECLARE @CodSindicato nvarchar(5)
 DECLARE @CodSeguro nvarchar(5)
 DECLARE @CodDescEspecie nvarchar(5)
 DECLARE @CodDifIRS nvarchar(5)
 DECLARE @RetroactivosIRS nvarchar(5)
 DECLARE @RetroactivosSeguro nvarchar(5)
 DECLARE @RetroactivosSind nvarchar(5)
 DECLARE @RetroactivosSegSoc nvarchar(5)
 DECLARE @RetroactivosCGA nvarchar(5)
 DECLARE @CodDescCGA nvarchar(5)
 DECLARE @CodIndAvisoEmp nvarchar(5)
 DECLARE @CodIndDespEmp nvarchar(5)

 DECLARE CurPar CURSOR FORWARD_ONLY FOR SELECT CodIRS, CodIRSRemNFixas, CodSegSocial, CodSindicato, CodSeguro, CodDescEspecie, CodDifIRS, RetroactivosIRS, RetroactivosSeguro, RetroactivosSind, RetroactivosSegSoc, RetroactivosCGA, CodDescCGA, CodIndAvisoEmp, CodIndDespEmp FROM ParametrosRHP

 -- Inicializações

 SET @PodeEliminar = 1
 SET @Desconto = UPPER(@Desconto)

 -- Leitura dos Parâmetros

 OPEN CurPar

 FETCH NEXT FROM CurPar INTO @CodIRS, @CodIRSRemNFixas, @CodSegSocial, @CodSindicato, @CodSeguro, @CodDescEspecie, @CodDifIRS, @RetroactivosIRS, @RetroactivosSeguro, @RetroactivosSind, @RetroactivosSegSoc,  @RetroactivosCGA, @CodDescCGA, @CodIndAvisoEmp, @CodIndDespEmp

 IF (@@FETCH_STATUS = 0)
 BEGIN
   SET @CodIRS = UPPER(@CodIRS)
   SET @CodIRSRemNFixas = UPPER(@CodIRSRemNFixas)
   SET @CodSegSocial = UPPER(@CodSegSocial)
   SET @CodSindicato = UPPER(@CodSindicato)
   SET @CodSeguro = UPPER(@CodSeguro)
   SET @CodDescEspecie = UPPER(@CodDescEspecie)
   SET @CodDifIRS = UPPER(@CodDifIRS)
   SET @RetroactivosIRS = UPPER(@RetroactivosIRS)
   SET @RetroactivosSeguro = UPPER(@RetroactivosSeguro)
   SET @RetroactivosSind = UPPER(@RetroactivosSind)
   SET @RetroactivosSegSoc = UPPER(@RetroactivosSegSoc)
   SET @RetroactivosCGA = UPPER(@RetroactivosCGA)
   SET @CodDescCGA = UPPER(@CodDescCGA)
   SET @CodIndAvisoEmp = UPPER(@CodIndAvisoEmp)
   SET @CodIndDespEmp = UPPER(@CodIndDespEmp)
   -- Testes
   IF (@Desconto = @CodIRS) OR
      (@Desconto = @CodIRSRemNFixas) OR
      (@Desconto = @CodSegSocial) OR
      (@Desconto = @CodSindicato) OR
      (@Desconto = @CodSeguro) OR
      (@Desconto = @CodDescEspecie) OR
      (@Desconto = @CodDifIRS) OR
      (@Desconto = @RetroactivosIRS) OR
      (@Desconto = @RetroactivosSeguro) OR
      (@Desconto = @RetroactivosSind) OR
      (@Desconto = @RetroactivosSegSoc) OR
      (@Desconto = @RetroactivosCGA) OR
      (@Desconto = @CodDescCGA) OR
      (@Desconto = @CodIndAvisoEmp) OR
      (@Desconto = @CodIndDespEmp)
     SET @PodeEliminar = 0
 END

 CLOSE CurPar
 DEALLOCATE CurPar

 -- Resultado

 IF (@PodeEliminar = 0)
   SELECT @PodeEliminar
GO
ALTER   PROCEDURE [dbo].[CBL_EXP_MovimentosOrigens] 
	-- Add the parameters for the stored procedure here
	@strSELECT NVARCHAR(MAX) = '*', 
	@strWHERE NVARCHAR(MAX) = ''

AS
BEGIN

DECLARE @strFinalSelect NVARCHAR(MAX),
		@strFinalQuery NVARCHAR(MAX)
		
Set @strFinalSelect = ''
Set @strFinalQuery = ''

-- Select 
set @strFinalSelect = @strFinalSelect + 'Movimentos.ID AS [Movimentos.ID],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Conta AS [Movimentos.Conta],'
set @strFinalSelect = @strFinalSelect + 'PlanoContas.Descricao AS [PlanoContas.Descricao],'
set @strFinalSelect = @strFinalSelect + 'PlanoContas.ContaAlternativa AS [PlanoContas.ContaAlternativa],'
set @strFinalSelect = @strFinalSelect + 'PlanoContas.DescricaoAlternativa AS [PlanoContas.DescricaoAlternativa],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.ValorAlt AS [Movimentos.ValorAlt],'
set @strFinalSelect = @strFinalSelect + '[Movimentos.ValorAltDebito] = CASE WHEN Movimentos.Natureza=''D'' THEN Movimentos.ValorAlt ELSE 0 END, '
set @strFinalSelect = @strFinalSelect + '[Movimentos.ValorAltCredito] = CASE WHEN Movimentos.Natureza=''C'' THEN Movimentos.ValorAlt ELSE 0 END, '
set @strFinalSelect = @strFinalSelect + 'Movimentos.Mes AS [Movimentos.Mes],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Dia AS [Movimentos.Dia],'
set @strFinalSelect = @strFinalSelect + 'CAST(Movimentos.Ano AS varchar(4)) + ''-'' + RIGHT(''0'' + CAST(Movimentos.Mes AS varchar(2)), 2) + ''-'' + RIGHT(''0'' + CAST(Movimentos.Dia AS varchar(2)), 2) AS [Movimentos.DataLancamento], '
set @strFinalSelect = @strFinalSelect + 'Movimentos.Diario AS [Movimentos.Diario],'
set @strFinalSelect = @strFinalSelect + 'Diarios.Descricao AS [Diarios.Descricao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.NumDiario AS [Movimentos.NumDiario],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Documento AS [Movimentos.Documento],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.NumDoc AS [Movimentos.NumDoc],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Descricao AS [Movimentos.Descricao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Valor AS [Movimentos.Valor],'
set @strFinalSelect = @strFinalSelect + '[Movimentos.ValorDebito] = CASE WHEN Movimentos.Natureza=''D'' THEN Movimentos.Valor ELSE 0 END, '
set @strFinalSelect = @strFinalSelect + '[Movimentos.ValorCredito] = CASE WHEN Movimentos.Natureza=''C'' THEN Movimentos.Valor ELSE 0 END, '
set @strFinalSelect = @strFinalSelect + 'Movimentos.Natureza AS [Movimentos.Natureza],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Iva AS [Movimentos.Iva],'
set @strFinalSelect = @strFinalSelect + 'PlanoIVA.Descricao AS [PlanoIVA.Descricao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Selo AS [Movimentos.Selo],'
set @strFinalSelect = @strFinalSelect + 'PlanoSelo.Descricao AS [PlanoSelo.Descricao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.QuantidadeSelo AS [Movimentos.QuantidadeSelo],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.TipoEntidade AS [Movimentos.TipoEntidade],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Entidade AS [Movimentos.Entidade],'
set @strFinalSelect = @strFinalSelect + 'V_Entidades.Nome AS [V_Entidades.Nome],'
set @strFinalSelect = @strFinalSelect + 'V_Entidades.NumContrib AS [V_Entidades.NumContrib],'
set @strFinalSelect = @strFinalSelect + 'V_Entidades.Pais AS [V_Entidades.Pais],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Recapitulativo AS [Movimentos.Recapitulativo],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Modulo AS [Movimentos.Modulo],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Moeda AS [Movimentos.Moeda],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.MesRecolha AS [Movimentos.MesRecolha],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Cambio AS [Movimentos.Cambio],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Utilizador AS [Movimentos.Utilizador],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.DataGravacao AS [Movimentos.DataGravacao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Ano AS [Movimentos.Ano],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Serie AS [Movimentos.Serie],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Linha AS [Movimentos.Linha],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.ValorOrigem AS [Movimentos.ValorOrigem],'
set @strFinalSelect = @strFinalSelect + '[Movimentos.ValorOrigemDebito] = CASE WHEN Movimentos.Natureza=''D'' THEN Movimentos.ValorOrigem ELSE 0 END, '
set @strFinalSelect = @strFinalSelect + '[Movimentos.ValorOrigemCredito] = CASE WHEN Movimentos.Natureza=''C'' THEN Movimentos.ValorOrigem ELSE 0 END, '
set @strFinalSelect = @strFinalSelect + 'Movimentos.CambioOrigem AS [Movimentos.CambioOrigem],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.EmpresaOrigem AS [Movimentos.EmpresaOrigem],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.CambioMAlt AS [Movimentos.CambioMAlt],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.TipoAfectacao AS [Movimentos.TipoAfectacao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.SeloNaturezaInversa AS [Movimentos.SeloNaturezaInversa],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.AnoRecolha AS [Movimentos.AnoRecolha],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.IvaAutoLiquidacao AS [Movimentos.IvaAutoLiquidacao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.PercNDedutivel AS [Movimentos.PercNDedutivel],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.TipoLancamento AS [Movimentos.TipoLancamento],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.ItemTesouraria AS [Movimentos.ItemTesouraria],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Liquidado AS [Movimentos.Liquidado],'
set @strFinalSelect = @strFinalSelect + 'CabecmovCBL.NumdocExterno AS [CabecmovCBL.NumdocExterno],'
set @strFinalSelect = @strFinalSelect + 'CabecmovCBL.Classificacao AS [CabecmovCBL.Classificacao],'
set @strFinalSelect = @strFinalSelect + 'CabecmovCBL.DataDoc AS [CabecmovCBL.DataDoc],'
set @strFinalSelect = @strFinalSelect + 'CabecmovCBL.Indice AS [CabecmovCBL.Indice],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.TipoEntidade AS [V_CabecDocOrigemCBL.TipoEntidade],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.Entidade AS [V_CabecDocOrigemCBL.Entidade],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.CondPag AS [V_CabecDocOrigemCBL.CondPag],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.TotalMerc AS [V_CabecDocOrigemCBL.TotalMerc],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.TotalIva AS [V_CabecDocOrigemCBL.TotalIva],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.TotalDesc AS [V_CabecDocOrigemCBL.TotalDesc],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.TotalOutros AS [V_CabecDocOrigemCBL.TotalOutros],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.ModoExp AS [V_CabecDocOrigemCBL.ModoExp],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.ModoPag AS [V_CabecDocOrigemCBL.ModoPag],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.Requisicao AS [V_CabecDocOrigemCBL.Requisicao],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.DataVencimento AS [V_CabecDocOrigemCBL.DataVencimento],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.Filial AS [V_CabecDocOrigemCBL.Filial],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.Serie AS [V_CabecDocOrigemCBL.Serie],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.DataUltimaActualizacao AS [V_CabecDocOrigemCBL.DataUltimaActualizacao],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.NumContribuinte AS [V_CabecDocOrigemCBL.NumContribuinte],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.Nome AS [V_CabecDocOrigemCBL.Nome],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.Morada AS [V_CabecDocOrigemCBL.Morada],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.Localidade AS [V_CabecDocOrigemCBL.Localidade],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.CodPostal AS [V_CabecDocOrigemCBL.CodPostal],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.CodPostalLocalidade AS [V_CabecDocOrigemCBL.CodPostalLocalidade],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.Pais AS [V_CabecDocOrigemCBL.Pais],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.Utilizador AS [V_CabecDocOrigemCBL.Utilizador],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.DataCarga AS [V_CabecDocOrigemCBL.DataCarga],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.DataDescarga AS [V_CabecDocOrigemCBL.DataDescarga],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.Responsavel AS [V_CabecDocOrigemCBL.Responsavel],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.Referencia AS [V_CabecDocOrigemCBL.Referencia],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.FluxoDocumental AS [V_CabecDocOrigemCBL.FluxoDocumental],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.TotalRecargo AS [V_CabecDocOrigemCBL.TotalRecargo],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.TotalRetencaoGarantia AS [V_CabecDocOrigemCBL.TotalRetencaoGarantia],'
set @strFinalSelect = @strFinalSelect + 'V_CabecDocOrigemCBL.IntrastatRegEstatistico AS [V_CabecDocOrigemCBL.IntrastatRegEstatistico],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.NumLinha AS [V_LinhasDocOrigemCBL.NumLinha],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.Artigo AS [V_LinhasDocOrigemCBL.Artigo],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.TaxaIva AS [V_LinhasDocOrigemCBL.TaxaIva],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.CodIva AS [V_LinhasDocOrigemCBL.CodIva],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.Quantidade AS [V_LinhasDocOrigemCBL.Quantidade],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.PCM AS [V_LinhasDocOrigemCBL.PCM],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.PrecUnit AS [V_LinhasDocOrigemCBL.PrecUnit],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.PrecoLiquido AS [V_LinhasDocOrigemCBL.PrecoLiquido],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.Descricao AS [V_LinhasDocOrigemCBL.Descricao],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.ContaCBL AS [V_LinhasDocOrigemCBL.ContaCBL],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.CCustoCBL AS [V_LinhasDocOrigemCBL.CCustoCBL],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.AnaliticaCBL AS [V_LinhasDocOrigemCBL.AnaliticaCBL],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.FuncionalCBL AS [V_LinhasDocOrigemCBL.FuncionalCBL],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.Projecto AS [V_LinhasDocOrigemCBL.Projecto],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.DescricaoProjecto AS [V_LinhasDocOrigemCBL.DescricaoProjecto],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.TotalRecargo AS [V_LinhasDocOrigemCBL.TotalRecargo],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.TotalIva AS [V_LinhasDocOrigemCBL.TotalIva],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.TotalEcotaxa AS [V_LinhasDocOrigemCBL.TotalEcotaxa],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.TaxaIvaEcotaxa AS [V_LinhasDocOrigemCBL.TaxaIvaEcotaxa],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.IvaRegraCalculo AS [V_LinhasDocOrigemCBL.IvaRegraCalculo],'
set @strFinalSelect = @strFinalSelect + 'V_LinhasDocOrigemCBL.PercIvaDedutivel AS [V_LinhasDocOrigemCBL.PercIvaDedutivel] '


-- Preparacao da string final
set @strFinalQuery = 'Select ' + @strSELECT + ' From ('

set @strFinalQuery = @strFinalQuery + 'Select ' + @strFinalSelect + 
					'FROM ((((((((Movimentos WITH(NOLOCK) LEFT JOIN V_Entidades WITH(NOLOCK) ON (movimentos.TipoEntidade=V_Entidades.TipoEntidade AND movimentos.Entidade=V_Entidades.Entidade))'+
					'INNER JOIN Diarios WITH(NOLOCK) ON Diarios.diario=movimentos.diario)'+
					'INNER JOIN CabecMovCBL WITH(NOLOCK) ON CabecMovCBL.id = movimentos.idcabec)'+
					'INNER JOIN V_CabecDocOrigemCBL WITH(NOLOCK) ON ( CabecMovCBL.Modulo = V_CabecDocOrigemCBL.Modulo AND CabecMovCBL.IDDocOrig = V_CabecDocOrigemCBL.ID))'+
					'LEFT JOIN PlanoIva WITH(NOLOCK) ON (PlanoIVA.ano=movimentos.ano AND PlanoIva.iva=movimentos.iva))'+
					'INNER JOIN PlanoContas WITH(NOLOCK) ON (PlanoContas.ano=movimentos.ano AND PlanoContas.Conta=movimentos.Conta))'+
					'LEFT JOIN PlanoSelo WITH(NOLOCK) ON (PlanoSelo.ano=movimentos.ano AND PlanoSelo.Selo=movimentos.Selo))'+
					'LEFT JOIN V_LinhasDocOrigemCBL WITH(NOLOCK) ON (CabecMovCBL.Modulo = V_LinhasDocOrigemCBL.Modulo AND Movimentos.IdLinhaDocOrig = V_LinhasDocOrigemCBL.ID))'+
					'Where Movimentos.TipoConta IN (''F'', ''A'') '

IF @strWHERE <> '' 
BEGIN
	set @strFinalQuery = @strFinalQuery + ' AND ' + @strWHERE
END
						
set @strFinalQuery = @strFinalQuery + ') FQuery '
						


set @strFinalQuery = @strFinalQuery + ' Order By [Movimentos.DataLancamento], [Movimentos.Tipolancamento], [Movimentos.diario], [Movimentos.Numdiario], [Movimentos.Conta]  '						

-- Executar a script
EXEC Sp_executesql @strFinalQuery

END
GO
ALTER  PROCEDURE [dbo].[CBL_EXP_Tesouraria] 
	-- Add the parameters for the stored procedure here
	@strSELECT NVARCHAR(MAX) = '*', 
	@strWHERE NVARCHAR(MAX) = ''


AS
BEGIN

DECLARE @strFinalSelect NVARCHAR(MAX),
		@strFinalQuery NVARCHAR(MAX)
		
Set @strFinalSelect = ''
Set @strFinalQuery = ''

-- Select 
set @strFinalSelect = @strFinalSelect + 'Movimentos.ID AS [Movimentos.ID],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Conta AS [Movimentos.Conta],'
set @strFinalSelect = @strFinalSelect + 'PlanoContas.Descricao AS [PlanoContas.Descricao],'
set @strFinalSelect = @strFinalSelect + 'PlanoContas.ContaAlternativa AS [PlanoContas.ContaAlternativa],'
set @strFinalSelect = @strFinalSelect + 'PlanoContas.DescricaoAlternativa AS [PlanoContas.DescricaoAlternativa],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.ValorAlt AS [Movimentos.ValorAlt],'
set @strFinalSelect = @strFinalSelect + '[Movimentos.ValorAltDebito] = CASE WHEN Movimentos.Natureza=''D'' THEN Movimentos.ValorAlt ELSE 0 END, '
set @strFinalSelect = @strFinalSelect + '[Movimentos.ValorAltCredito] = CASE WHEN Movimentos.Natureza=''C'' THEN Movimentos.ValorAlt ELSE 0 END, '
set @strFinalSelect = @strFinalSelect + 'Movimentos.Mes AS [Movimentos.Mes],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Dia AS [Movimentos.Dia],'
set @strFinalSelect = @strFinalSelect + 'CAST(Movimentos.Ano AS varchar(4)) + ''-'' + RIGHT(''0'' + CAST(Movimentos.Mes AS varchar(2)), 2) + ''-'' + RIGHT(''0'' + CAST(Movimentos.Dia AS varchar(2)), 2) AS [Movimentos.DataLancamento], '
set @strFinalSelect = @strFinalSelect + 'Movimentos.Diario AS [Movimentos.Diario],'
set @strFinalSelect = @strFinalSelect + 'Diarios.Descricao AS [Diarios.Descricao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.NumDiario AS [Movimentos.NumDiario],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Documento AS [Movimentos.Documento],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.NumDoc AS [Movimentos.NumDoc],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Descricao AS [Movimentos.Descricao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Valor AS [Movimentos.Valor],'
set @strFinalSelect = @strFinalSelect + '[Movimentos.ValorDebito] = CASE WHEN Movimentos.Natureza=''D'' THEN Movimentos.Valor ELSE 0 END, '
set @strFinalSelect = @strFinalSelect + '[Movimentos.ValorCredito] = CASE WHEN Movimentos.Natureza=''C'' THEN Movimentos.Valor ELSE 0 END, '
set @strFinalSelect = @strFinalSelect + 'Movimentos.Natureza AS [Movimentos.Natureza],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Iva AS [Movimentos.Iva],'
set @strFinalSelect = @strFinalSelect + 'PlanoIVA.Descricao AS [PlanoIVA.Descricao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Selo AS [Movimentos.Selo],'
set @strFinalSelect = @strFinalSelect + 'PlanoSelo.Descricao AS [PlanoSelo.Descricao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.QuantidadeSelo AS [Movimentos.QuantidadeSelo],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.TipoEntidade AS [Movimentos.TipoEntidade],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Entidade AS [Movimentos.Entidade],'
set @strFinalSelect = @strFinalSelect + 'V_Entidades.Nome AS [V_Entidades.Nome],'
set @strFinalSelect = @strFinalSelect + 'V_Entidades.NumContrib AS [V_Entidades.NumContrib],'
set @strFinalSelect = @strFinalSelect + 'V_Entidades.Pais AS [V_Entidades.Pais],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Recapitulativo AS [Movimentos.Recapitulativo],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Modulo AS [Movimentos.Modulo],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Moeda AS [Movimentos.Moeda],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.MesRecolha AS [Movimentos.MesRecolha],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Cambio AS [Movimentos.Cambio],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Utilizador AS [Movimentos.Utilizador],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.DataGravacao AS [Movimentos.DataGravacao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Ano AS [Movimentos.Ano],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Serie AS [Movimentos.Serie],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Linha AS [Movimentos.Linha],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.ValorOrigem AS [Movimentos.ValorOrigem],'
set @strFinalSelect = @strFinalSelect + '[Movimentos.ValorOrigemDebito] = CASE WHEN Movimentos.Natureza=''D'' THEN Movimentos.ValorOrigem ELSE 0 END, '
set @strFinalSelect = @strFinalSelect + '[Movimentos.ValorOrigemCredito] = CASE WHEN Movimentos.Natureza=''C'' THEN Movimentos.ValorOrigem ELSE 0 END, '
set @strFinalSelect = @strFinalSelect + 'Movimentos.CambioOrigem AS [Movimentos.CambioOrigem],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.EmpresaOrigem AS [Movimentos.EmpresaOrigem],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.CambioMAlt AS [Movimentos.CambioMAlt],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.TipoAfectacao AS [Movimentos.TipoAfectacao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.SeloNaturezaInversa AS [Movimentos.SeloNaturezaInversa],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.AnoRecolha AS [Movimentos.AnoRecolha],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.IvaAutoLiquidacao AS [Movimentos.IvaAutoLiquidacao],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.PercNDedutivel AS [Movimentos.PercNDedutivel],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.TipoLancamento AS [Movimentos.TipoLancamento],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.ItemTesouraria AS [Movimentos.ItemTesouraria],'
set @strFinalSelect = @strFinalSelect + 'Movimentos.Liquidado AS [Movimentos.Liquidado],'
set @strFinalSelect = @strFinalSelect + 'CabecmovCBL.NumdocExterno AS [CabecmovCBL.NumdocExterno],'
set @strFinalSelect = @strFinalSelect + 'CabecmovCBL.Classificacao AS [CabecmovCBL.Classificacao],'
set @strFinalSelect = @strFinalSelect + 'CabecmovCBL.DataDoc AS [CabecmovCBL.DataDoc],'
set @strFinalSelect = @strFinalSelect + 'CabecmovCBL.Indice AS [CabecmovCBL.Indice],'

set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.Filial AS [Cabectesouraria.Filial],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.TipoDoc AS [Cabectesouraria.TipoDoc],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.Serie AS [Cabectesouraria.Serie],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.NumDoc AS [Cabectesouraria.NumDoc],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.ContaOrigem AS [Cabectesouraria.ContaOrigem],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.ContaDestino AS [Cabectesouraria.ContaDestino],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.ValorNumerario AS [Cabectesouraria.ValorNumerario],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.Data AS [Cabectesouraria.Data],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.Hora AS [Cabectesouraria.Hora],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.Entidade AS [Cabectesouraria.Entidade],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.TipoEntidade AS [Cabectesouraria.TipoEntidade],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.TotalDebito AS [Cabectesouraria.TotalDebito],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.TotalCredito AS [Cabectesouraria.TotalCredito],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.CaixaPosto AS [Cabectesouraria.CaixaPosto],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.Observacoes AS [Cabectesouraria.Observacoes],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.Utilizador AS [Cabectesouraria.Utilizador],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.DataUltimaActualizacao AS [Cabectesouraria.DataUltimaActualizacao],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.Numero AS [Cabectesouraria.Numero],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.Moeda AS [Cabectesouraria.Moeda],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.Cambio AS [Cabectesouraria.Cambio],'
set @strFinalSelect = @strFinalSelect + 'Cabectesouraria.ValorMovimento AS [Cabectesouraria.ValorMovimento],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.Linha AS [LinhasTesouraria.Linha],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.ContaDestino AS [LinhasTesouraria.ContaDestino],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.Movim AS [LinhasTesouraria.Movim],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.Descricao AS [LinhasTesouraria.Descricao],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.DtMov AS [LinhasTesouraria.DtMov],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.DtValor AS [LinhasTesouraria.DtValor],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.Numero AS [LinhasTesouraria.Numero],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.Rubrica AS [LinhasTesouraria.Rubrica],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.PreDatado AS [LinhasTesouraria.PreDatado],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.SerieCheques AS [LinhasTesouraria.SerieCheques],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.Moeda AS [LinhasTesouraria.Moeda],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.Cambio AS [LinhasTesouraria.Cambio],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.Credito AS [LinhasTesouraria.Credito],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.Debito AS [LinhasTesouraria.Debito],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.Natureza AS [LinhasTesouraria.Natureza],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.BalcaoCheque AS [LinhasTesouraria.BalcaoCheque],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.TipoEntidade AS [LinhasTesouraria.TipoEntidade],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.Entidade AS [LinhasTesouraria.Entidade],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.CambioMBase AS [LinhasTesouraria.CambioMBase],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.CambioMAlt AS [LinhasTesouraria.CambioMAlt],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.MovimentoDividido AS [LinhasTesouraria.MovimentoDividido],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.ComissaoMB AS [LinhasTesouraria.ComissaoMB],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.ContaCBL AS [LinhasTesouraria.ContaCBL],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.CCustoCBL AS [LinhasTesouraria.CCustoCBL],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.AnaliticaCBL AS [LinhasTesouraria.AnaliticaCBL],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.FunctionalCBL AS [LinhasTesouraria.FunctionalCBL],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.CustoBancario AS [LinhasTesouraria.CustoBancario],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.CobrarCusto AS [LinhasTesouraria.CobrarCusto],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.Selo AS [LinhasTesouraria.Selo],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.Iva AS [LinhasTesouraria.Iva],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.ValorPendente AS [LinhasTesouraria.ValorPendente],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.ValorDebitado AS [LinhasTesouraria.ValorDebitado],'
set @strFinalSelect = @strFinalSelect + 'LinhasTesouraria.ValorIva AS [LinhasTesouraria.ValorIva],'
set @strFinalSelect = @strFinalSelect + 'MovimentosBancos.Conta AS [MovimentosBancos.Conta],'
set @strFinalSelect = @strFinalSelect + 'MovimentosBancos.DtMov AS [MovimentosBancos.DtMov],'
set @strFinalSelect = @strFinalSelect + 'MovimentosBancos.DtValor AS [MovimentosBancos.DtValor],'
set @strFinalSelect = @strFinalSelect + 'MovimentosBancos.DtRecon AS [MovimentosBancos.DtRecon] '

-- Preparacao da string final
set @strFinalQuery = 'Select ' + @strSELECT + ' From ('

set @strFinalQuery = @strFinalQuery + 'Select ' + @strFinalSelect + 
					'FROM (((((((((Movimentos WITH(NOLOCK) LEFT JOIN V_Entidades WITH(NOLOCK) ON (movimentos.TipoEntidade=V_Entidades.TipoEntidade AND movimentos.Entidade=V_Entidades.Entidade)) '+
					'INNER JOIN Diarios WITH(NOLOCK) ON Diarios.diario=movimentos.diario) '+
					'INNER JOIN CabecMovCBL WITH(NOLOCK) ON CabecMovCBL.id = movimentos.idcabec) '+
					'INNER JOIN CabecTesouraria WITH(NOLOCK) ON CabecTesouraria.IdCabecMovCbl = CabecMovCBL.Id) '+
					'INNER JOIN LinhasTesouraria WITH(NOLOCK) on cabectesouraria.Id =  LinhasTesouraria.IdCabecTesouraria) '+
					'INNER JOIN MovimentosBancos WITH(NOLOCK) on LinhasTesouraria.IdMovimentosBancos=MovimentosBancos.Id) '+
					'LEFT JOIN PlanoIva WITH(NOLOCK) ON (PlanoIVA.ano=movimentos.ano AND PlanoIva.iva=movimentos.iva)) '+
					'INNER JOIN PlanoContas WITH(NOLOCK) ON (PlanoContas.ano=movimentos.ano AND PlanoContas.Conta=movimentos.Conta)) '+
					'LEFT JOIN PlanoSelo WITH(NOLOCK) ON (PlanoSelo.ano=movimentos.ano AND PlanoSelo.Selo=movimentos.Selo)) '+
					'Where Movimentos.TipoConta IN (''F'', ''A'') AND Movimentos.Modulo=''B'''
			IF @strWHERE <> '' 
			BEGIN
				set @strFinalQuery = @strFinalQuery + ' AND ' + @strWHERE
			END					
set @strFinalQuery = @strFinalQuery + ') FQuery '
						


set @strFinalQuery = @strFinalQuery + ' Order By [Movimentos.DataLancamento], [Movimentos.Tipolancamento], [Movimentos.diario], [Movimentos.Numdiario], [Movimentos.Conta]  '						

-- Executar a script
EXEC Sp_executesql @strFinalQuery

END
GO
ALTER PROCEDURE [dbo].[CBL_EXTRACTOS_LIVRO_DIARIO]
(
	@NomeTabela					VARCHAR(120),
	@AnoInicial					SMALLINT,
	@MesInicial					TINYINT,
	@DiaInicial					TINYINT,
	@AnoFinal					SMALLINT,
	@MesFinal					TINYINT,
	@DiaFinal					TINYINT,
	@RestricaoTLancamento		VARCHAR(100),
	@RestricaoConta				VARCHAR(800),
	@RestricaoMoeda				VARCHAR(100),
	@ContasSemMovimentos		BIT = 0
)
AS

BEGIN

	DECLARE @strDataIni				VARCHAR(10)
	DECLARE @strDataFim				VARCHAR(10)
	DECLARE @strSQL					VARCHAR(2000)

	SET @strDataIni = CAST(@AnoInicial AS VARCHAR(4)) + RIGHT('00' + CAST(@MesInicial AS VARCHAR(2)), 2) + RIGHT('00' + CAST(@DiaInicial AS VARCHAR(2)), 2)
	SET @strDataFim = CAST(@AnoFinal AS VARCHAR(4)) + RIGHT('00' + CAST(@MesFinal AS VARCHAR(2)), 2) + RIGHT('00' + CAST(@DiaFinal AS VARCHAR(2)), 2)

	-- Restrição: Moeda
	CREATE TABLE #TMoedas(Moeda nvarchar(3))

	SET @strSQL = 'SELECT Moeda FROM Moedas M '
	IF LEN(@RestricaoMoeda) > 0 
		SET @strSQL = @strSQL + ' WHERE ' + @RestricaoMoeda
	
	INSERT INTO #TMoedas 
	EXEC (@strSQL)

	-- Restrição: Tipo Lançamento
	CREATE TABLE #TLancamento (TipoLancamento nvarchar(3))

	SET @strSQL = 'SELECT TipoLancamento FROM TiposLancamento M '
	IF LEN(@RestricaoTLancamento) > 0 
		SET @strSQL = @strSQL + ' WHERE ' + @RestricaoTLancamento
	
	INSERT INTO #TLancamento 
	EXEC (@strSQL)
	
	-- Restrição: Conta
	CREATE TABLE #TConta (Conta nvarchar(20), Ano smallint)

	SET @strSQL = 'SELECT Conta, Ano FROM PlanoContas WHERE ANO BETWEEN ' + CAST(@AnoInicial AS nvarchar(4)) + ' AND ' + CAST(@AnoFinal AS nvarchar(4))
	IF LEN(@RestricaoConta) > 0 
		SET @strSQL = @strSQL + ' AND ' + @RestricaoConta
	
	INSERT INTO #TConta
	EXEC (@strSQL)

	SELECT C.Indice, M.TipoLancamento, M.Ano, M.Mes, M.Dia, 
			CASE WHEN M.Mes = 0 THEN '01-01-' + CAST(M.Ano AS VARCHAR(4))
				ELSE CASE WHEN M.Mes > 12 THEN '31-12-' + CAST(M.Ano AS VARCHAR(4))
				ELSE RIGHT('00' + CAST(M.Dia AS VARCHAR(2)), 2) + '-' + RIGHT('00' + CAST(M.Mes AS VARCHAR(2)), 2) + '-' + CAST(M.Ano AS VARCHAR(4)) END END Data,
			M.Conta,M.Descricao DescricaoDocumento,
			CASE WHEN M.Natureza = 'D' THEN Valor ELSE 0 END Debito,
			CASE WHEN M.Natureza = 'C' THEN Valor ELSE 0 END Credito,
			CAST (M.Diario AS VARCHAR(5)) + '/' + CAST (M.Documento AS VARCHAR(5)) + '/' + CAST (M.NumDoc AS VARCHAR(10)) Documento, 
			PC.Descricao DescricaoConta, M.Linha
	  INTO #TmpLivroDiario
	  FROM Movimentos M WITH(NOLOCK)
	 INNER JOIN CabecMovCbl C WITH(NOLOCK) ON C.Id = M.IdCabec
	 INNER JOIN PlanoContas PC WITH(NOLOCK) ON PC.Conta = M.Conta AND PC.Ano = M.Ano
	 INNER JOIN #TLancamento TL WITH(NOLOCK) ON M.TipoLancamento = Tl.TipoLancamento
	 INNER JOIN #TConta TC WITH(NOLOCK) ON PC.Conta = TC.Conta AND PC.Ano = TC.Ano
	 INNER JOIN #TMoedas TM WITH(NOLOCK) ON M.Moeda = TM.Moeda
	 WHERE CAST(M.Ano AS VARCHAR(4)) + RIGHT('00' + CAST(M.Mes AS VARCHAR(2)), 2) + RIGHT('00' + CAST(M.Dia AS VARCHAR(2)), 2) >= @strDataIni 
		AND CAST(M.Ano AS VARCHAR(4)) + RIGHT('00' + CAST(M.Mes AS VARCHAR(2)), 2) + RIGHT('00' + CAST(M.Dia AS VARCHAR(2)), 2) <= @strDataFim 
		AND M.TipoConta IN ('F','A')
      AND M.TipoAfectacao IN (0, 1, NULL)
    
	IF @ContasSemMovimentos = 1
	BEGIN
		-- Seleciona as contas que não tenham movimentos no período, mas tenham acumulados
		INSERT INTO #TmpLivroDiario
		SELECT -1, M.TipoLancamento, M.Ano, 0, 0, '', M.Conta, '', 0, 0, '', PC.Descricao, M.Linha
		  FROM Movimentos M WITH(NOLOCK)
		 INNER JOIN PlanoContas PC WITH(NOLOCK) ON PC.Conta = M.Conta AND PC.Ano = M.Ano
		 INNER JOIN #TLancamento TL WITH(NOLOCK) ON M.TipoLancamento = Tl.TipoLancamento
		 INNER JOIN #TConta TC WITH(NOLOCK) ON PC.Conta = TC.Conta AND PC.Ano = TC.Ano
		 INNER JOIN #TMoedas TM WITH(NOLOCK) ON M.Moeda = TM.Moeda
		 WHERE  M.Mes = 0 AND M.Ano = @AnoInicial AND M.TipoConta IN ('F','A') AND M.TipoAfectacao IN (0, 1, NULL)
			AND M.Conta NOT IN (SELECT Conta FROM #TmpLivroDiario GROUP BY Conta)
		 GROUP BY M.TipoLancamento, M.Ano, M.Conta, PC.Descricao, M.Linha
		HAVING SUM(CASE WHEN M.Natureza = 'C' THEN 1 ELSE 0 END * M.Valor - (CASE WHEN M.Natureza = 'D' THEN 1 ELSE 0 END * M.Valor)) <> 0
	END

	EXECUTE ('INSERT INTO ' + @NomeTabela + ' SELECT * FROM #TmpLivroDiario')
END
GO
ALTER  PROCEDURE [dbo].[CBL_QRYAnaliseCCPlurianual]
                       @CentroInicial        nvarchar(20),
                       @CentroFinal          nvarchar(20),
                       @AnoInicial           smallint,
                       @AnoFinal             smallint,
                       @MesInicial           smallint,
                       @MesFinal             smallint,
                       @Moeda                nvarchar(5),
                       @OptionContaSemValor  bit,
                       @OptionContaSemOrc    bit,
                       @OptionContaOrigem    bit,
                       @TipoAnalise          smallint,
                       @DetalheMensal        bit,
                       @Posto                smallint,
                       @DadosAnalise         char(1) 
AS
    DECLARE @sQuery                  NVARCHAR(4000),
            @sOOCCWhereClause        NVARCHAR(200),
            @sWhereCentro            NVARCHAR(4000),
            @sWhereClauseAno         NVARCHAR(200),
            @nMonth                  SMALLINT,
            @sMonthColumSelect       NVARCHAR(400),
            @sMonthTableUnion        NVARCHAR(400),
            @sOrderBy                NVARCHAR(300),
            @sGroupBy                NVARCHAR(300),
            @sWhereClausePeriodo     NVARCHAR(1000),
            @sWhereClausePeriodoAnt  NVARCHAR(1000),
            @sWhereClauseAcumulado   NVARCHAR(1000),
         
            @CentroCusto             NVARCHAR(20),
            @Conta                   NVARCHAR(20),
            @DescricaoConta          NVARCHAR(35),
            @Ano                     SMALLINT,
            @Mes                     SMALLINT,
            @ValorOrc                DECIMAL(12, 2),  
            @ValorOrcAlt             DECIMAL(12, 2)  

SET NOCOUNT ON

    /***** 0. Create temporal tables *****/
    /* New budget temporal table to could apply period where clause (normalize structure) */
    CREATE TABLE #NewOrigensOrc
                (CentroCusto    NVARCHAR(20),
                Conta           NVARCHAR(20),
                DescricaoConta  NVARCHAR(35),
                Ano             SMALLINT,
                Mes             SMALLINT,
                ValorOrc        DECIMAL(12, 2))

     /* Analisy temporal table  */
     CREATE TABLE #AnaliseCCPlurianual
                (CentroCusto      NVARCHAR(20),
                Conta             NVARCHAR(20),
                DescricaoConta    NVARCHAR(35),
                Ano               SMALLINT,
                Mes               SMALLINT,
                ValorOrcP         DECIMAL(12, 2) DEFAULT 0,
                ValorOrcAnt       DECIMAL(12, 2) DEFAULT 0,
                ValorOrcAcum      DECIMAL(12, 2) DEFAULT 0,
                ValorRealP        DECIMAL(12, 2) DEFAULT 0,
                ValorRealAnt      DECIMAL(12, 2) DEFAULT 0,
                ValorRealAcum     DECIMAL(12, 2) DEFAULT 0,  
                ValorRealPMAlt    DECIMAL(12, 2) DEFAULT 0,  
                ValorRealAntMAlt  DECIMAL(12, 2) DEFAULT 0,  
                ValorRealAcumMAlt DECIMAL(12, 2) DEFAULT 0) 

  /* Another temporal table  */
    CREATE TABLE #Another  
           (Centro            NVARCHAR(20),  
            Descricao         NVARCHAR(100),  
            TipoCentro        CHAR(1) DEFAULT '0',  
            Conta             NVARCHAR(20),  
            DescricaoConta    NVARCHAR(35),  
            Ano               SMALLINT,  
            Mes               SMALLINT,  
            ValorOrcP         DECIMAL(12, 2) DEFAULT 0,  
            ValorOrcAnt       DECIMAL(12, 2) DEFAULT 0,  
            ValorOrcAcum      DECIMAL(12, 2) DEFAULT 0,  
            ValorRealP        DECIMAL(12, 2) DEFAULT 0,  
            ValorRealAnt      DECIMAL(12, 2) DEFAULT 0,  
            ValorRealAcum     DECIMAL(12, 2) DEFAULT 0,  
            ValorRealPMAlt    DECIMAL(12, 2) DEFAULT 0,  

            ValorRealAntMAlt  DECIMAL(12, 2) DEFAULT 0,  
            ValorRealAcumMAlt DECIMAL(12, 2) DEFAULT 0,  
            DesvioP           DECIMAL(12, 2) DEFAULT 0,  
            PDesvioP          DECIMAL(12, 2) DEFAULT 0,  
            DesvioAnt         DECIMAL(12, 2) DEFAULT 0, 
            
            PDesvioAnt        DECIMAL(12, 2) DEFAULT 0,  
            DesvioAcum        DECIMAL(12, 2) DEFAULT 0,  
            PDesvioAcum       DECIMAL(12, 2) DEFAULT 0,  
            DesvioPMAlt       DECIMAL(12, 2) DEFAULT 0,  
            PDesvioPMAlt      DECIMAL(12, 2) DEFAULT 0,  
            DesvioAntMAlt     DECIMAL(12, 2) DEFAULT 0,  
            PDesvioAntMAlt    DECIMAL(12, 2) DEFAULT 0,  
            DesvioAcumMAlt    DECIMAL(12, 2) DEFAULT 0,  
            PDesvioAcumMAlt   DECIMAL(12, 2) DEFAULT 0) 


    /***** 1. Fill New budget temporal table *****/

    -- ******* 3/1/2004  
    -- FILTRAR POR MOEDA 6.20  
    SET @sOOCCWhereClause = ' AND OO.Moeda=''' + @Moeda + ''''  

    IF ISNULL(@CentroInicial,0) <> 0
        /* Inital CentroCusto (from) */
        SET @sOOCCWhereClause = @sOOCCWhereClause + ' AND OO.Destino>=''' + @CentroInicial + ''''

    IF ISNULL(@CentroFinal,0) <> 0
        /* Final CentroCusto (to) */
        SET @sOOCCWhereClause = @sOOCCWhereClause + ' AND OO.Destino<=''' +  @CentroFinal + ''''

    /* Initial Year */
    SET @sOOCCWhereClause = @sOOCCWhereClause + ' AND OO.Ano>=' + CONVERT(VARCHAR,@AnoInicial, 112)

    /* End Year */
    SET @sOOCCWhereClause = @sOOCCWhereClause + ' AND OO.Ano<=' + CONVERT(VARCHAR,@AnoFinal, 112)



    SET @sQuery = 'INSERT INTO #NewOrigensOrc (CentroCusto, Conta, DescricaoConta, Ano, Mes, ValorOrc) '

    SET @nMonth = 1

    /* Prepare query of Budget */

    SET @sMonthTableUnion  = ''
    SET @sMonthColumSelect = ''

    WHILE @nMonth <= 12
    BEGIN
       IF @sMonthTableUnion <> ''
           SET @sMonthTableUnion = @sMonthTableUnion + ' UNION ALL '     
       SET @sMonthTableUnion = @sMonthTableUnion + 'SELECT ' + CONVERT(VARCHAR,@nMonth) + ' AS Mes'

       IF @nMonth < 10
           SET @sMonthColumSelect  = @sMonthColumSelect + 'WHEN ' + CONVERT(VARCHAR,@nMonth) + ' THEN OO.mes0' + CONVERT(VARCHAR,@nMonth) + 'OR '
       ELSE
           SET @sMonthColumSelect  = @sMonthColumSelect + 'WHEN ' + CONVERT(VARCHAR,@nMonth) + ' THEN OO.mes'  + CONVERT(VARCHAR,@nMonth) + 'OR '

       SET @nMonth  = @nMonth + 1
    END

    SET @sQuery = @sQuery + 'SELECT OO.Destino CentroCusto, OO.Origem Conta, PC.Descricao, OO.Ano, M.Mes, CASE M.MES ' + @sMonthColumSelect + ' END AS ValorOrc' +
                            ' FROM OrigensOrcamentos OO WITH(NOLOCK) INNER JOIN PlanoContas PC WITH(NOLOCK) ' +
                            ' ON OO.ANO=PC.ANO AND OO.Origem = PC.Conta AND OO.TipoDestino = ''O''' +
                            ' AND OO.Origem      = PC.Conta ' + @sOOCCWhereClause + 
                            ' CROSS JOIN ( ' + @sMonthTableUnion + ') as M'
    EXECUTE (@sQuery)

    /***** Building Period where clause conditions *****/

    SET @sWhereClausePeriodo = ''

    /* Initial Year */
    SET @sWhereClausePeriodo = @sWhereClausePeriodo + ' AND Ano >= ' + CONVERT(VARCHAR,@AnoInicial, 112)

    /* End Year */
    SET @sWhereClausePeriodo = @sWhereClausePeriodo + ' AND Ano <= ' + CONVERT(VARCHAR,@AnoFinal, 112)

    IF ISNULL(@MesInicial,99) <> 99
        /* Initial Month */
        SET @sWhereClausePeriodo = @sWhereClausePeriodo + ' AND Mes >= ' + CONVERT(VARCHAR,@MesInicial, 112)

    IF ISNULL(@MesFinal,99) <> 99
        /* End Month */
        SET @sWhereClausePeriodo = @sWhereClausePeriodo + ' AND Mes <= ' + CONVERT(VARCHAR,@MesFinal, 112)

    /***** Building previous period where clause conditions *****/

    SET @sWhereClausePeriodoAnt = ''

    IF @MesInicial = 0 OR ISNULL(@MesInicial,99) = 99
       /* only previous year */
       SET @sWhereClausePeriodoAnt = @sWhereClausePeriodoAnt + ' AND Ano < ' + CONVERT(VARCHAR,@AnoInicial, 112)
    ELSE
    BEGIN
        /* End Year */
        SET @sWhereClausePeriodoAnt = @sWhereClausePeriodoAnt + ' AND Ano <= ' + CONVERT(VARCHAR,@AnoInicial, 112)

        IF ISNULL(@MesInicial,99) <> 99
        /* Initial Month */
            SET @sWhereClausePeriodoAnt = @sWhereClausePeriodoAnt + ' AND Mes < ' + CONVERT(VARCHAR,@MesInicial, 112)
    END

    /***** Building Acumulados where clause conditions *****/

    SET @sWhereClauseAcumulado = ''

    /* End Year */
    SET @sWhereClauseAcumulado = @sWhereClauseAcumulado + ' AND Ano <= ' + CONVERT(VARCHAR,@AnoFinal, 112)

    IF ISNULL(@MesFinal,99) <> 99
        /* End Month */
        SET @sWhereClauseAcumulado = @sWhereClauseAcumulado + ' AND Mes <= ' + CONVERT(VARCHAR,@MesFinal, 112)

     /***** 2. Fill in the analisy table the budget values for current period *****/
     /* Periodo */

    SET @sQuery = 'INSERT INTO #AnaliseCCPlurianual (CentroCusto, Conta, DescricaoConta, Ano, Mes, ValorOrcP) ' +
                     'SELECT CentroCusto, Conta, DescricaoConta, Ano, Mes, ValorOrc ' +
                     'FROM #NewOrigensOrc ' +
                     'WHERE  1 = 1 ' + @sWhereClausePeriodo

    --PRINT (@sQuery)
    EXECUTE (@sQuery)

    /***** 3. Fill in the analisy table the budget values for previous period *****/
    /* Anterior */
    SET @sQuery = ' DECLARE tempCursor CURSOR READ_ONLY FAST_FORWARD FOR ' +
                     ' SELECT CentroCusto, Conta, DescricaoConta, Ano, Mes, ValorOrc ' +
                     ' FROM #NewOrigensOrc  ' +
                     ' WHERE  1 = 1 ' + @sWhereClausePeriodoAnt
    --Abre cursor tempCursor
    EXECUTE (@sQuery)

    OPEN tempCursor
    FETCH NEXT FROM tempCursor INTO  @CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc

    WHILE (@@fetch_status <> -1) AND (@@fetch_status <> -2)
    BEGIN
        IF EXISTS (SELECT CentroCusto
                   FROM #AnaliseCCPlurianual
                   WHERE @CentroCusto = CentroCusto
                     AND @Conta         = Conta
                     AND @Ano           = Ano
                     AND @Mes           = Mes)
        BEGIN
            UPDATE  #AnaliseCCPlurianual
            SET ValorOrcAnt = @ValorOrc
            WHERE CentroCusto =  @CentroCusto
              AND Conta       =  @Conta
              AND Ano         =  @Ano
              AND Mes         =  @Mes
        END
        ELSE
        BEGIN
            INSERT INTO  #AnaliseCCPlurianual (CentroCusto, Conta, DescricaoConta, Ano, Mes, ValorOrcAnt)
            VALUES (@CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc)
        END
        FETCH NEXT FROM tempCursor INTO  @CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc
    END

    CLOSE tempCursor
    DEALLOCATE tempCursor

    /***** 4. Fill in the analisy table the budget values (acumulado) *****/
    /* Acumulado */

   SET @sQuery = 'DECLARE tempCursorAcum CURSOR READ_ONLY FAST_FORWARD FOR ' +
                    'SELECT CentroCusto, Conta, DescricaoConta, Ano, Mes, ValorOrc ' +
                    'FROM #NewOrigensOrc  ' +
                    'WHERE  1 = 1 ' + @sWhereClauseAcumulado

    EXECUTE (@sQuery)
    
    OPEN tempCursorAcum
    FETCH NEXT FROM tempCursorAcum INTO  @CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc

    WHILE (@@fetch_status <> -1) AND (@@fetch_status <> -2)
    BEGIN
        IF EXISTS (SELECT CentroCusto
                   FROM #AnaliseCCPlurianual
                   WHERE @CentroCusto = CentroCusto
                     AND @Conta         = Conta
                     AND @Ano           = Ano
                     AND @Mes           = Mes)
        BEGIN
            UPDATE  #AnaliseCCPlurianual
            SET ValorOrcAcum  = @ValorOrc
            WHERE CentroCusto =  @CentroCusto
              AND Conta       =  @Conta
              AND Ano         =  @Ano
              AND Mes         =  @Mes
        END
        ELSE
        BEGIN
            INSERT INTO  #AnaliseCCPlurianual (CentroCusto, Conta, DescricaoConta, Ano, Mes, ValorOrcAcum)
            VALUES (@CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc)
        END

        FETCH NEXT FROM tempCursorAcum INTO  @CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc

    END
    CLOSE tempCursorAcum
    DEALLOCATE tempCursorAcum


    /***** 5. Fill in the analisy table the real values for current period *****/
    
    /* Building Centros de Custo common where clause */

    SET @sOOCCWhereClause = ''

    IF ISNULL(@CentroInicial,0) <> 0
        /* Inital CentroCusto (from) */
        SET @sOOCCWhereClause = @sOOCCWhereClause + ' AND m.Conta >= ''' + @CentroInicial + ''''

    IF ISNULL(@CentroFinal,0) <> 0
        /* Final CentroCusto (to) */
        SET @sOOCCWhereClause = @sOOCCWhereClause + ' AND m.Conta <= ''' +  @CentroFinal + ''''

    /***** Building Period where clause conditions *****/

    SET @sWhereClausePeriodo = ''

    /* Initial Year */
    SET @sWhereClausePeriodo = @sWhereClausePeriodo + ' AND m.Ano >= ' + CONVERT(VARCHAR,@AnoInicial, 112)

    /* End Year */
    SET @sWhereClausePeriodo = @sWhereClausePeriodo + ' AND m.Ano <= ' + CONVERT(VARCHAR,@AnoFinal, 112)

    IF ISNULL(@MesInicial,99) <> 99
        /* Initial Month */
        SET @sWhereClausePeriodo = @sWhereClausePeriodo + ' AND m.Mes >= ' + CONVERT(VARCHAR,@MesInicial, 112)

    IF ISNULL(@MesFinal,99) <> 99
        /* End Month */
        SET @sWhereClausePeriodo = @sWhereClausePeriodo + ' AND m.Mes <= ' + CONVERT(VARCHAR,@MesFinal, 112)

    /***** Building previous period where clause conditions *****/

    SET @sWhereClausePeriodoAnt = ''

    IF @MesInicial = 0 OR ISNULL(@MesInicial,99) = 99
        /* only previous year */
        SET @sWhereClausePeriodoAnt = @sWhereClausePeriodoAnt + ' AND m.Ano < ' + CONVERT(VARCHAR,@AnoInicial, 112)
    ELSE
    BEGIN
        /* End Year */
        SET @sWhereClausePeriodoAnt = @sWhereClausePeriodoAnt + ' AND m.Ano <= ' + CONVERT(VARCHAR,@AnoInicial, 112)
    
        IF ISNULL(@MesInicial,99) <> 99
            /* Initial Month */
            SET @sWhereClausePeriodoAnt = @sWhereClausePeriodoAnt + ' AND m.Mes < ' + CONVERT(VARCHAR,@MesInicial, 112)
    END

    /***** Building Acumulados where clause conditions *****/

    SET @sWhereClauseAcumulado = ''

    /* End Year */
    SET @sWhereClauseAcumulado = @sWhereClauseAcumulado + ' AND m.Ano <= ' + CONVERT(VARCHAR,@AnoFinal, 112)

    IF ISNULL(@MesFinal,99) <> 99
        /* End Month */
        SET @sWhereClauseAcumulado = @sWhereClauseAcumulado + ' AND m.Mes <= ' + CONVERT(VARCHAR,@MesFinal, 112)

    /* Periodo */

    SET @sQuery =   ' DECLARE tempCursorReal CURSOR FOR ' +  
                    ' SELECT m.Conta CentroCusto,  m.ContaOrigem Conta, PC.Descricao,  m.ano, m.mes, ' +  
                    '        SUM (CASE WHEN ((m.Natureza) = ''D'') THEN (m.Valor) ELSE 0 END) - ' +  
                    '        SUM (CASE WHEN ((m.Natureza) = ''C'') THEN (m.Valor) ELSE 0 END) ValorRealMBase, ' +  
                    '        SUM (CASE WHEN ((m.Natureza) = ''D'') THEN (m.ValorAlt) ELSE 0 END) - ' +  
                    '        SUM (CASE WHEN ((m.Natureza) = ''C'') THEN (m.ValorAlt) ELSE 0 END) ValorRealMAlt ' +  
                    ' FROM Movimentos m WITH(NOLOCK) INNER JOIN PlanoContas PC WITH(NOLOCK) ON m.Ano = PC.Ano AND m.ContaOrigem = PC.Conta' +  
                    ' WHERE m.TipoConta   = ''O'' ' + @sOOCCWhereClause + @sWhereClausePeriodo +  
                    ' GROUP BY m.conta, m.contaorigem, PC.Descricao, m.mes, m.ano '  

    EXECUTE (@sQuery)
    --PRINT @sQuery

    OPEN tempCursorReal
    FETCH NEXT FROM tempCursorReal INTO  @CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc,@ValorOrcAlt
    
    WHILE (@@fetch_status <> -1) AND (@@fetch_status <> -2)
    BEGIN

        IF EXISTS (SELECT CentroCusto
                            FROM #AnaliseCCPlurianual
                            WHERE @CentroCusto = CentroCusto
                            AND @Conta         = Conta
                            AND @Ano           = Ano
                            AND @Mes           = Mes)
        
            UPDATE  #AnaliseCCPlurianual SET ValorRealP      = @ValorOrc,  
                                             ValorRealPMAlt  = @ValorOrcAlt  
            WHERE CentroCusto =  @CentroCusto  
              AND Conta       =  @Conta  
              AND Ano         =  @Ano 
              AND Mes         =  @Mes  
        ELSE
            INSERT INTO  #AnaliseCCPlurianual (CentroCusto, Conta, DescricaoConta, Ano, Mes, ValorRealP, ValorRealPMAlt)  
            VALUES (@CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc,@ValorOrcAlt)  

        FETCH NEXT FROM tempCursorReal INTO  @CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc,@ValorOrcAlt
    END
    CLOSE tempCursorReal
    DEALLOCATE tempCursorReal

    /***** 6. Fill in the analisy table the real values for previous period *****/
    /* Anterior */

    SET @sQuery =   ' DECLARE tempCursorRealAnt CURSOR FOR ' +  
                    '  SELECT m.Conta CentroCusto,  m.ContaOrigem Conta, PC.Descricao,  m.ano, m.mes, ' +  
                    '         SUM (CASE WHEN ((m.Natureza) = ''D'') THEN (m.Valor) ELSE 0 END) - ' +  
                    '         SUM (CASE WHEN ((m.Natureza) = ''C'') THEN (m.Valor) ELSE 0 END) ValorRealMBase, ' +  
                    '         SUM (CASE WHEN ((m.Natureza) = ''D'') THEN (m.ValorAlt) ELSE 0 END) - ' +  
                    '         SUM (CASE WHEN ((m.Natureza) = ''C'') THEN (m.ValorAlt) ELSE 0 END) ValorRealMAlt ' +  
                    ' FROM Movimentos m WITH(NOLOCK) INNER JOIN PlanoContas PC WITH(NOLOCK) ON m.Ano = PC.Ano AND m.ContaOrigem = PC.Conta' +  
                    ' WHERE m.TipoConta   = ''O'' ' + @sOOCCWhereClause + @sWhereClausePeriodoAnt +  
                    ' GROUP BY m.conta, m.contaorigem, PC.Descricao, m.mes, m.ano '  

    EXECUTE (@sQuery)
    --PRINT @sQuery

    OPEN tempCursorRealAnt
    FETCH NEXT FROM tempCursorRealAnt INTO  @CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc,@ValorOrcAlt

    WHILE (@@fetch_status <> -1) AND (@@fetch_status <> -2)
    BEGIN
        IF EXISTS (SELECT CentroCusto
                            FROM #AnaliseCCPlurianual
                            WHERE @CentroCusto = CentroCusto
                            AND @Conta         = Conta
                            AND @Ano           = Ano
                            AND @Mes           = Mes)
            
            UPDATE  #AnaliseCCPlurianual SET ValorRealAnt      = @ValorOrc,  
                                             ValorRealAntMAlt  = @ValorOrcAlt  
            WHERE CentroCusto =  @CentroCusto  
              AND Conta       =  @Conta  
              AND Ano         =  @Ano  
              AND Mes         =  @Mes  
        ELSE  
            INSERT INTO  #AnaliseCCPlurianual (CentroCusto, Conta, DescricaoConta, Ano, Mes, ValorRealAnt, ValorRealAntMAlt)  
            VALUES (@CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc,@ValorOrcAlt)  

        FETCH NEXT FROM tempCursorRealAnt INTO @CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc,@ValorOrcAlt
    END
    CLOSE tempCursorRealAnt
    DEALLOCATE tempCursorRealAnt

    /***** 7. Fill in the analisy table the real values (acumulado) *****/
    /* Acumulado */

    SET @sQuery = ' DECLARE tempCursorRealAcum CURSOR FOR ' +  
                    '  SELECT m.Conta CentroCusto,  m.ContaOrigem Conta, PC.Descricao,  m.ano, m.mes, ' +  
                    '         SUM (CASE WHEN ((m.Natureza) = ''D'') THEN (m.Valor) ELSE 0 END) - ' +  
                    '         SUM (CASE WHEN ((m.Natureza) = ''C'') THEN (m.Valor) ELSE 0 END) ValorRealMBase, ' +  
                    '         SUM (CASE WHEN ((m.Natureza) = ''D'') THEN (m.ValorAlt) ELSE 0 END) - ' +  
                    '         SUM (CASE WHEN ((m.Natureza) = ''C'') THEN (m.ValorAlt) ELSE 0 END) ValorRealMAlt ' +  
                    ' FROM Movimentos m WITH(NOLOCK) INNER JOIN PlanoContas PC WITH(NOLOCK) ON m.Ano = PC.Ano AND m.ContaOrigem = PC.Conta' +  
                    ' WHERE m.TipoConta   = ''O'' ' + @sOOCCWhereClause + @sWhereClauseAcumulado +  
                    ' GROUP BY m.conta, m.ContaOrigem, PC.Descricao, m.mes, m.ano '  
  
    EXECUTE (@sQuery)
    --PRINT @sQuery

    OPEN tempCursorRealAcum
    FETCH NEXT FROM tempCursorRealAcum INTO  @CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc,@ValorOrcAlt

    WHILE (@@fetch_status <> -1) AND (@@fetch_status <> -2)
    BEGIN
        IF EXISTS (SELECT CentroCusto
                    FROM #AnaliseCCPlurianual
                    WHERE @CentroCusto = CentroCusto
                    AND @Conta         = Conta
                    AND @Ano           = Ano
                    AND @Mes           = Mes)

            UPDATE  #AnaliseCCPlurianual SET ValorRealAcum      = @ValorOrc, 
                                             ValorRealAcumMAlt  = @ValorOrcAlt  
            WHERE CentroCusto =  @CentroCusto  
              AND Conta       =  @Conta  
              AND Ano         =  @Ano  
              AND Mes         =  @Mes  
        ELSE  
            INSERT INTO  #AnaliseCCPlurianual (CentroCusto, Conta, DescricaoConta, Ano, Mes, ValorRealAcum, ValorRealAcumMAlt)  
            VALUES (@CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc,@ValorOrcAlt)  

        FETCH NEXT FROM tempCursorRealAcum INTO  @CentroCusto,@Conta,@DescricaoConta,@Ano,@Mes,@ValorOrc,@ValorOrcAlt
    END
    CLOSE tempCursorRealAcum
    DEALLOCATE tempCursorRealAcum

    /***** 8. Fill last temporal table *****/

    SET @sGroupBy = ''
    SET @sQuery =   ' INSERT INTO #Another (Centro, Descricao, TipoCentro, Conta, DescricaoConta, Ano, Mes, ValorOrcP, ValorOrcAnt, ValorOrcAcum, ValorRealP, ValorRealAnt, ValorRealAcum, ValorRealPMAlt, ValorRealAntMalt, ValorRealAcumMAlt, DesvioP, PDesvioP, DesvioAnt,PDesvioAnt, DesvioAcum, PDesvioAcum, DesvioPMAlt, PDesvioPMAlt, DesvioAntMAlt,PDesvioAntMAlt, DesvioAcumMAlt, PDesvioAcumMAlt) '  

    IF @DetalheMensal = 1
    BEGIN
        IF @OptionContaOrigem = 1
        BEGIN
            SET @sQuery =@sQuery+ 'SELECT PC.Centro, ' +  
                                ' PC.Descricao, ' +  
                                ' PC.TipoConta, ' +  
                                ' A.Conta, ' +  
                                ' A.DescricaoConta, ' +  
                                ' A.Ano, ' +  
                                ' A.Mes, ' +  
                                ' ISNULL(A.ValorOrcP,0) ValorOrcP, ' +  
                                ' ISNULL(A.ValorOrcAnt,0) ValorOrcAnt, ' +  
                                ' ISNULL(A.ValorOrcAcum,0) ValorOrcAcum, ' +  
                                ' ISNULL(A.ValorRealP,0)  ValorRealP, ' +  
                                ' ISNULL(A.ValorRealAnt,0) ValorRealAnt, ' +  
                                ' ISNULL(A.ValorRealAcum,0) ValorRealAcum,  ' +  
                                -- moeda alternativa  
                                ' ISNULL(A.ValorRealPMAlt,0)  ValorRealPMAlt, ' + 
                                ' ISNULL(A.ValorRealAntMAlt,0) ValorRealAntMAlt, ' +  
                                ' ISNULL(A.ValorRealAcumMAlt,0) ValorRealAcumMAlt,  ' +  
                                -- desvio  
                                ' ISNULL(A.ValorRealP,0) - ISNULL(A.ValorOrcP,0) DesvioP, ' +  
                                ' CASE WHEN ISNULL(A.ValorOrcP,0) <> 0 THEN ((ISNULL(A.ValorRealP,0) - ISNULL(A.ValorOrcP,0)) / ISNULL(A.ValorOrcP,0)) * 100 ELSE 100 END PDesvioP, ' +  
                                ' ISNULL(A.ValorRealAnt,0) - ISNULL(A.ValorOrcAnt,0) DesvioAnt, ' +  
                                ' CASE WHEN ISNULL(A.ValorOrcAnt,0) <> 0 THEN ((ISNULL(A.ValorRealAnt,0) - ISNULL(A.ValorOrcAnt,0)) / ISNULL(A.ValorOrcAnt,0)) * 100 ELSE 100 END PDesvioAnt, ' +  
                                ' ISNULL(A.ValorRealAcum,0) - ISNULL(A.ValorOrcAcum,0) DesvioAcum, ' +  
                                ' CASE WHEN ISNULL(A.ValorOrcAcum,0) <> 0 THEN ((ISNULL(A.ValorRealAcum,0) - ISNULL(A.ValorOrcAcum,0)) / ISNULL(A.ValorOrcAcum,0)) * 100 ELSE 100 END PDesvioAcum, ' +  
                                -- desvio na moeda alternativa (Os valores orcamentados vem sempre na moeda do parametro)  
                                ' ISNULL(A.ValorRealPMAlt,0) - ISNULL(A.ValorOrcP,0) DesvioPMAlt, ' +  
                                ' CASE WHEN ISNULL(A.ValorOrcP,0) <> 0 THEN ((ISNULL(A.ValorRealPMAlt,0) - ISNULL(A.ValorOrcP,0)) / ISNULL(A.ValorOrcP,0)) * 100 ELSE 100 END PDesvioPMAlt, ' +  
                                ' ISNULL(A.ValorRealAntMAlt,0) - ISNULL(A.ValorOrcAnt,0) DesvioAntMAlt, ' +  
                                ' CASE WHEN ISNULL(A.ValorOrcAnt,0) <> 0 THEN ((ISNULL(A.ValorRealAntMAlt,0) - ISNULL(A.ValorOrcAnt,0)) / ISNULL(A.ValorOrcAnt,0)) * 100 ELSE 100 END PDesvioAntMAlt, ' +  
                                ' ISNULL(A.ValorRealAcumMAlt,0) - ISNULL(A.ValorOrcAcum,0) DesvioAcumMAlt, ' +  
                                ' CASE WHEN ISNULL(A.ValorOrcAcum,0) <> 0 THEN ((ISNULL(A.ValorRealAcumMAlt,0) - ISNULL(A.ValorOrcAcum,0)) / ISNULL(A.ValorOrcAcum,0)) * 100 ELSE 100 END PDesvioAcumMAlt '  
  
            SET @sOrderBy = ' ORDER BY PC.Centro, ' +
                               ' A.Conta, ' +
                               ' A.Ano, ' +
                               ' A.Mes '
        END
        ELSE
        BEGIN

            SET @sQuery =@sQuery+ 'SELECT PC.Centro, ' +  
                                ' PC.Descricao, ' +  
                                ' PC.TipoConta, ' +  
                                ' '''' Conta, ' +  
                                ' '''' DescricaoConta, ' +  
                                ' A.Ano, ' +  
                                ' A.Mes, ' +  
                                ' SUM(ISNULL(A.ValorOrcP,0))  ValorOrcP, ' +  
                                ' SUM(ISNULL(A.ValorOrcAnt,0)) ValorOrcAnt, ' +  
                                ' SUM(ISNULL(A.ValorOrcAcum,0)) ValorOrcAcum, ' +  
                                ' SUM(ISNULL(A.ValorRealP,0)) ValorRealP, ' +  
                                ' SUM(ISNULL(A.ValorRealAnt,0)) ValorRealAnt, ' +  
                                ' SUM(ISNULL(A.ValorRealAcum,0)) ValorRealAcum,  ' +  
                                -- moeda alternativa  
                                ' SUM(ISNULL(A.ValorRealPMAlt,0)) ValorRealPMAlt, ' +  
                                ' SUM(ISNULL(A.ValorRealAntMAlt,0)) ValorRealAntMAlt, ' +  
                                ' SUM(ISNULL(A.ValorRealAcumMAlt,0)) ValorRealAcumMAlt,  ' +  
                                -- desvio  
                                ' SUM(ISNULL(A.ValorRealP,0)) - SUM(ISNULL(A.ValorOrcP,0)) DesvioP, ' +  
                                ' CASE WHEN SUM(ISNULL(A.ValorOrcP,0)) <> 0 THEN ((SUM(ISNULL(A.ValorRealP,0)) - SUM(ISNULL(A.ValorOrcP,0))) / SUM(ISNULL(A.ValorOrcP,0))) * 100 ELSE 100 END PDesvioP, ' +  
                                ' SUM(ISNULL(A.ValorRealAnt,0)) - SUM(ISNULL(A.ValorOrcAnt,0)) DesvioAnt, ' +  
                                ' CASE WHEN SUM(ISNULL(A.ValorOrcAnt,0)) <> 0 THEN ((SUM(ISNULL(A.ValorRealAnt,0)) - SUM(ISNULL(A.ValorOrcAnt,0))) / SUM(ISNULL(A.ValorOrcAnt,0))) * 100 ELSE 100 END PDesvioAnt, ' +  
                                ' SUM(ISNULL(A.ValorRealAcum,0)) - SUM(ISNULL(A.ValorOrcAcum,0)) DesvioAcum, ' + 
                                ' CASE WHEN SUM(ISNULL(A.ValorOrcAcum,0)) <> 0 THEN ((SUM(ISNULL(A.ValorRealAcum,0)) - SUM(ISNULL(A.ValorOrcAcum,0))) / SUM(ISNULL(A.ValorOrcAcum,0))) * 100 ELSE 100 END PDesvioAcum, ' +  
                                -- desvio na moeda alternativa (Os valores orcamentados vem sempre na moeda do parametro)  
                                ' SUM(ISNULL(A.ValorRealPMAlt,0)) - SUM(ISNULL(A.ValorOrcP,0)) DesvioPMAlt, ' +  
                                ' CASE WHEN SUM(ISNULL(A.ValorOrcP,0)) <> 0 THEN ((SUM(ISNULL(A.ValorRealPMAlt,0)) - SUM(ISNULL(A.ValorOrcP,0))) / SUM(ISNULL(A.ValorOrcP,0))) * 100 ELSE 100 END PDesvioPMAlt, ' +  
                                ' SUM(ISNULL(A.ValorRealAntMAlt,0)) - SUM(ISNULL(A.ValorOrcAnt,0)) DesvioAntMAlt, ' +  
                                ' CASE WHEN SUM(ISNULL(A.ValorOrcAnt,0)) <> 0 THEN ((SUM(ISNULL(A.ValorRealAntMAlt,0)) - SUM(ISNULL(A.ValorOrcAnt,0))) / SUM(ISNULL(A.ValorOrcAnt,0))) * 100 ELSE 100 END PDesvioAntMAlt, ' +  
                                ' SUM(ISNULL(A.ValorRealAcumMAlt,0)) - SUM(ISNULL(A.ValorOrcAcum,0)) DesvioAcumMAlt, ' +  
                                ' CASE WHEN SUM(ISNULL(A.ValorOrcAcum,0)) <> 0 THEN ((SUM(ISNULL(A.ValorRealAcumMAlt,0)) - SUM(ISNULL(A.ValorOrcAcum,0))) / SUM(ISNULL(A.ValorOrcAcum,0))) * 100 ELSE 100 END PDesvioAcumMAlt '  
    
            SET @sOrderBy = ' ORDER BY PC.Centro, ' +
                               ' A.Ano, ' +
                               ' A.Mes '
    
            SET @sGroupBy = ' GROUP BY PC.Centro, ' +
                                ' PC.Descricao, ' +
                                ' PC.TipoConta, ' +
                                ' A.Ano, ' +
                                ' A.Mes '
        END
    END
    ELSE
    BEGIN
        IF @OptionContaOrigem = 1
        BEGIN

            SET @sQuery =@sQuery + 'SELECT PC.Centro, ' +  
                                ' PC.Descricao, ' +  
                                ' PC.TipoConta, ' +  
                                ' A.Conta, ' +  
                                ' A.DescricaoConta, ' +  
                                ' '''' Ano, ' +  
                                ' '''' Mes, ' +  
                                ' SUM(ISNULL(A.ValorOrcP,0))  ValorOrcP, ' +  
                                ' SUM(ISNULL(A.ValorOrcAnt,0)) ValorOrcAnt, ' +  
                                ' SUM(ISNULL(A.ValorOrcAcum,0)) ValorOrcAcum, ' +  
                                ' SUM(ISNULL(A.ValorRealP,0)) ValorRealP, ' +  
                                ' SUM(ISNULL(A.ValorRealAnt,0)) ValorRealAnt, ' +  
                                ' SUM(ISNULL(A.ValorRealAcum,0)) ValorRealAcum, ' +  
                                -- moeda alternativa  
                                ' SUM(ISNULL(A.ValorRealPMAlt,0)) ValorRealPMAlt, ' +  
                                ' SUM(ISNULL(A.ValorRealAntMAlt,0)) ValorRealAntMAlt, ' +  
                                ' SUM(ISNULL(A.ValorRealAcumMAlt,0)) ValorRealAcumMAlt, ' +  
                                -- desvio  
                                ' SUM(ISNULL(A.ValorRealP,0)) - SUM(ISNULL(A.ValorOrcP,0)) DesvioP, ' +  
                                ' CASE WHEN SUM(ISNULL(A.ValorOrcP,0)) <> 0 THEN ((SUM(ISNULL(A.ValorRealP,0)) - SUM(ISNULL(A.ValorOrcP,0))) / SUM(ISNULL(A.ValorOrcP,0))) * 100  WHEN SUM(ISNULL(A.ValorOrcP,0)) = 0 AND SUM(ISNULL(A.ValorRealP,0)) = 0 THEN 0 ELSE 100 END PDesvioP, ' +  
                                ' SUM(ISNULL(A.ValorRealAnt,0)) - SUM(ISNULL(A.ValorOrcAnt,0)) DesvioAnt, ' +  
                                ' CASE WHEN SUM(ISNULL(A.ValorOrcAnt,0)) <> 0  THEN ((SUM(ISNULL(A.ValorRealAnt,0)) - SUM(ISNULL(A.ValorOrcAnt,0))) / SUM(ISNULL(A.ValorOrcAnt,0))) * 100  WHEN SUM(ISNULL(A.ValorOrcAnt,0)) = 0 AND SUM(ISNULL(A.ValorRealAnt,0)) = 0 THEN 0 ELSE 100 END PDesvioAnt, ' +  
                                ' SUM(ISNULL(A.ValorRealAcum,0)) - SUM(ISNULL(A.ValorOrcAcum,0)) DesvioAcum, ' +  
                                ' CASE WHEN SUM(ISNULL(A.ValorOrcAcum,0)) <> 0  THEN ((SUM(ISNULL(A.ValorRealAcum,0)) - SUM(ISNULL(A.ValorOrcAcum,0))) / SUM(ISNULL(A.ValorOrcAcum,0))) * 100  WHEN SUM(ISNULL(A.ValorOrcAcum,0)) = 0 AND SUM(ISNULL(A.ValorRealAcum,0)) = 0 THEN 0 ELSE 100 END PDesvioAcum, ' + 
                                -- desvio na moeda alternativa (Os valores orcamentados vem sempre na moeda do parametro)  
                                ' SUM(ISNULL(A.ValorRealPMAlt,0)) - SUM(ISNULL(A.ValorOrcP,0)) DesvioPMAlt, ' +  
                                ' CASE WHEN SUM(ISNULL(A.ValorOrcP,0)) <> 0 THEN ((SUM(ISNULL(A.ValorRealPMAlt,0)) - SUM(ISNULL(A.ValorOrcP,0))) / SUM(ISNULL(A.ValorOrcP,0))) * 100  WHEN SUM(ISNULL(A.ValorOrcP,0)) = 0 AND SUM(ISNULL(A.ValorRealPMAlt,0)) = 0 THEN 0 ELSE 100 END PDesvioPMAlt, ' +  
                                ' SUM(ISNULL(A.ValorRealAntMAlt,0)) - SUM(ISNULL(A.ValorOrcAnt,0)) DesvioAntMAlt, ' +  
                                ' CASE WHEN SUM(ISNULL(A.ValorOrcAnt,0)) <> 0  THEN ((SUM(ISNULL(A.ValorRealAntMAlt,0)) - SUM(ISNULL(A.ValorOrcAnt,0))) / SUM(ISNULL(A.ValorOrcAnt,0))) * 100  WHEN SUM(ISNULL(A.ValorOrcAnt,0)) = 0 AND SUM(ISNULL(A.ValorRealAntMAlt,0)) = 0 THEN 0 ELSE 100 END PDesvioAntMAlt, ' +  
                                ' SUM(ISNULL(A.ValorRealAcumMAlt,0)) - SUM(ISNULL(A.ValorOrcAcum,0)) DesvioAcumMAlt, ' +  
                                ' CASE WHEN SUM(ISNULL(A.ValorOrcAcum,0)) <> 0  THEN ((SUM(ISNULL(A.ValorRealAcumMAlt,0)) - SUM(ISNULL(A.ValorOrcAcum,0))) / SUM(ISNULL(A.ValorOrcAcum,0))) * 100  WHEN SUM(ISNULL(A.ValorOrcAcum,0)) = 0 AND SUM(ISNULL(A.ValorRealAcumMAlt,0)) = 0 THEN 0 ELSE 100 END PDesvioAcumMAlt '  
        
            SET @sOrderBy = ' ORDER BY PC.Centro, ' +
                               ' A.Conta '
                               --' A.Ano '

            SET @sGroupBy = ' GROUP BY PC.Centro, ' +
                               ' PC.Descricao, ' +
                               ' PC.TipoConta, ' +
                               ' A.Conta, '    +
                               ' A.DescricaoConta '
                               --' A.Ano '
        END
        ELSE
        BEGIN
        
            SET @sQuery = @sQuery + 'SELECT PC.Centro, ' + 
                                    ' PC.Descricao, ' +  
                                    ' PC.TipoConta, ' +  
                                    ' '''' Conta, ' +  
                                    ' '''' DescricaoConta, ' +  
                                    ' '''' Ano, ' +  
                                    ' '''' Mes, ' +  
                                    ' SUM(ISNULL(A.ValorOrcP,0))  ValorOrcP, ' +  
                                    ' SUM(ISNULL(A.ValorOrcAnt,0)) ValorOrcAnt, ' +  
                                    ' SUM(ISNULL(A.ValorOrcAcum,0)) ValorOrcAcum, ' +  
                                    ' SUM(ISNULL(A.ValorRealP,0)) ValorRealP, ' +  
                                    ' SUM(ISNULL(A.ValorRealAnt,0)) ValorRealAnt, ' +  
                                    ' SUM(ISNULL(A.ValorRealAcum,0)) ValorRealAcum,  ' +  
                                    -- moeda alternativa  
                                    ' SUM(ISNULL(A.ValorRealPMAlt,0)) ValorRealPMAlt, ' +  
                                    ' SUM(ISNULL(A.ValorRealAntMAlt,0)) ValorRealAntMAlt, ' +  
                                    ' SUM(ISNULL(A.ValorRealAcumMAlt,0)) ValorRealAcumMAlt,  ' +  
                                    -- desvios  
                                    ' SUM(ISNULL(A.ValorRealP,0)) - SUM(ISNULL(A.ValorOrcP,0)) DesvioP, ' +  
                                    ' CASE WHEN SUM(ISNULL(A.ValorOrcP,0)) <> 0 THEN ((SUM(ISNULL(A.ValorRealP,0)) - SUM(ISNULL(A.ValorOrcP,0))) / SUM(ISNULL(A.ValorOrcP,0))) * 100  WHEN SUM(ISNULL(A.ValorOrcP,0)) = 0 AND SUM(ISNULL(A.ValorRealP,0)) = 0 THEN 0 ELSE 100 END PDesvioP, ' +  
                                    ' SUM(ISNULL(A.ValorRealAnt,0)) - SUM(ISNULL(A.ValorOrcAnt,0)) DesvioAnt, ' +  
                                    ' CASE WHEN SUM(ISNULL(A.ValorOrcAnt,0)) <> 0  THEN ((SUM(ISNULL(A.ValorRealAnt,0)) - SUM(ISNULL(A.ValorOrcAnt,0))) / SUM(ISNULL(A.ValorOrcAnt,0))) * 100  WHEN SUM(ISNULL(A.ValorOrcAnt,0)) = 0 AND SUM(ISNULL(A.ValorRealAnt,0)) = 0 THEN 0 ELSE 100 END PDesvioAnt, ' +  
                                    ' SUM(ISNULL(A.ValorRealAcum,0)) - SUM(ISNULL(A.ValorOrcAcum,0)) DesvioAcum, ' +  
                                    ' CASE WHEN SUM(ISNULL(A.ValorOrcAcum,0)) <> 0  THEN ((SUM(ISNULL(A.ValorRealAcum,0)) - SUM(ISNULL(A.ValorOrcAcum,0))) / SUM(ISNULL(A.ValorOrcAcum,0))) * 100  WHEN SUM(ISNULL(A.ValorOrcAcum,0)) = 0 AND SUM(ISNULL(A.ValorRealAcum,0)) = 0 THEN 0 ELSE 100 END PDesvioAcum, ' +  
                                    -- desvio na moeda alternativa (Os valores orcamentados vem sempre na moeda do parametro)  'PriGlobal: IGNORE
                                    
                                    ' SUM(ISNULL(A.ValorRealPMAlt,0)) - SUM(ISNULL(A.ValorOrcP,0)) DesvioPMAlt, ' +  
                                    ' CASE WHEN SUM(ISNULL(A.ValorOrcP,0)) <> 0 THEN ((SUM(ISNULL(A.ValorRealPMAlt,0)) - SUM(ISNULL(A.ValorOrcP,0))) / SUM(ISNULL(A.ValorOrcP,0))) * 100  WHEN SUM(ISNULL(A.ValorOrcP,0)) = 0 AND SUM(ISNULL(A.ValorRealPMAlt,0)) = 0 THEN 0 ELSE 100 END PDesvioPMAlt, ' +  
                                    ' SUM(ISNULL(A.ValorRealAntMAlt,0)) - SUM(ISNULL(A.ValorOrcAnt,0)) DesvioAntMAlt, ' +  
                                    ' CASE WHEN SUM(ISNULL(A.ValorOrcAnt,0)) <> 0  THEN ((SUM(ISNULL(A.ValorRealAntMAlt,0)) - SUM(ISNULL(A.ValorOrcAnt,0))) / SUM(ISNULL(A.ValorOrcAnt,0))) * 100  WHEN SUM(ISNULL(A.ValorOrcAnt,0)) = 0 AND SUM(ISNULL(A.ValorRealAntMAlt,0)) = 0 THEN 0 ELSE 100 END PDesvioAntMAlt, ' +  
                                    ' SUM(ISNULL(A.ValorRealAcumMAlt,0)) - SUM(ISNULL(A.ValorOrcAcum,0)) DesvioAcumMAlt, ' +  
                                    ' CASE WHEN SUM(ISNULL(A.ValorOrcAcum,0)) <> 0  THEN ((SUM(ISNULL(A.ValorRealAcumMAlt,0)) - SUM(ISNULL(A.ValorOrcAcum,0))) / SUM(ISNULL(A.ValorOrcAcum,0))) * 100  WHEN SUM(ISNULL(A.ValorOrcAcum,0)) = 0 AND SUM(ISNULL(A.ValorRealAcumMAlt,0)) = 0 THEN 0 ELSE 100 END PDesvioAcumMAlt '  
    
            SET @sOrderBy = ' ORDER BY PC.Centro  '
                               --' A.Ano '
    
            SET @sGroupBy = ' GROUP BY PC.Centro, ' +
                               ' PC.Descricao, ' +
                               ' PC.TipoConta '
                               --' A.Ano '

        END
    END

    SET @sQuery =  @sQuery + ' FROM #AnaliseCCPlurianual A, PlanoCentros PC  WHERE 1 = 1'

    SET @sQuery = @sQuery + ' AND PC.Centro = A.CentroCusto AND PC.Ano=A.Ano'

    /* Initial Year */
    SET @sQuery = @sQuery + ' AND A.Ano >= ' + CONVERT(VARCHAR,@AnoInicial, 112)

    /* End Year */
    SET @sQuery = @sQuery +  ' AND A.Ano <= ' + CONVERT(VARCHAR,@AnoFinal, 112)

    EXECUTE (@sQuery + @sGroupBy + @sOrderBy)

    /***** 9. Update total values of centros *****/

    SET @CentroInicial = ISNULL(@CentroInicial,'')
    SET @CentroFinal   = ISNULL(@CentroFinal,'')

    /***** Constrói o filtro para os centros de custo que devem ser inseridos *****/
    IF @OptionContaSemValor = 0
    BEGIN

        /* Apenas contas com valores */
        SET @sWhereCentro =''

        IF @CentroInicial <> '' OR @CentroFinal <> ''
        BEGIN
            SET @sWhereCentro = '(CENTRO >= ''' + @CentroInicial + ''' OR Centro = LEFT(''' + @CentroInicial + ''',LEN(Centro)))'

            IF @CentroFinal <> ''
                SET @sWhereCentro = @sWhereCentro + 'AND CENTRO <= ''' + @CentroFinal + ''''
        END

        --PRINT @sWhereCentro

        --SELECCIONA TODAS AS CONTAS RELACIONADAS COM OS CENTROS DE CUSTO EXISTENTES
        --INTO INCLUI AS CONTAS RAZÃO, INTEGRADORAS E DE MOVIMENTO
        IF @OptionContaOrigem = 1
            SET @sQuery = 'INSERT INTO #Another (Centro,Descricao,TipoCentro,PDesvioAcum,PDesvioAnt,PDesvioP,PDesvioAcumMAlt,PDesvioAntMAlt,PDesvioPMAlt)' +
                          'SELECT DISTINCT Centro, Descricao, TipoConta, 0, 0, 0, 0, 0, 0' +
                          ' FROM PlanoCentros WITH(NOLOCK) ' +
                          'WHERE Ano>=' + CONVERT(VARCHAR,@AnoInicial, 112) + ' AND Ano<=' + CONVERT(VARCHAR,@AnoFinal, 112) +
                           CASE WHEN @sWhereCentro <> '' THEN ' AND (' + @sWhereCentro + ')' ELSE '' END
        ELSE
            SET @sQuery = 'INSERT INTO #Another (Centro,Descricao,TipoCentro,PDesvioAcum,PDesvioAnt,PDesvioP,PDesvioAcumMAlt,PDesvioAntMAlt,PDesvioPMAlt)' +
                          'SELECT DISTINCT Centro, Descricao, TipoConta, 0, 0, 0, 0, 0, 0' +
                          ' FROM PlanoCentros WITH(NOLOCK) WHERE Ano>=' + CONVERT(VARCHAR,@AnoInicial, 112) + ' AND Ano<=' + CONVERT(VARCHAR,@AnoFinal, 112) + ' AND Centro NOT IN(SELECT DISTINCT Centro FROM #Another) ' + 
                          CASE WHEN @sWhereCentro <> '' THEN ' AND (' + @sWhereCentro + ')' ELSE '' END
        --PRINT @sQuery
        EXECUTE (@sQuery)
    END
    ELSE
    BEGIN
        /* Contas sem valores */
        IF @OptionContaOrigem = 1
            --SELECCIONA UM REGISTO PARA CADA CENTRO DE CUSTO QUE AINDA NÃO EXISTA NA TABELA #Another
            INSERT INTO #Another (Centro,Descricao,TipoCentro,PDesvioAcum,PDesvioAnt,PDesvioP,PDesvioAcumMAlt,PDesvioAntMAlt,PDesvioPMAlt)
            SELECT DISTINCT PC.Centro, PC.Descricao, PC.TipoConta, 0, 0, 0, 0, 0, 0
            FROM PlanoCentros PC WITH(NOLOCK) 
            WHERE Ano >= @AnoInicial AND
                  Ano <= @AnoFinal   

        ELSE
            INSERT INTO #Another (Centro,Descricao,TipoCentro,PDesvioAcum,PDesvioAnt,PDesvioP,PDesvioAcumMAlt,PDesvioAntMAlt,PDesvioPMAlt)
            SELECT DISTINCT PC.Centro, PC.Descricao, PC.TipoConta, 0, 0, 0, 0, 0, 0
            FROM PlanoCentros PC WITH(NOLOCK) 
            WHERE PC.Centro NOT IN (SELECT DISTINCT Centro FROM #Another) AND
                  PC.Ano >= @AnoInicial AND
                  PC.Ano <= @AnoFinal   
    END

    DECLARE tempCursor2 CURSOR READ_ONLY FAST_FORWARD FOR
        SELECT Centro,  Conta FROM #Another WHERE Conta IS NULL

    OPEN tempCursor2
    FETCH NEXT FROM tempCursor2 INTO @CentroCusto, @Conta

    WHILE (@@fetch_status <> -1) AND (@@fetch_status <> -2)
    BEGIN 
        SET @sQuery = ' UPDATE  #Another ' +
                      'SET ValorOrcAnt = (SELECT SUM(ValorOrcAnt)  FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), '  +
                      ' ValorOrcP      = (SELECT SUM(ValorOrcP)    FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), '     +
                      ' ValorOrcAcum   = (SELECT SUM(ValorOrcAcum) FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), '     +
                      ' ValorRealP     = (SELECT SUM(ValorRealP)   FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), '   +
                      ' ValorRealAnt   = (SELECT SUM(ValorRealAnt) FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), ' +
                      ' ValorRealAcum  = (SELECT SUM(ValorRealAcum)FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), ' +
                      -- moeda alternativa  
                      ' ValorRealPMAlt   = (SELECT SUM(ValorRealPMAlt)   FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), '   +  
                      ' ValorRealAntMAlt = (SELECT SUM(ValorRealAntMAlt) FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), ' +  
                      ' ValorRealAcumMAlt= (SELECT SUM(ValorRealAcumMAlt)FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), ' +  
                      --desvios (Valor)
                      ' DesvioP        = (SELECT SUM(DesvioP)   FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), '  +
                      ' DesvioAnt      = (SELECT SUM(DesvioAnt) FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), '  +
                      ' DesvioAcum     = (SELECT SUM(DesvioAcum)FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), '  +
                      -- desvios (percentagem)
                      ' PDesvioP       = (SELECT CASE WHEN SUM(ISNULL(ValorOrcP,0))   <> 0 THEN ((SUM(ISNULL(ValorRealP,0))- SUM(ISNULL(ValorOrcP,0)))   / SUM(ISNULL(ValorOrcP,0)))   * 100 ELSE 100 END FROM #Another WHERE Centro  LIKE ''' + @CentroCusto + '%''), '  +
                      ' PDesvioAnt     = (SELECT CASE WHEN SUM(ISNULL(ValorOrcAnt,0)) <> 0 THEN ((SUM(ISNULL(ValorRealAnt,0))- SUM(ISNULL(ValorOrcAnt,0))) / SUM(ISNULL(ValorOrcAnt,0))) * 100 ELSE 100 END FROM #Another WHERE Centro  LIKE ''' + @CentroCusto + '%''), '  +
                      ' PDesvioAcum    = (SELECT CASE WHEN SUM(ISNULL(ValorOrcAcum,0))<> 0 THEN ((SUM(ISNULL(ValorRealAcum,0))- SUM(ISNULL(ValorOrcAcum,0)))/ SUM(ISNULL(ValorOrcAcum,0)))* 100 ELSE 100 END FROM #Another WHERE Centro  LIKE ''' + @CentroCusto + '%''), '   +
                      -- desvios moeda alternativa (Valor)
                      ' DesvioPMAlt    = (SELECT SUM(DesvioPMAlt)   FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), '  +  
                      ' DesvioAntMAlt  = (SELECT SUM(DesvioAntMAlt) FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), '  +  
                      ' DesvioAcumMAlt = (SELECT SUM(DesvioAcumMAlt)FROM #Another WHERE Centro LIKE ''' + @CentroCusto + '%''), '  +  
                      -- desvios moeda alternativa (percentagem)
                      ' PDesvioPMAlt   = (SELECT CASE WHEN SUM(ISNULL(ValorOrcP,0))   <> 0 THEN ((SUM(ISNULL(ValorRealPMAlt,0))   - SUM(ISNULL(ValorOrcP,0)))   / SUM(ISNULL(ValorOrcP,0)))   * 100  WHEN SUM(ISNULL(ValorOrcP,0))   = 0 AND SUM(ISNULL(ValorRealPMAlt,0))   = 0 THEN 0 ELSE 100 END FROM #Another WHERE Centro  LIKE ''' + @CentroCusto + '%''), '  +  
                      ' PDesvioAntMAlt = (SELECT CASE WHEN SUM(ISNULL(ValorOrcAnt,0)) <> 0 THEN ((SUM(ISNULL(ValorRealAntMAlt,0)) - SUM(ISNULL(ValorOrcAnt,0))) / SUM(ISNULL(ValorOrcAnt,0))) * 100  WHEN SUM(ISNULL(ValorOrcAnt,0)) = 0 AND SUM(ISNULL(ValorRealAntMAlt,0)) = 0 THEN 0 ELSE 100 END FROM #Another WHERE Centro  LIKE ''' + @CentroCusto + '%''), '  +  
                      ' PDesvioAcumMAlt= (SELECT CASE WHEN SUM(ISNULL(ValorOrcAcum,0))<> 0 THEN ((SUM(ISNULL(ValorRealAcumMAlt,0))- SUM(ISNULL(ValorOrcAcum,0)))/ SUM(ISNULL(ValorOrcAcum,0)))* 100  WHEN SUM(ISNULL(ValorOrcAcum,0))= 0 AND SUM(ISNULL(ValorRealAcumMAlt,0))= 0 THEN 0 ELSE 100 END FROM #Another WHERE Centro  LIKE ''' + @CentroCusto + '%'') '       +  
                      ' WHERE Centro =  ''' + @CentroCusto + '''' +
                      '   AND Conta  IS NULL'

        --print @sQuery
        EXECUTE (@sQuery)

        FETCH NEXT FROM tempCursor2 INTO @CentroCusto, @Conta
    END
    CLOSE tempCursor2
    DEALLOCATE tempCursor2

    SET @sQuery = 'SELECT * FROM #Another ORDER BY Centro, Conta, Ano, Mes'

    EXECUTE (@sQuery)

    /* Drop the temporal tables */
    DROP TABLE #Another
    DROP TABLE #AnaliseCCPlurianual
    DROP TABLE #NewOrigensOrc
GO
--  
-- [COP_ActualizaOrcamentoVenda] - COP_ActualizaOrcamentoVenda
--  
-- Copia os valores de venda de um orçamento para outro sempre que os codigos do itens sejam iguais.
-- Pode ou não antes de copiar limpar os preços de venda do orçamento de destino.  
--
ALTER PROCEDURE [dbo].[COP_ActualizaOrcamentoVenda]
(
   @OrcIDOrigem INTEGER
,@OrcIDDestino INTEGER
,@ArrMoeda INTEGER = 2
,@LimpaVenda BIT = 0
)
AS  
BEGIN  
	DECLARE @DecDC SmallINT

	DECLARE @ItemCod AS NVARCHAR(20)

	DECLARE @Diverso AS DECIMAL(30,10)
	DECLARE @Equipamento AS DECIMAL(30,10)
	DECLARE @Material AS DECIMAL(30,10)
	DECLARE @Pessoal AS DECIMAL(30,10)
	
	SELECT @DecDC = DecDC FROM Orcamentos_Orcamento WHERE OrcId = @OrcIDDestino

	IF @LimpaVenda = 1
	BEGIN
			UPDATE Orcamentos_ItemValores
				SET Diverso = 0
				, Equipamento = 0
				, Material = 0
				, Pessoal = 0
			 WHERE ParentId IN (SELECT Itemid FROM Orcamentos_Item WHERE OrcId = @OrcIDDestino)
			   AND Modo = 1
	END

	DECLARE XCURSOR CURSOR FORWARD_ONLY FOR   
		SELECT OI.ItemCod
		  FROM Orcamentos_ItemValores OIV
		 INNER JOIN Orcamentos_Item OI ON OI.Itemid = OIV.ParentId
		 WHERE OI.OrcId = @OrcIDDestino
		   AND OI.IsGroup = 0
		   AND OIV.Modo = 1
	    FOR UPDATE OF OIV.Diverso, OIV.Equipamento, OIV.Material, OIV.Pessoal
				
	OPEN XCURSOR

	FETCH NEXT FROM XCURSOR 
	INTO @ItemCod

	WHILE @@FETCH_STATUS = 0
	BEGIN	

		SET @Diverso = NULL
		SET @Equipamento = NULL
		SET @Material = NULL
		SET @Pessoal = NULL

	    SELECT @Diverso=OIV.Diverso
		, @Equipamento = OIV.Equipamento
			, @Material = OIV.Material
			, @Pessoal = OIV.Pessoal
		  FROM Orcamentos_ItemValores OIV
		 INNER JOIN Orcamentos_Item OI ON OI.Itemid = OIV.ParentId
		 WHERE OI.ItemCod = @ItemCod
		   AND OI.IsGroup = 0
		   AND OIV.Modo = 1
		   AND OI.OrcId = @OrcIDOrigem

		IF @Diverso IS NOT NULL
		BEGIN
			UPDATE Orcamentos_ItemValores
				SET Diverso = ROUND(@Diverso, @DecDC)
				, Equipamento = ROUND(@Equipamento, @DecDC)
				, Material = ROUND(@Material, @DecDC)
				, Pessoal = ROUND(@Pessoal, @DecDC)
				WHERE CURRENT OF XCURSOR
		END

		FETCH NEXT FROM XCURSOR 
		INTO @ItemCod
	END

	CLOSE XCURSOR
	DEALLOCATE XCURSOR

    EXEC COP_RecalcBudget @OrcIDDestino, 1, @ArrMoeda

END
GO
ALTER PROCEDURE [dbo].[COP_ControloActualizaComponentes]
( 
	@ObraID UNIQUEIDENTIFIER,
	@AbateTrabalhosMenos BIT = 1,
    @CustosNoInicioTarefa BIT = 1
) AS

BEGIN
	
	DECLARE @Module INTEGER; SET @Module = 2 -- Fixo em execução

	DECLARE @OrcId INTEGER	
	DECLARE @DecDI INTEGER
	DECLARE @Nivel INT
	
	SELECT TOP 1 @OrcId = O.OrcId, @DecDI = O.DecDI
	  FROM Orcamentos_Orcamento O 
	  WHERE O.ObraID = @ObraID AND O.PropostaBase = 1 AND O.OrcPrincipal = 1

	EXEC STD_DropTempTable #TmpEstrutura
	EXEC STD_DropTempTable #TmpTotNatPln 
	EXEC STD_DropTempTable #TmpTotais
	EXEC STD_DropTempTable #TmpOrcamentosItem
	
	CREATE TABLE #TmpTotais (SubEmpId Integer, Data DATETIME, ComponenteId INTEGER, Quant FLOAT, Valor FLOAT)
	
	-- SE TEM PLANEAMENTO
	IF EXISTS(SELECT TOP 1 1 FROM Diagramas_CronoFinanceiro WHERE OrcamentoId = @OrcId AND FilePathInUse = 1 AND ModuleId = @Module) 
	BEGIN

		SELECT DA.ItemId, DA.ActivityId, DA.OrcId, CF.ModuleId, DATEADD(MM, MONTH(CASE WHEN @CustosNoInicioTarefa = 1 THEN CF.StartDate ELSE CF.CurrentDate END)-1, DATEADD(YYYY, YEAR(CASE WHEN @CustosNoInicioTarefa = 1 THEN CF.StartDate ELSE CF.CurrentDate END)-1900,0))  AS Data
			, CASE WHEN OI.PrecoExecFormula * OI.QuantExec <> 0 THEN CF.Cost / (OI.PrecoExecFormula * OI.QuantExec) ELSE 0 END AS Percentage
		 INTO #TmpTotNatPln
		 FROM Diagramas_CronoFinanceiro CF 
				 INNER JOIN Diagramas_Actividades DA ON DA.ActivityId = CF.ActivityId AND DA.ModuleId = CF.ModuleId
				 INNER JOIN Orcamentos_Item OI ON DA.ItemId = OI.ItemId 
				 LEFT JOIN Orcamentos_ItemValores OIV ON DA.ItemId = OIV.ParentId AND OIV.Modo = @Module
		 WHERE CF.OrcamentoId = @OrcId AND CF.FilePathInUse = 1 AND CF.ModuleId = @Module
 
		SET @Nivel = 0
		SELECT OI.ItemId, OI.SubEmpId, ParentId, OI.IsGroup, @Nivel AS Nivel, OI.QuantExec, DA.ActivityId
		  INTO #TmpEstrutura
		  FROM Orcamentos_Item OI 
			   LEFT JOIN Diagramas_Actividades DA ON OI.ItemId = DA.ItemId AND DA.OrcId = OI.OrcId AND DA.ModuleId = @Module AND DA.Selected = 1
		  WHERE OI.OrcId = @OrcId AND OI.ParentId = -1  
		
		WHILE @@ROWCOUNT > 0
		BEGIN
			SET @Nivel = @Nivel + 1
			INSERT INTO #TmpEstrutura (ItemID, SubEmpId, ParentId, IsGroup, Nivel, QuantExec, ActivityId)
			SELECT OI.ItemId, OI.SubEmpId, OI.ParentId, OI.IsGroup, @Nivel, OI.QuantExec, ISNULL(DA.ActivityId, T.ActivityId)
			  FROM Orcamentos_Item OI
				   INNER JOIN #TmpEstrutura T ON T.Nivel = (@Nivel - 1) AND OI.ParentId = T.ItemId
				   LEFT JOIN Diagramas_Actividades DA ON OI.ItemId = DA.ItemId AND DA.OrcId = OI.OrcId AND DA.ModuleId = @Module AND DA.Selected = 1
		  WHERE OI.OrcId = @OrcId
		END

		-- Agrupar e totalizar os valores numa tabela temporária                      
		INSERT INTO #TmpTotais(SubEmpId, Data, ComponenteId, Quant, Valor)
		SELECT SubEmpId, Data, ComponenteId, SUM(Quant) as Quant, Sum(Valor) as Valor
		  FROM (
				SELECT IsNull(T.SubEmpId,-1) SubEmpId, CF.Data, OTIO.ComponenteId
					, CF.Percentage * (OTIO.QuantTotal / T.QuantExec * (T.QuantExec - IsNull(TBLTMenos.TMenosVlr, 0)))   AS Quant
					, CF.Percentage * (OTIO.QuantTotal / T.QuantExec * (T.QuantExec - IsNull(TBLTMenos.TMenosVlr, 0))) * ROUND(OTIO.PrecoBase * (1.0 - (OTIO.DescontoComercial / 100.0)) * (1 + (OTIO.Sobrecusto / 100.0)), @DecDI) As Valor
				  FROM #TmpEstrutura T
					   INNER JOIN #TmpTotNatPln CF ON T.ActivityId = CF.ActivityId AND T.IsGroup = 0
					   INNER JOIN Orcamentos_TrabItemOrca OTIO ON OTIO.ItemID = T.ItemId AND OTIO.Modo = @Module
				       LEFT JOIN (SELECT AI.ItemID, Sum(TMenosQuantExec) TMenosVlr
								FROM COP_AutoItems AI
									 INNER JOIN COP_Autos A ON AI.AutoID = A.ID
									 INNER JOIN Orcamentos_Item OI ON A.OrcamentoID = OI.OrcId AND AI.ItemID = OI.ItemId
								WHERE @AbateTrabalhosMenos = 1 AND AI.TMenosQuant <> 0 AND A.ObraID = @ObraID AND OI.OrcId = @OrcId 
								GROUP BY AI.ItemID) TBLTMenos ON T.ItemId = TBLTMenos.ItemID 
				 WHERE T.IsGroup = 0 AND T.QuantExec <> 0
			) TBL
		GROUP BY SubEmpId, Data, ComponenteId 
	END 
	ELSE BEGIN 
		--Não tem planeamento => todo o valor na data de consignação
		
		SELECT OI.ItemId, OI.ClasseId, OI.SubEmpId, OI.QuantExec AS QtExecOrig, OI.QuantExec - IsNull(TBLTMenos.TMenosQtd,0) as QuantExec, OI.PrecoExecFormula
			, OI.OrcId, OI.IsGroup 
		  INTO #TmpOrcamentosItem
		  FROM Orcamentos_Item OI
			   LEFT JOIN (SELECT AI.ItemID, Sum(TMenosQuantExec) TMenosQtd
							FROM COP_AutoItems AI
								 INNER JOIN COP_Autos A ON AI.AutoID = A.ID 
							     INNER JOIN Orcamentos_Item OI ON A.OrcamentoID = OI.OrcId AND AI.ItemID = OI.ItemId 
						   WHERE @AbateTrabalhosMenos = 1 AND A.ObraID = @ObraID AND A.OrcamentoID = @OrcId AND AI.TMenosQuant <> 0
						   GROUP BY AI.ItemID 
						  ) TBLTMenos ON OI.ItemId = TBLTMenos.ItemID 
		 WHERE OI.OrcId = @OrcId AND OI.QuantExec<>0

		DECLARE @MesConsignacao as DATETIME
		SET @MesConsignacao = IsNull( (SELECT DataConsignacao FROM COP_Obras Where ID = @ObraId),GETDATE())
		SET @MesConsignacao = DATEADD(MM, MONTH(@MesConsignacao)-1, DATEADD(YYYY, YEAR(@MesConsignacao)-1900,0)) 

		INSERT INTO #TmpTotais(SubEmpId, ComponenteId, Data, Quant, Valor)
		SELECT SubEmpId, ComponenteId, Data, SUM(Quant) as Quant, SUM(Valor) as Valor

		 FROM (
				SELECT IsNull(OI.SubEmpId, -1) AS SubEmpId
					, OTIO.ComponenteId
					, @MesConsignacao AS Data
					, OTIO.QuantTotal / OI.QtExecOrig * OI.QuantExec AS Quant
					, (OTIO.QuantTotal / OI.QtExecOrig * OI.QuantExec) * ROUND(OTIO.PrecoBase * (1.0 - (OTIO.DescontoComercial / 100.0)) * (1 + (OTIO.Sobrecusto / 100.0)), @DecDI) As Valor
			  FROM #TmpOrcamentosItem OI
					   INNER JOIN Orcamentos_TrabItemOrca OTIO ON OTIO.ItemID = OI.ItemId AND OTIO.Modo = @Module 
				 WHERE OI.OrcId = @OrcId AND OI.IsGroup = 0
			  
			  ) TMPTBL
		 GROUP BY SubEmpId, ComponenteId, Data
		HAVING SUM(Quant) <> 0 OR SUM(Valor) <> 0
	
	END
	
	--actualizar os registos que já existem")
	UPDATE CC
	   SET CC.ValorCusto = ROUND(T.Valor, @DecDI),
		   CC.Qtd = T.Quant
	  FROM COP_CustosComponente CC
		   INNER JOIN #TmpTotais T ON ISNULL(CC.SubEmpId,-1) = IsNull(T.SubEmpId,-1)
							 AND CC.Data = T.Data 
							 AND T.ComponenteId = CC.ComponenteID
	                         
	  WHERE CC.ObraID = @ObraID
	  
	INSERT INTO COP_CustosComponente (ID, ObraID, ComponenteID, Data, SubEmpid, ValorCusto, Qtd, ValorExec, QtdExec)
	SELECT NEWID(), @ObraID, T.ComponenteId, T.Data, CASE WHEN T.SubEmpId = -1 THEN NULL ELSE T.SubEmpId END, T.Valor, T.Quant, 0, 0
	  FROM #TmpTotais T 
		   LEFT JOIN COP_CustosComponente CC ON ISNULL(CC.SubEmpId,-1) = IsNull(T.SubEmpId,-1) 
										AND CC.Data = T.Data 
										AND T.ComponenteId = CC.ComponenteID 
										AND CC.ObraID = @ObraID
		  INNER JOIN Precos_Componente PC ON PC.ComponenteId = T.ComponenteId
	  WHERE CC.ID IS NULL
  
	EXEC STD_DropTempTable #TmpEstrutura
	EXEC STD_DropTempTable #TmpTotNatPln 
	EXEC STD_DropTempTable #TmpTotais
	EXEC STD_DropTempTable #TmpOrcamentosItem

END
GO
--  
-- [COP_Orcamentos_TrabItemOrcaUpdate] - Update, Insert and Delete data on Orcamentos_TrabItemOrca table.   
--    

ALTER PROCEDURE [dbo].[COP_Orcamentos_TrabItemOrcaUpdate]  
	@SPType					INT					= 0, 
	@TrabItemOrcaId			INT					= -1 OUTPUT, 
	@TrabalhoOrcaId			INT					= -1, 
	@ComponenteId			INT					= -1, 
	@Rendimento				DECIMAL(30,10)		= 0,
	@Preco					DECIMAL(30,10)		= 0,
	@RendimentoUnitario		DECIMAL(30,10)		= 0,
	@QuantGasta				AS DECIMAL(30,10)	= 0,
	@PrecoBase				AS DECIMAL(30,10)	= 0,
	@DescontoComercial		AS DECIMAL(30,10)	= 0,
	@Sobrecusto				AS DECIMAL(30,10)	= 0,
	@Margem					AS DECIMAL(30,10)	= 0,
	@Modo					AS INTEGER			= 0,
	@Ordem					AS INTEGER			= 0,
	@TipoValor				AS INTEGER			= 0,
	@Posicao				AS INTEGER			= 0,
	@ItemID					AS INTEGER			= 0,
	@CustIndID				AS INTEGER			= 0,
	@Codigo					AS NVARCHAR(48)		= '',
	@Desig					AS NVARCHAR(100)	= '',
	@DesigLonga				AS NVARCHAR(4000)	= '',
	@Un						AS NVARCHAR(5)		= '',
	@QuantTotal             AS DECIMAL(30,10)	= 0,
	@Tipo					AS INTEGER			= 4, --Diversos
	@ItemPaiID				AS INTEGER			= NULL,
	@CustoTrabItemOrcaId	AS INTEGER			= NULL	
AS  
BEGIN  
		
	IF @SPType = 1               /* -=- Insert -=- */ 
		BEGIN
			DECLARE @MaxId int
			
			SELECT @MaxId = ISNULL(MAX(TrabItemOrcaId),0)+1
			FROM Orcamentos_TrabItemOrca
			WHERE TrabItemOrcaId > 0

			INSERT INTO Orcamentos_TrabItemOrca 
			       (TrabItemOrcaId,  TrabalhoOrcaId,  ComponenteId,  Rendimento,  Preco,  RendimentoUnitario,  PrecoBase,  DescontoComercial,  Sobrecusto,  Margem,  QuantidadeGasta,  Ordem,  TipoValor,  Posicao,  ItemID,  CustIndID,  Codigo,  Desig,  DesigLonga,  Un,  QuantTotal,  Modo,  Tipo,  ItemPaiID, CustoTrabItemOrcaId) 
			VALUES (        @MaxId, @TrabalhoOrcaId, @ComponenteId, @Rendimento, @Preco, @RendimentoUnitario, @PrecoBase, @DescontoComercial, @Sobrecusto, @Margem,      @QuantGasta, @Ordem, @TipoValor, @Posicao, @ItemID, @CustIndID, @Codigo, @Desig, @DesigLonga, @Un, @QuantTotal, @Modo, @Tipo, @ItemPaiID, @CustoTrabItemOrcaId)
			
			SET @TrabItemOrcaId = @MaxId

		END 

	ELSE IF @SPType = 2          /* -=- Update -=- */ 
		BEGIN 

			--Actualização do Recurso
			UPDATE Orcamentos_TrabItemOrca 
			   SET TrabalhoOrcaId			= @TrabalhoOrcaId
					, ComponenteId			= @ComponenteId 
					, Rendimento			= @Rendimento 
					, Preco					= @Preco
					, RendimentoUnitario	= @RendimentoUnitario
					, PrecoBase				= @PrecoBase
					, DescontoComercial		= @DescontoComercial
					, Sobrecusto			= @Sobrecusto
					, Margem				= @Margem
					, Ordem					= @Ordem
					, TipoValor				= @TipoValor
					, Posicao				= @Posicao
					, ItemID				= @ItemID
					, CustIndID				= @CustIndID
					, Codigo				= @Codigo
					, Desig					= @Desig
					, DesigLonga			= @DesigLonga
					, Un					= @Un
					, QuantTotal			= @QuantTotal
					, Modo					= @Modo
					, Tipo					= @Tipo
					, ItemPaiID				= @ItemPaiID
					, CustoTrabItemOrcaId   = @CustoTrabItemOrcaId
			 WHERE TrabItemOrcaId			= @TrabItemOrcaId
		END

	ELSE IF @SPType = 3          /* -=- Delete -=- */ 
		BEGIN

			-- Remoção do Recurso
			DELETE FROM Orcamentos_TrabItemOrca WHERE TrabItemOrcaId = @TrabItemOrcaId
			
		END
END
GO
ALTER PROCEDURE [dbo].[COP_Orcamentos_TrabalhoOrcaUpdate] 
	  @SPType			INT = 0
	, @TrabalhoOrcaId	INT = -1 output
	, @ItemId			INT = -1
	, @CustIndId		INT = NULL
	, @Modo				INT = NULL
	, @SourceId			INT = NULL
	, @Codigo			NVARCHAR (48) = ' '
	, @Desig			NVARCHAR (300) = ' '
	, @DesigLonga		VARCHAR (4000) = ' '
	, @Un				NVARCHAR (5) = NULL
	, @Quantidade		DECIMAL(30,10) = 1
	, @Observacoes		NVARCHAR(1024) = ''
	, @ParentTrabOrcaID	INT = NULL
	, @Ordem			INT = 0
	, @Posicao			INT = 0
	, @QuantTotal       DECIMAL(30,10) = 0
AS  
	IF @SPType = 1   /* -=- Insert -=- */ 
	BEGIN 
		SELECT @TrabalhoOrcaId = ISNULL(MAX(TrabalhoOrcaId),0) + 1 
		  FROM Orcamentos_TrabalhoOrca

		INSERT INTO Orcamentos_TrabalhoOrca 
				(  TrabalhoOrcaId,  ItemId,  CustIndId,  Modo,   SourceId,  Codigo,  Desig,  DesigLonga,  Un,  Quantidade,  Observacoes, ParentTrabalhoOrcaID,  Ordem,  Posicao, QuantTotal)
		VALUES  ( @TrabalhoOrcaId, @ItemId, @CustIndId, @Modo,  @SourceId, @Codigo, @Desig, @DesigLonga, @Un, @Quantidade, @Observacoes,    @ParentTrabOrcaID, @Ordem, @Posicao, @QuantTotal)
		
	END 
	ELSE IF @SPType = 2          /* -=- Update -=- */ 
	BEGIN 
		UPDATE Orcamentos_TrabalhoOrca 
		   SET ItemId = @ItemId 
			, CustIndId = @CustIndId 
			, Modo = @Modo 
			, SourceId = @SourceId 
			, Codigo = @Codigo 
			, Desig = @Desig
			, DesigLonga = @DesigLonga
			, Un = @Un
			, Quantidade = @Quantidade
			, Observacoes = @Observacoes
			, ParentTrabalhoOrcaID = @ParentTrabOrcaID
			, Ordem = @Ordem
			, Posicao = @Posicao
			, QuantTotal = @QuantTotal
		WHERE TrabalhoOrcaId = @TrabalhoOrcaId
	END
	ELSE IF @SPType = 3          /* -=- Delete -=- */
	BEGIN
		DELETE FROM Orcamentos_TrabalhoOrca
		 WHERE TrabalhoOrcaId = @TrabalhoOrcaId
	END
GO
ALTER PROCEDURE [dbo].[CBL_ApuramentoIVA_AnulaDesmarcacaoPendentesIVAExigivel] 
	(
		@Ano				AS SMALLINT,
		@TipoLancamento		AS VARCHAR(3),
		@Periodo			AS SMALLINT,
		@NumeroApuramento	AS INT
	)
AS
BEGIN

	-- Passo 1.
	-- Repõe a flag de IVA de Caixa dos documentos que tinham IVA Exigível à data do Apuramento de IVA
	UPDATE		BasContasCorrentes
	SET			IvaCaixa = 1
	FROM		BasContasCorrentes CC
	INNER JOIN	HistoricoApuraIVADocsIVAExigivel H WITH(NOLOCK)	ON	H.IdDoc				= CC.IdDoc 
																AND CC.IdDoc			= CC.IdDocOrigem		-- Só Pendentes
																AND H.Ano				= @Ano
																AND H.TipoLancamento	= @TipoLancamento
																AND H.Periodo			= @Periodo
																AND H.NumeroApuramento	= @NumeroApuramento

	-- Passo 2.
	-- Apaga o registo no Histórico de Documentos com IVA Exigível no Apuramento de IVA indicado
	-- OBS: Operação efectuada com plt.registos.remove

END
GO
ALTER  PROCEDURE [dbo].[COP_Orcamentos_PesosAcoUpdate]
	@SPType	int = 0,
	@PesosAcoId 	int = -1 output,
	@Diametro	nvarchar(50) = '',
	@Peso	decimal = -1
AS
	IF @SPType = 1			/* -=- Insert -=- */
		BEGIN
			DECLARE @MaxId int
			SELECT @MaxId = ISNULL(MAX(PesosAcoId),0)+1
				FROM Orcamentos_PesosAco
			INSERT INTO Orcamentos_PesosAco
			(PesosAcoId, Diametro, Peso)
			VALUES (@PesosAcoId, @Diametro, @Peso)
			SET @PesosAcoId = @MaxId
		END
	ELSE IF @SPType = 2			/* -=- Update -=- */
		BEGIN
			UPDATE Orcamentos_PesosAco
			SET Diametro = @Diametro,
			Peso = @Peso
			WHERE PesosAcoId = @PesosAcoId
		END
	ELSE IF @SPType = 3			/* -=- Delete -=- */
		BEGIN
			DELETE FROM Orcamentos_PesosAco
			WHERE PesosAcoId = @PesosAcoId
		END
GO
ALTER PROCEDURE [dbo].[GCP_ValidaActualizacao_Serie] @strModulo AS VARCHAR(1), @strFilial AS VARCHAR(3), @strTipoDoc AS VARCHAR(5), @strSerie AS VARCHAR(5), @intNumDoc AS INT, @datDataDoc AS DATETIME
AS
	DECLARE @strERRO           AS VARCHAR(512)
	DECLARE @bolSerieInactiva  AS BIT
	DECLARE @bolAlteraData     AS BIT
	DECLARE @datDataInicial    AS DATETIME
	DECLARE @datDataFinal      AS DATETIME 
	DECLARE @intLimiteInferior AS INT
	DECLARE @intLimiteSuperior AS INT
	DECLARE @strDataDoc        AS VARCHAR(12)
	DECLARE @strDataInicial    AS VARCHAR(12)
	DECLARE @strDataFinal      AS VARCHAR(12)
	DECLARE @strNumDoc         AS VARCHAR(12)
	DECLARE @intTipoDocumento  AS INT
	
	SET NOCOUNT ON

	IF @strModulo = 'V'
		SELECT TOP 1 @bolSerieInactiva = SerieInactiva, @datDataInicial = DataInicial, @datDataFinal = DataFinal, @intLimiteInferior = LimiteInferior, @intLimiteSuperior = LimiteSuperior, @bolAlteraData = AlterarData FROM SeriesVendas WHERE TipoDoc = @strTipoDoc AND Serie = @strSerie
	ELSE
		IF @strModulo = 'C'
			SELECT TOP 1 @bolSerieInactiva = SerieInactiva, @datDataInicial = DataInicial, @datDataFinal = DataFinal, @intLimiteInferior = LimiteInferior, @intLimiteSuperior = LimiteSuperior, @bolAlteraData = AlterarData FROM SeriesCompras WHERE TipoDoc = @strTipoDoc AND Serie = @strSerie
		ELSE
			IF @strModulo = 'S'
				SELECT TOP 1 @bolSerieInactiva = SerieInactiva, @datDataInicial = DataInicial, @datDataFinal = DataFinal, @intLimiteInferior = LimiteInferior, @intLimiteSuperior = LimiteSuperior, @bolAlteraData = AlterarData FROM SeriesStocks WHERE TipoDoc = @strTipoDoc AND Serie = @strSerie
			ELSE
				IF @strModulo = 'N'
					SELECT TOP 1 @bolSerieInactiva = SerieInactiva, @datDataInicial = DataInicial, @datDataFinal = DataFinal, @intLimiteInferior = LimiteInferior, @intLimiteSuperior = LimiteSuperior, @bolAlteraData = AlterarData FROM SeriesInternos WHERE TipoDoc = @strTipoDoc AND Serie = @strSerie
				ELSE
				BEGIN
					SET @strErro = 'O Modulo ' + @strModulo + ' não é reconhecido pela aplicação.'
					EXEC GCP_InsereErro 'E', 20006, @strERRO, @strModulo
					RETURN 
				END

	IF @@ROWCOUNT = 0
	BEGIN
		SET @strErro = 'A série ' + @strSerie + ' do documento ' + @strTipoDoc + ' não existe.'
		EXEC GCP_InsereErro 'E', 20001, @strERRO, @strSerie, @strTipoDoc
	END
	ELSE
	BEGIN
		IF @bolSerieInactiva <> 0
		BEGIN
			SET @strErro = 'A série ' + @strSerie + ' do Documento ' + @strTipoDoc + ' não está activa.'
			EXEC GCP_InsereErro 'E', 20002, @strERRO, @strSerie, @strTipoDoc
		END
		
		IF NOT (@intNumDoc BETWEEN @intLimiteInferior AND @intLimiteSuperior + 1)
		BEGIN
			SET @strNumDoc= LTRIM(RTRIM(STR(@intNumDoc)))
			SET @strErro = 'O número do documento ' + @strNumDoc + ' não respeita os limites definidos na série ' + @strSerie + ' do Documento ' + @strTipoDoc + '.'
			EXEC GCP_InsereErro 'E', 20007, @strERRO, @strNumDoc, @strSerie, @strTipoDoc
		END


		SET @datDataFinal = @datDataFinal + '23:59:59'

		IF NOT (@datDataDoc BETWEEN @datDataInicial AND @datDataFinal)
		BEGIN
			
			SET @strDataDoc = CONVERT(VARCHAR(12), @datDataDoc, 105)
			SET @strErro = 'A data do documento ' + @strDataDoc + ' não respeita os limites definidos na série ' + @strSerie + ' do Documento' + @strTipoDoc + '.'
			EXEC GCP_InsereErro 'E', 20003, @strERRO, @strDataDoc, @strSerie, @strTipoDoc
		END
		
		IF @bolAlteraData = 0 
		BEGIN
			IF @strModulo = 'V'
				BEGIN
					SELECT TOP 1 @intTipoDocumento = TipoDocumento FROM DocumentosVenda WHERE Documento = @strTipoDoc
					IF @intTipoDocumento <= 2
						SELECT TOP 1 @datDataInicial = cab.Data FROM CabecDoc cab INNER JOIN CabecDocStatus sta ON sta.IdCabecDoc=cab.Id INNER JOIN LinhasDoc lin ON lin.IdCabecDoc=cab.Id LEFT JOIN LinhasDoc lin2 ON lin2.IDLinhaEstorno=lin.Id WHERE cab.Filial = @strFilial AND cab.Serie = @strSerie AND cab.TipoDoc = @strTipoDoc AND cab.NumDoc < @intNumDoc AND lin.TipoLinha<>60 AND lin2.Id IS NULL AND sta.Anulado=0 ORDER BY cab.NumDoc DESC
					ELSE
						SELECT TOP 1 @datDataInicial = Data FROM CabecDoc WHERE Filial = @strFilial AND TipoDoc = @strTipoDoc AND Serie = @strSerie AND NumDoc < @intNumDoc ORDER BY NumDoc DESC
			    END
			ELSE
				IF @strModulo = 'C'
					SELECT TOP 1 @datDataInicial = cab.DataDoc FROM CabecCompras cab INNER JOIN CabecComprasStatus sta ON sta.IdCabecCompras=cab.Id INNER JOIN LinhasCompras lin ON lin.IdCabecCompras=cab.Id LEFT JOIN LinhasCompras lin2 ON lin2.IDLinhaEstorno=lin.Id WHERE cab.Filial = @strFilial AND cab.TipoDoc = @strTipoDoc AND cab.Serie = @strSerie AND cab.NumDoc < @intNumDoc AND lin.TipoLinha<>60 AND lin2.Id IS NULL AND sta.Anulado=0 ORDER BY cab.NumDoc DESC
				ELSE
					IF @strModulo = 'S'
						SELECT TOP 1 @datDataInicial = Data FROM CabecStk WHERE Filial = @strFilial AND TipoDoc = @strTipoDoc AND Serie = @strSerie AND NumDoc < @intNumDoc ORDER BY NumDoc DESC
					ELSE
						IF @strModulo = 'N'
							SELECT TOP 1 @datDataInicial = Data FROM CabecInternos WHERE Filial = @strFilial AND TipoDoc = @strTipoDoc AND Serie = @strSerie AND NumDoc < @intNumDoc ORDER BY NumDoc DESC
						

			IF @@ROWCOUNT > 0
				IF @datDataInicial > @datDataDoc
				BEGIN
					SET @strDataInicial = CONVERT(VARCHAR(10), @datDataInicial, 105)
					SET @strErro = 'A data do documento ' + @strTipoDoc + ' tem que ser posterior à data do documento anterior ' + @strDataInicial + ''
					EXEC GCP_InsereErro 'E', 20004, @strERRO, @strTipoDoc, @strDataInicial
				END

				

				IF @strModulo = 'V'
					SELECT TOP 1 @datDataFinal = Data FROM CabecDoc WHERE Filial = @strFilial AND TipoDoc = @strTipoDoc AND Serie = @strSerie AND NumDoc > @intNumDoc ORDER BY NumDoc DESC
				ELSE
					IF @strModulo = 'C'
						SELECT TOP 1 @datDataFinal = DataDoc FROM CabecCompras WHERE Filial = @strFilial AND TipoDoc = @strTipoDoc AND Serie = @strSerie AND NumDoc > @intNumDoc ORDER BY NumDoc DESC
					ELSE
						IF @strModulo = 'S'
							SELECT TOP 1 @datDataFinal = Data FROM CabecStk WHERE Filial = @strFilial AND TipoDoc = @strTipoDoc AND Serie = @strSerie AND NumDoc > @intNumDoc ORDER BY NumDoc DESC
						ELSE
							IF @strModulo = 'N'
								SELECT TOP 1 @datDataFinal = Data FROM CabecInternos WHERE Filial = @strFilial AND TipoDoc = @strTipoDoc AND Serie = @strSerie AND NumDoc > @intNumDoc ORDER BY NumDoc DESC
		
				IF @@ROWCOUNT > 0
					IF @datDataFinal < @datDataDoc
					BEGIN
						SET @strDataFinal = CONVERT(VARCHAR(10), @datDataFinal, 105)
						SET @strErro = 'A data do documento ' + @strTipoDoc + ' tem que ser anterior à data do documento seguinte ' + @strDataFinal + ''
						EXEC GCP_InsereErro 'E', 20005, @strERRO, @strTipoDoc, @strDataFinal
					END
		END
			
	END
GO
ALTER   PROCEDURE [dbo].[COP_Diagramas_ActivUpdate]
/* @UpdateType
0= True (Insert)
1= False (Update)
2= DELETE
*/
@UpdateType int = 0,
@ActivityId  int = -1 output,
@ModuleId int = -1,
@OrcId   int = -1,
@ItemId  int = -1,
@Selected bit = 0,
@MSProjectId int = -1,
@TrabCod nvarchar(20) = '',
@Nome  nvarchar(100) = '',
@Quant  decimal(30,10) = 0,
@QuantExec decimal(30,10) = 0,
@Unidade nvarchar(5) = '',
@TreeID  int = -1,
@ParentTreeID int = -1,
@ParentOrder int = -1,
@IsGroup bit = 0,
@TotalVenda decimal(30,10) = 0,
@TotalCusto decimal(30,10) = 0,
@TotalExecucao decimal(30,10) = 0
AS
IF @UpdateType=0
BEGIN
DECLARE @MaxActiv int
declare @MaxActivCIndi int
SET @MaxActiv=IsNull((SELECT MAX(ActivityId) FROM Diagramas_Actividades),0)
SET @MaxActivCIndi=IsNull((SELECT MAX(ActivityCIndId) FROM Diagramas_ActividadesCIndirectos),0)
IF @MaxActiv > @MaxActivCIndi
BEGIN
SET @ActivityId=@MaxActiv+1
END
ELSE
BEGIN
SET @ActivityId=@MaxActivCIndi+1
END
INSERT INTO [Diagramas_Actividades]([ActivityId], [ModuleId], [OrcId], [ItemId], [Selected], [MSProjectId], [TrabCod], [Nome], [Quant], [QuantExec], [Unidade], [TreeID], [ParentTreeID], [ParentOrder], [IsGroup], [TotalVenda], [TotalCusto], [TotalExecucao])
VALUES (@ActivityId, @ModuleId,@OrcId, @ItemId, @Selected, @MSProjectId, @TrabCod, @Nome, @Quant, @QuantExec, @Unidade, @TreeID, @ParentTreeID, @ParentOrder, @IsGroup, @TotalVenda, @TotalCusto, @TotalExecucao)
/*SELECT @ActivityId as resultado*/
END
IF @UpdateType=1
BEGIN
UPDATE Diagramas_Actividades
SET [ModuleId] = @ModuleId,
[OrcId] = @OrcId,
[ItemId] = @ItemId,
[Selected] = @Selected,
[MSProjectId] = @MSProjectId,
[TrabCod] = @TrabCod,
[Nome] = @Nome,
[Quant] = @Quant,
[QuantExec] = @QuantExec,
[Unidade] = @Unidade,
[TreeID] = @TreeID,
[ParentTreeID] = @ParentTreeID,
[ParentOrder] = @ParentOrder,
[IsGroup] = @IsGroup,
[TotalVenda] = @TotalVenda,
[TotalCusto] = @TotalCusto,
[TotalExecucao] = @TotalExecucao
WHERE [ActivityId] = @ActivityId
/*SELECT @ActivityId as resultado*/
END
IF @UpdateType=2
BEGIN
DELETE FROM Diagramas_Actividades
WHERE OrcId=@OrcId and ModuleId = @ModuleId
END
GO
ALTER  PROCEDURE [dbo].[GCP_CST_ExistemArtEmContagem]
	@Ano			int,
	@Mes			int,
	@PrimeiroFecho	bit
AS
	SET NOCOUNT ON

	DECLARE @Res BIT
	DECLARE @Data DATETIME
	DECLARE @AuxData NVARCHAR(10)

	SET @Res = 0

	IF @PrimeiroFecho = 1
	BEGIN
		IF @Mes < 12
		BEGIN
			SET @AuxData = CAST(@Mes + 1 AS NVARCHAR) + '/1/' + CAST(@Ano AS NVARCHAR)
			SET @Data = CAST(@AuxData AS DATETIME)
		END
		ELSE
		BEGIN
			SET @AuxData = '1/1/' + CAST(@Ano + 1 AS NVARCHAR)
			SET @Data = CAST(@AuxData AS DATETIME)
		END

		IF EXISTS (
				SELECT TOP 1 Data
				FROM CabecInventarios
				WHERE (Estado = 0) AND (Data < @Data)
				)
			SET @Res = 1
	END
	ELSE
	BEGIN
		IF EXISTS (
				SELECT TOP 1 Data
				FROM CabecInventarios
				WHERE (Estado = 0) AND (YEAR(Data) = @Ano AND MONTH(Data) = @Mes)
				)
			SET @Res = 1
	END

	FIM:

	SELECT @Res AS Resultado

	RETURN
GO
ALTER PROCEDURE [dbo].[COP_Diagramas_CFinancCIndirectosUpdate]
/* @UpdateType
  0= True (Insert)
  1= False (Update)
  2= DELETE
*/
@UpdateType			int = -1,
@CronoId 			int = -1,
@ActivityCIndId 	int = -1,
@OrcamentoId		int = -1,
@ModuleId			int = -1,
@FormatedDate 		nvarchar(50) = -1,
@StartDate			datetime = null,
@FinishDate			datetime = null,
@Cost				decimal(30,10) = -1,
@Percentage			decimal(30,10) = -1,
@Changed			bit = 0,
@UnitType 			char(2) = -1,
@CurrentDate		datetime = null,
@CFinanceiroCost	decimal(30,10) = -1,
@CFinanceiroPerc	decimal(30,10) = -1,
@FilePathId			int = -1
AS
IF @UpdateType=0
	BEGIN
		DECLARE @MaxCFinan int
		declare @MaxCFinanCIndi int
		SET @MaxCFinan=IsNull((SELECT MAX(CronoId) FROM Diagramas_CronoFinanceiro),0)
		SET @MaxCFinanCIndi=IsNull((SELECT MAX(CronoId) FROM Diagramas_CronoFinanceiroCIndirectos),0)
		IF @MaxCFinan > @MaxCFinanCIndi
		BEGIN
			SET @CronoId=@MaxCFinan+1
		END 
		ELSE
		BEGIN
			SET @CronoId=@MaxCFinanCIndi+1
		END
		INSERT INTO Diagramas_CronoFinanceiroCIndirectos ([CronoId],[ActivityCIndId], [OrcamentoId], [ModuleId], [FormatedDate], [StartDate], [FinishDate], [Cost], [Percentage], [Changed], [CurrentDate], [UnitType], [CFinanceiroCost], [CFinanceiroPerc], [FilePathId], [FilePathInUse])
		VALUES (@CronoId,@ActivityCIndId,@OrcamentoId,@ModuleId,@FormatedDate,@StartDate,@FinishDate,@Cost,@Percentage,@Changed, @CurrentDate, @UnitType, @CFinanceiroCost, @CFinanceiroPerc, @FilePathId, 1)
		SELECT @CronoId AS resultado
	END
IF @UpdateType=2
	BEGIN
		DELETE FROM Diagramas_CronoFinanceiroCIndirectos
		WHERE OrcamentoId=@OrcamentoId and ModuleId = @ModuleId and FilePathId = @FilePathId
	END
GO
ALTER  PROCEDURE [dbo].[GCP_CST_ExistemArtParaRecalc]
AS

	SET NOCOUNT ON

	DECLARE @Res		bit

	SET @Res = 0

	IF EXISTS(SELECT TOP 1 Artigo FROM Artigo WHERE NecessarioRecalcPCM = 1)
		SET @Res = 1

	FIM:
		SELECT @Res AS Resultado
	RETURN
GO
ALTER  PROCEDURE [dbo].[GCP_CST_ExistemDocsPorTransformar]
	@Ano			int,
	@Mes			int,
	@PrimeiroFecho	bit
AS
	DECLARE @Res BIT
	DECLARE @Data DATETIME
	DECLARE @AuxData NVARCHAR(10)

	SET NOCOUNT ON

	SET @Res = 0

	IF @PrimeiroFecho = 1
	BEGIN
		IF @Mes < 12
		BEGIN
			SET @AuxData = CAST(@Mes + 1 AS NVARCHAR) + '/1/' + CAST(@Ano AS NVARCHAR)
			SET @Data = CAST(@AuxData AS DATETIME)
		END
		ELSE
		BEGIN
			SET @AuxData = '1/1/' + CAST(@Ano + 1 AS NVARCHAR)
			SET @Data = CAST(@AuxData AS DATETIME)
		END

		IF EXISTS (
				SELECT TOP 1 CCS.Estado
				FROM CabecComprasStatus CCS
				INNER JOIN CabecCompras CC ON CCS.IdCabecCompras = CC.Id 
				INNER JOIN DocumentosCompra DC ON CC.TipoDoc = DC.Documento 
				WHERE DC.TipoDocumento = 3
				  AND DC.LigaStocks = 1
				  AND CC.DataDoc < @Data
				  AND CCS.Estado = 'P' 
				  AND CCS.Anulado = 0
				  AND CCS.Fechado = 0
				) -- BID: 564602
			SET @Res = 1
	END
	ELSE
	BEGIN
		IF EXISTS (
				SELECT TOP 1 CCS.Estado
				FROM CabecComprasStatus CCS
				INNER JOIN CabecCompras CC ON CCS.IdCabecCompras = CC.Id 
				INNER JOIN DocumentosCompra DC ON CC.TipoDoc = DC.Documento 
				WHERE DC.TipoDocumento = 3
				  AND DC.LigaStocks = 1
				  AND YEAR(CC.DataDoc) = @Ano 
				  AND MONTH(CC.DataDoc) = @Mes
				  AND CCS.Estado = 'P' 
				  AND CCS.Anulado = 0
				  AND CCS.Fechado = 0
				) -- BID: 564602
			SET @Res = 1
	END

	FIM:

	SELECT @Res AS Resultado

	RETURN
GO
ALTER  PROCEDURE [dbo].[GCP_CST_ExistemLinhasStkArmNull]
	@Ano			int,
	@Mes			int,
	@PrimeiroFecho	bit
AS

	DECLARE @Res BIT
	DECLARE @Data DATETIME
	DECLARE @AuxData NVARCHAR(10)

	SET NOCOUNT ON

	SET @Res = 0

	IF @PrimeiroFecho = 1
	BEGIN
		IF @Mes < 12
		BEGIN
			SET @AuxData = CAST(@Mes + 1 AS NVARCHAR) + '/1/' + CAST(@Ano AS NVARCHAR)
			SET @Data = CAST(@AuxData AS DATETIME)
		END
		ELSE
		BEGIN
			SET @AuxData = '1/1/' + CAST(@Ano + 1 AS NVARCHAR)
			SET @Data = CAST(@AuxData AS DATETIME)
		END

		IF EXISTS (
					SELECT TOP 1 Id
					FROM LinhasStk
					WHERE (Data < @Data) 
					  AND (Armazem IS NULL OR Armazem = '')
					)
			SET @Res = 1
	END
	ELSE
	BEGIN
		IF EXISTS (
					SELECT TOP 1 Id
					FROM LinhasStk
					WHERE (YEAR(Data) = @Ano AND MONTH(Data) = @Mes) 
					  AND (Armazem IS NULL OR Armazem = '')
					)
			SET @Res = 1
	END

	FIM:

	SELECT @Res AS Resultado

	RETURN
GO
--

ALTER PROCEDURE [dbo].[COP_Diagramas_CFinancUpdate]
/* @UpdateType
  0= True (Insert)
  1= False (Update)
  2= DELETE
*/
@UpdateType			int = -1,
@CronoId 			int = -1,
@ActivityId	 		int = -1,
@OrcamentoId		int = -1,
@ModuleId			int = -1,
@FormatedDate 		nvarchar(50) = -1,
@StartDate			datetime = null,
@FinishDate			datetime = null,
@Cost				decimal(30,10) = -1,
@Percentage			decimal(30,10) = -1,
@Changed			bit = 0,
@UnitType 			char(2) = -1,
@CurrentDate		datetime = null,
@CFinanceiroCost	decimal(30,10) = -1,
@CFinanceiroPerc	decimal(30,10) = -1,
@FilePathId			int = -1
AS
IF @UpdateType=0
	BEGIN
		DECLARE @MaxCFinan int
		declare @MaxCFinanCIndi int
		SET @MaxCFinan=IsNull((SELECT MAX(CronoId) FROM Diagramas_CronoFinanceiro),0)
		SET @MaxCFinanCIndi=IsNull((SELECT MAX(CronoId) FROM Diagramas_CronoFinanceiroCIndirectos),0)
		IF @MaxCFinan > @MaxCFinanCIndi
		BEGIN
			SET @CronoId=@MaxCFinan+1
		END 
		ELSE
		BEGIN
			SET @CronoId=@MaxCFinanCIndi+1
		END
		INSERT INTO Diagramas_CronoFinanceiro ([CronoId],[ActivityId], [OrcamentoId], [ModuleId], [FormatedDate], [StartDate], [FinishDate], [Cost], [Percentage], [Changed], [CurrentDate], [UnitType], [CFinanceiroCost], [CFinanceiroPerc], [FilePathId], [FilePathInUse])
		VALUES (@CronoId,@ActivityId,@OrcamentoId,@ModuleId,@FormatedDate,@StartDate,@FinishDate,@Cost,@Percentage,@Changed, @CurrentDate, @UnitType, @CFinanceiroCost, @CFinanceiroPerc, @FilePathId, 1)
		SELECT @CronoId AS resultado
	END
IF @UpdateType=2
	BEGIN
		DELETE FROM Diagramas_CronoFinanceiro
		WHERE OrcamentoId = @OrcamentoId and ModuleId = @ModuleId and FilePathId = @FilePathId
	END
GO
ALTER PROCEDURE [dbo].[COP_EvalFormula](
    @OrcId UNIQUEIDENTIFIER
,@Preco DECIMAL(30,10)
,@Quant DECIMAL(30,10)
,@Formula NVARCHAR(500)
,@RetVal DECIMAL(30,10) OUTPUT
)
AS BEGIN

	DECLARE @SQLString AS NVARCHAR(500);
	DECLARE @ParmDefinition AS NVARCHAR(500);

	SET @SQLString = REPLACE(@Formula, '[PRECO]', CAST(@Preco AS NVARCHAR(20)));
	SET @SQLString = REPLACE(@SQLString, '[QUANTIDADE]', CAST(@Quant AS NVARCHAR(20)));

	DECLARE @FORM NVARCHAR(1024);
	DECLARE @VAR NVARCHAR(14);
		
	DECLARE VCURSOR CURSOR LOCAL FORWARD_ONLY FOR  
		SELECT V.Variavel, OV.Formula  
		  FROM COP_OrcamentoVariaveis OV WITH (NOLOCK)
			   INNER JOIN COP_Variaveis V WITH (NOLOCK) ON OV.VariavelId = V.Id 
		 WHERE OrcamentoId = @OrcID
    OPEN VCURSOR
    FETCH NEXT FROM VCURSOR INTO @VAR, @FORM
    WHILE (@@FETCH_STATUS = 0)
    BEGIN
		SET @SQLString = REPLACE(@SQLString, @VAR, @FORM);
		FETCH NEXT FROM VCURSOR INTO @VAR, @FORM;
	END
	CLOSE VCURSOR
	DEALLOCATE VCURSOR
	
	SET @SQLString = N'SELECT @RetVal=' + @SQLString
	SET @ParmDefinition = N'@RetVal DECIMAL(18,10) OUT';
	EXEC dbo.sp_executesql @SQLString, @ParmDefinition, @RetVal OUTPUT;
END
GO
-- **********************************************
-- USADA NO MAPA CTLxMZ (Mapa de Análise de Obra)
-- **********************************************

ALTER PROCEDURE [dbo].[COP_GetAllBudgets]( @OrcId int, 
                                            @AutoVendasID varchar(40), 
                                            @AutoProducaoID varchar(40) 
                                          ) AS
CREATE TABLE #BudgetTree
(
      ItemId                             int             NOT NULL,
      ItemCod                            nvarchar(40)    NULL,
      ItemDesc                           varchar(4000)   NULL,
      Abrev                              varchar(100)    NULL,
      Quant                              DECIMAL(30,10)  NULL,
      QuantExec                          DECIMAL(30,10)  NULL,
      Unidade                            nvarchar(8)     NULL,
      Formula                            nvarchar(512)   NULL,
      PrecoCustoFormula                  DECIMAL(30,10)  NULL,
      PrecoExecFormula                   DECIMAL(30,10)  NULL,
      PrecoVenda                         DECIMAL(30,10)  NULL,
      ClasseId                           int             NULL,
      SubEmpId                           int             NULL,
      AutorizacaoId                      int             NULL,
      IsGroup                            Bit             NOT NULL,
      Depth                              int             NOT NULL,
      ParentId                           int             NULL,
      ParentOrder                        int             NULL,
      OrderPath                          varchar(2048)   NOT NULL,
      IsSubTotal                         Bit             NOT NULL,     
      TotalItemCusto                     DECIMAL(30,10)	 NULL,
      TotalItemVenda                     DECIMAL(30,10)  NULL,
      TotalItemExec                      DECIMAL(30,10)  NULL,
      TotalAutoQuantFact                 DECIMAL(30,10)  NULL,
      TotalAutoQuantFactExec             DECIMAL(30,10)  NULL,
      TotalAutoValorFact                 DECIMAL(30,10)  NULL,
      TotalAutoValorFactExec             DECIMAL(30,10)  NULL,
      TotalCustosReais                   DECIMAL(30,10)  NULL,
      TotalCustosInd                     DECIMAL(30,10)  NULL,
      TotalCustosIndExec                 DECIMAL(30,10)  NULL,
      TotalItemVendaTax                  DECIMAL(30,10)  NULL,
      TotalItemVendaTaxDesc              DECIMAL(30,10)  NULL,
      Classificacao                      int             NULL
)
/*
*********************************************************************************************************
* Name: COP_GetAllBudgets
* Objective: Devolve o articulado do orçamento com preços para Custo/Venda e Execução, Autos de Medição, 
*            Autos de Produção, Custos e Custos Indirectos de acordo aos parâmetros seleccionados
* Parameters:
*     @OrcId: Codigo do orçamento
*********************************************************************************************************
*/
BEGIN
      SET NOCOUNT ON
      DECLARE @ObraId                    AS uniqueidentifier
      DECLARE @DepthCounter              AS int
      DECLARE @TotalCusto                AS DECIMAL(30,10)
      DECLARE @TotalVenda                AS DECIMAL(30,10)
      DECLARE @TotalExec                 AS DECIMAL(30,10)
      DECLARE @TotalAutoFact             AS DECIMAL(30,10)
      DECLARE @TotalAutoFactExec		 AS DECIMAL(30,10)
      DECLARE @TotalCustoReal            AS DECIMAL(30,10)
      DECLARE @TotalCustoInd             AS DECIMAL(30,10)
      DECLARE @TotalCustoIndExec         AS DECIMAL(30,10)
      DECLARE @OrcCod                    AS nvarchar(20)
      DECLARE @OrcDesc                   AS nvarchar(255)
      DECLARE @OrcDescAbrev              AS nvarchar(50)
      DECLARE @TotalVendaTax             AS DECIMAL(30,10)
      DECLARE @TotalVendaTaxDesc         AS DECIMAL(30,10)
      
      DECLARE @FilterAutoVenda           AS datetime
      DECLARE @FilterAutoProducao        AS datetime

      DECLARE @TaxaBI                    AS DECIMAL(30,10)
      DECLARE @TaxaGG                    AS DECIMAL(30,10)
      DECLARE @TaxaBaja                  AS DECIMAL(30,10)

      DECLARE @DecDC					 AS SmallINT
	  DECLARE @DecDUO					 AS SmallINT
	  DECLARE @DecDEC					 AS SmallINT
	  DECLARE @DecDES					 AS SmallINT
	  DECLARE @DecDI					 AS SmallINT
	  DECLARE @DecDS					 AS SmallINT
	  DECLARE @DecDRS					 AS SmallINT
	  DECLARE @DecDN					 AS SmallINT
	  DECLARE @DecDD					 AS SmallINT
	  DECLARE @DecMoeda					 AS SmallINT

      SET @DepthCounter = 0
      SET @TotalCusto = 0
      SET @TotalVenda = 0
      SET @TotalExec = 0
      SET @TotalAutoFact = 0
      SET @TotalAutoFactExec = 0
      SET @TotalCustoReal = 0
      SET @TotalCustoInd = 0
      SET @TotalCustoIndExec = 0
      
      SET @FilterAutoVenda = NULL
      SET @FilterAutoProducao = NULL
		
      SELECT  @DecDC = O.DecDC, @DecDUO = O.DecDUO, @DecDEC = O.DecDEC, @DecDES = O.DecDES
	, @DecDI = O.DecDI, @DecDS = O.DecDS, @DecDRS = O.DecDRS, @DecDN = O.DecDN, @DecDD = O.DecDD
	    FROM Orcamentos_Orcamento O
	   WHERE OrcId = @OrcID
		
	  SELECT TOP 1 @DecMoeda = Moedas.DecArredonda 
	    FROM Moedas 
	   INNER JOIN COP_Parametros ON Moedas.Moeda = COP_Parametros.Moeda

        SELECT @ObraId = ObraID, @OrcCod = OrcCod, @OrcDesc = OrcDesc, @OrcDescAbrev = DescAbrev,
               @TaxaBI=TaxaBIndustrial, @TaxaGG=TaxaGGerais, @TaxaBaja=TaxaBaja 
          FROM Orcamentos_Orcamento WHERE OrcId = @OrcId
        
      IF NOT @AutoVendasID IS NULL AND RTRIM(@AutoVendasID) <> ''
        SELECT @FilterAutoVenda = Data FROM COP_Autos WHERE ID=@AutoVendasID
      
      IF NOT @AutoProducaoID IS NULL AND RTRIM(@AutoProducaoID) <> ''
        SELECT @FilterAutoProducao = Data FROM COP_Autos WHERE ID=@AutoProducaoID

      
      /**+ Insert only roots elements... (ParentId = -1 and -2) **/
      INSERT INTO #BudgetTree
        SELECT OI.ItemId AS ItemId,
               OI.ItemCod AS ItemCod,
               OI.ItemDesc AS ItemDesc,
               OI.Abrev AS Abrev,
               OI.Quant AS Quant,
               OI.QuantExec AS QuantExec,
               OI.Unidade AS Unidade,
               OI.Formula AS Formula,
               OI.PrecoCustoFormula AS PrecoCustoFormula,
               OI.PrecoExecFormula AS PrecoExecFormula,
               ISNULL(SUM(ValoresModo.venda),0.0) AS PrecoVenda,
               OI.ClasseId,
               OI.SubEmpId,
               OI.AutorizacaoId,
               OI.IsGroup AS IsGroup,
               @DepthCounter AS Depth,
               OI.ParentId AS ParentId,
               OI.ParentOrder AS ParentOrder,
               STR((CASE WHEN OI.Classificacao = 4 THEN 4 WHEN OI.Classificacao IN (3, 6) THEN 3 ELSE 0 END),5) + STR(OI.ParentOrder,5) + '.',
               0 as IsSubTotal,
               ROUND(ISNULL(OI.Quant,0.0) * ISNULL(OI.PrecoCustoFormula,0.0),@DecDC) AS TotalItemCusto,
               ROUND(ISNULL(OI.Quant,0.0) * ISNULL(SUM(ValoresModo.venda),0.0),@DecDC) AS TotalItemVenda,
               ROUND(ISNULL(OI.QuantExec,0.0) * ISNULL(OI.PrecoExecFormula,0.0),@DecDC) AS TotalItemExec,
               ISNULL(SUM(ValoresAutosVenda.TotalAutoQuantFact),0.0) AS TotalAutoQuantFact,
               ISNULL(SUM(ValoresAutosProducao.TotalAutoQuantFactExec),0.0) AS TotalAutoQuantFactExec,
               ISNULL(SUM(ValoresAutosVenda.TotalAutoValorFact),0.0) AS TotalAutoValorFact,
               ISNULL(SUM(ValoresAutosProducao.TotalAutoValorFactExec),0.0) AS TotalAutoValorFactExec,
               ISNULL(SUM(ValoresCustos.TotalCusto),0.0) AS TotalCustosReais,
               ISNULL(SUM(CASE ValoresModo.Modo WHEN 0 THEN OI.CustInd ELSE 0.0 END),0.0) AS TotalCustosInd,
               ISNULL(SUM(CASE ValoresModo.Modo WHEN 2 THEN OI.CustInd ELSE 0.0 END),0.0) AS TotalCustosIndExec,
               dbo.COP_CalculaTaxas( @TaxaBI,
                                     @TaxaGG,
                                     0,
                                     round(ISNULL(OI.Quant,0.0) * ISNULL(SUM(ValoresModo.venda),0.0),@DecDC),
                                     round(ISNULL(OI.Quant,0.0) * ISNULL(OI.PrecoCustoFormula,0.0),@DecDC),
                                     @DecDC
                                    ) AS TotalItemVendaTax,
               dbo.COP_CalculaTaxas( @TaxaBI,
                                     @TaxaGG,
                                     @TaxaBaja,
                                     round(ISNULL(OI.Quant,0.0) * ISNULL(SUM(ValoresModo.venda),0.0),@DecDC),
                                     round(ISNULL(OI.Quant,0.0) * ISNULL(OI.PrecoCustoFormula,0.0),@DecDC),
                                     @DecDC
                                    ) AS TotalItemVendaTaxDesc,
               OI.Classificacao                     
               
          FROM (SELECT ParentId, Modo,
                CASE modo WHEN 1 THEN SUM(ISNULL(OIT.material, 0.0) + ISNULL(OIT.pessoal, 0.0) + ISNULL(OIT.equipamento, 0.0) + ISNULL(OIT.diverso, 0.0)) END AS venda
                FROM   Orcamentos_ItemValores AS OIT
                GROUP BY ParentId, Modo) AS ValoresModo

              -- Recolha dos custos atribuídos aos capitulos
          LEFT JOIN (SELECT CMC.ItemID,
                            SUM(CMC.Quantidade*CMC.PrecoUnit) AS TotalCusto
                     FROM COP_MovimentosCusto CMC
                     WHERE CMC.ItemId IS NOT NULL AND CMC.ObraID=@ObraId
                     GROUP BY CMC.ItemID) AS ValoresCustos
                 ON ValoresModo.ParentId=ValoresCustos.ItemID AND ValoresModo.Modo=0   --- For one mode only (anyone) 

          LEFT JOIN (SELECT CAI.ItemID,
                            SUM(CAI.QuantFact) AS TotalAutoQuantFact,
                            SUM(CAI.ValorFact) AS TotalAutoValorFact
                       FROM COP_AutoItems CAI
                       LEFT JOIN COP_Autos CA ON CAI.AutoID=CA.ID
                       WHERE CA.OrcamentoID=@OrcId
                         AND CA.Data <= @FilterAutoVenda
                       GROUP BY CAI.ItemID) AS ValoresAutosVenda
                 ON ValoresModo.ParentId=ValoresAutosVenda.ItemID AND ValoresModo.Modo=0   --- For one mode only (anyone)

          LEFT JOIN (SELECT CAI.ItemID,
                            SUM(CAI.QuantFactExec) AS TotalAutoQuantFactExec,
                            SUM(CAI.ValorFactExec) AS TotalAutoValorFactExec
                       FROM COP_AutoItems CAI
                       LEFT JOIN COP_Autos CA ON CAI.AutoID=CA.ID
                       WHERE CA.OrcamentoID=@OrcId
                         AND CA.Data <= @FilterAutoProducao
                       GROUP BY CAI.ItemID) AS ValoresAutosProducao
                 ON ValoresModo.ParentId=ValoresAutosProducao.ItemID AND ValoresModo.Modo=0   --- For one mode only (anyone)
                          
         RIGHT OUTER JOIN Orcamentos_Item OI ON ValoresModo.ParentId = OI.ItemId 
         
        WHERE OI.ParentId IN (-1, -2) --**+ only root nodes
          AND OI.OrcId = @OrcId  --**+ according budget parameter
        
        GROUP BY OI.ItemId, OI.ItemCod,
                 OI.ItemDesc, OI.Abrev, 
                 OI.Quant, OI.QuantExec,
                 OI.Unidade, OI.Formula,
                 OI.PrecoCustoFormula, OI.PrecoExecFormula,
                 OI.ClasseId, OI.SubEmpId, OI.AutorizacaoId,
                 OI.ParentId, OI.ParentOrder, OI.IsGroup, OI.Classificacao

      /**+ Insert all childrens... **/
      WHILE @@ROWCOUNT > 0
      BEGIN
        SET @DepthCounter = @DepthCounter + 1
        
        INSERT INTO #BudgetTree
        
          SELECT OI.ItemId AS ItemId,
                 OI.ItemCod AS ItemCod,
                 OI.ItemDesc,
                 OI.Abrev,
                 OI.Quant AS Quant,
                 OI.QuantExec AS QuantExec,
                 OI.Unidade AS Unidade,
                 OI.Formula as Formula,
                 OI.PrecoCustoFormula AS PrecoCustoFormula,
                 OI.PrecoExecFormula AS PrecoExecFormula,
                 ISNULL(SUM(ValoresModo.venda),0.0) AS PrecoVenda,
                 OI.ClasseId,
                 OI.SubEmpId,
                 OI.AutorizacaoId,
                 OI.IsGroup AS IsGroup,
                 @DepthCounter AS Depth,
                 OI.ParentId AS ParentId,
                 OI.ParentOrder AS ParentOrder,
                 RTRIM(BT.OrderPath) + STR(OI.ParentOrder,5) + '.' as OrderPath,
                 0 as IsSubTotal,
                 ROUND(ISNULL(OI.Quant,0.0) * ISNULL(OI.PrecoCustoFormula,0.0),@DecDC) AS TotalItemCusto,
                 ROUND(ISNULL(OI.Quant,0.0) * ISNULL(SUM(ValoresModo.venda),0.0),@DecDC) AS TotalItemVenda,
                 ROUND(ISNULL(OI.QuantExec,0.0) * ISNULL(OI.PrecoExecFormula,0.0),@DecDC) AS TotalItemExec,
                 ISNULL(SUM(ValoresAutosVenda.TotalAutoQuantFact),0.0) AS TotalAutoQuantFact,
                 ISNULL(SUM(ValoresAutosProducao.TotalAutoQuantFactExec),0.0) AS TotalAutoQuantFactExec,
                 ISNULL(SUM(ValoresAutosVenda.TotalAutoValorFact),0.0) AS TotalAutoValorFact,
                 ISNULL(SUM(ValoresAutosProducao.TotalAutoValorFactExec),0.0) AS TotalAutoValorFactExec,
                 ISNULL(SUM(ValoresCustos.TotalCusto),0.0) AS TotalCustosReais,
                 ISNULL(SUM(CASE ValoresModo.Modo WHEN 0 THEN OI.CustInd ELSE 0.0 END),0.0) AS TotalCustosInd,
                 ISNULL(SUM(CASE ValoresModo.Modo WHEN 2 THEN OI.CustInd ELSE 0.0 END),0.0) AS TotalCustosIndExec,
                 dbo.COP_CalculaTaxas( @TaxaBI,
                                       @TaxaGG,
                                       0,
                                       round(ISNULL(OI.Quant,0.0) * ISNULL(SUM(ValoresModo.venda),0.0),@DecDC),
                                       round(ISNULL(OI.Quant,0.0) * ISNULL(OI.PrecoCustoFormula,0.0),@DecDC),
                                       @DecDC
                                      ) AS TotalItemVendaTax,
                 dbo.COP_CalculaTaxas( @TaxaBI,
                                       @TaxaGG,
                                       @TaxaBaja,
                                       round(ISNULL(OI.Quant,0.0) * ISNULL(SUM(ValoresModo.venda),0.0),@DecDC),
                                       round(ISNULL(OI.Quant,0.0) * ISNULL(OI.PrecoCustoFormula,0.0),@DecDC),
                                       @DecDC
                                      ) AS TotalItemVendaTaxDesc,
                 OI.Classificacao   
                 
          FROM #BudgetTree AS BT
          
          INNER JOIN Orcamentos_Item OI ON OI.ParentId = BT.ItemId 
                                        AND BT.Depth = @DepthCounter - 1 
                                        AND OI.OrcId = @OrcId
          
          LEFT OUTER JOIN (SELECT ParentId, Modo,
                                  CASE modo WHEN 1 THEN SUM(ISNULL(OIT.material, 0.0) + ISNULL(OIT.pessoal, 0.0) + ISNULL(OIT.equipamento, 0.0) + ISNULL(OIT.diverso, 0.0)) END AS venda
                           FROM Orcamentos_ItemValores AS OIT
                           GROUP BY ParentId, Modo) AS ValoresModo
                       ON ValoresModo.ParentId = (CASE WHEN OI.Tipo = 1 THEN OI.ItemPaiID 
                                                                                     ELSE OI.ItemId END) 
          LEFT JOIN (SELECT CAI.ItemID,
                            SUM(CAI.QuantFact) AS TotalAutoQuantFact,
                            SUM(CAI.ValorFact) AS TotalAutoValorFact
                       FROM COP_AutoItems CAI
                       LEFT JOIN COP_Autos CA ON CAI.AutoID=CA.ID
                       WHERE CA.OrcamentoID=@OrcId
                         AND CA.Data <= @FilterAutoVenda
                       GROUP BY CAI.ItemID) AS ValoresAutosVenda
                 ON OI.ItemId=ValoresAutosVenda.ItemID AND ValoresModo.Modo=0   --- For one mode only (anyone)

          LEFT JOIN (SELECT CAI.ItemID,
                            SUM(CAI.QuantFactExec) AS TotalAutoQuantFactExec,
                            SUM(CAI.ValorFactExec) AS TotalAutoValorFactExec
                       FROM COP_AutoItems CAI
                       LEFT JOIN COP_Autos CA ON CAI.AutoID=CA.ID
                       WHERE CA.OrcamentoID=@OrcId
                         AND CA.Data <= @FilterAutoProducao
                       GROUP BY CAI.ItemID) AS ValoresAutosProducao
                 ON OI.ItemId=ValoresAutosProducao.ItemID AND ValoresModo.Modo=0   --- For one mode only (anyone)

          LEFT JOIN (SELECT CMC.ItemID,
                            SUM(CMC.Quantidade*CMC.PrecoUnit) AS TotalCusto
                     FROM COP_MovimentosCusto CMC
                     WHERE CMC.ItemId IS NOT NULL AND CMC.ObraID=@ObraId
                     GROUP BY CMC.ItemID) AS ValoresCustos
                 ON OI.ItemId=ValoresCustos.ItemID AND ValoresModo.Modo=0   --- For one mode only (anyone)                     
                    
          GROUP BY OI.ItemId, OI.ItemCod,
                   OI.ItemDesc, OI.Abrev, 
                   OI.Quant, OI.QuantExec, OI.Unidade,
                   OI.PrecoCustoFormula, OI.PrecoExecFormula, OI.Formula,
                   OI.ClasseId, OI.SubEmpId, OI.AutorizacaoId,
                   OI.ParentId, OI.ParentOrder, BT.OrderPath, OI.IsGroup, OI.Classificacao

      END

	/**+ Insert root... (ItemId = -1) **/
	INSERT INTO #BudgetTree (ItemId, ItemCod, ItemDesc, IsGroup, Depth, ParentId, ParentOrder, 
							 OrderPath, IsSubTotal, Classificacao)
	SELECT -1, OO.OrcCod, OO.OrcDesc, 1 AS IsGroup, 0 AS Depth, -9999 AS ParentId, 
			0 AS ParentOrder, STR(0,5) AS OrderPath, 0 AS IsSubTotal, 0 AS Classificacao
	  FROM Orcamentos_Orcamento OO 
	 WHERE OrcId = @OrcId	  
	  
	-- CUSTOS FIXOS
	INSERT INTO #BudgetTree (ItemId, ItemCod, ItemDesc, Depth, Quant, QuantExec
	, PrecoCustoFormula, PrecoExecFormula
	, TotalItemCusto,TotalItemExec, Unidade, Classificacao, ParentId, IsGroup, OrderPath, IsSubTotal, ParentOrder )
	SELECT -100 -1 * CI.CustIndId, CI.Codigo, CI.Descricao, 1
	, CI.[Percent]
	, CI.[PercentExec]
			, ISNULL((SELECT SUM(Diverso) FROM Orcamentos_CustIndValores WHERE CustIndId=CI.CustIndId AND Modo=0),0)
			, ISNULL((SELECT SUM(Diverso) FROM Orcamentos_CustIndValores WHERE CustIndId=CI.CustIndId AND Modo=2),0)
			, (CASE WHEN CI.[Percent] = 0 THEN 0 ELSE ISNULL((SELECT SUM(Diverso) FROM Orcamentos_CustIndValores WHERE CustIndId=CI.CustIndId AND Modo=0),0) * (CI.[Percent] / 100) END) AS TotalItemCusto
			, (CASE WHEN CI.[PercentExec] = 0 THEN 0 ELSE ISNULL((SELECT SUM(Diverso) FROM Orcamentos_CustIndValores WHERE CustIndId=CI.CustIndId AND Modo=2),0) * (CI.[PercentExec] / 100) END) AS TotalItemExec
			, '%', 4, -3, 0, STR(4,5) + STR((ROW_NUMBER () OVER (ORDER BY CI.CustIndId)),5), 0, 0
	  FROM Orcamentos_CustInd CI 
	 WHERE CI.OrcId = @OrcId

		DECLARE @ItemId AS INT
	
		SELECT TOP 1 @ItemId=ItemId
		  FROM #BudgetTree
		 WHERE Classificacao = 3

		IF @@ROWCOUNT > 0
		BEGIN
			/**+ Insert root for Indirect Costs... (ItemId = -2) **/
			INSERT INTO #BudgetTree (ItemId, ItemCod, ItemDesc, IsGroup, Depth, ParentId, ParentOrder, OrderPath, IsSubTotal, Classificacao)
			SELECT -2, 'C.I.', 'C.I.', 1, 0, -9998, 1, STR(3,5), 0, 3
			
			/**+ Insert root for Fixed Costs... (ItemId = -3) **/
			INSERT INTO #BudgetTree (ItemId, ItemCod, ItemDesc, IsGroup, Depth, ParentId, ParentOrder, OrderPath, IsSubTotal, Classificacao)
			SELECT -3, 'C.F.', 'C.F.', 1, 0, -9997,  2, STR(4,5), 0, 4
			/** OS TEXTOS SÃO LOCALIZADOS NOS MAPAS **/		
		END

      /**+ Recalc totals - pending improve performance **/
      DECLARE @xItemId int
      DECLARE RecalcTotalsCursor CURSOR FOR
        SELECT ItemId
        FROM #BudgetTree
        WHERE IsGroup = 1
        ORDER BY OrderPath DESC
      
      OPEN RecalcTotalsCursor
      FETCH NEXT FROM RecalcTotalsCursor INTO @xItemId
      WHILE (@@fetch_status = 0)
      BEGIN
        UPDATE #BudgetTree
          SET TotalItemCusto         = ISNULL((SELECT SUM(ISNULL(TotalItemCusto,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0),
              TotalItemVenda         = ISNULL((SELECT SUM(ISNULL(TotalItemVenda,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0),
              TotalItemExec          = ISNULL((SELECT SUM(ISNULL(TotalItemExec,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0),
              TotalAutoValorFact     = ISNULL((SELECT SUM(ISNULL(TotalAutoValorFact,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0),
              TotalAutoValorFactExec = ISNULL((SELECT SUM(ISNULL(TotalAutoValorFactExec,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0),
              TotalCustosReais       = TotalCustosReais + 
                                       ISNULL((SELECT SUM(ISNULL(TotalCustosReais,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0),
              TotalCustosInd         = ISNULL((SELECT SUM(ISNULL(TotalCustosInd,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0),
              TotalCustosIndExec     = ISNULL((SELECT SUM(ISNULL(TotalCustosIndExec,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0),
              TotalItemVendaTax      = ISNULL((SELECT SUM(ISNULL(TotalItemVendatax,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0),
              TotalItemVendaTaxDesc  = ISNULL((SELECT SUM(ISNULL(TotalItemVendaTaxDesc,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0)
          WHERE ItemId = @xItemId
         FETCH NEXT FROM RecalcTotalsCursor INTO @xItemId
      END
      CLOSE RecalcTotalsCursor
      DEALLOCATE RecalcTotalsCursor

      /**+ Get global totals **/
      SELECT  @TotalCusto        = SUM(ISNULL(TotalItemCusto,0.0)),
              @TotalVenda        = SUM(ISNULL(TotalItemVenda,0.0)),
              @TotalExec         = SUM(ISNULL(TotalItemExec,0.0)),
              @TotalAutoFact     = SUM(ISNULL(TotalAutoValorFact,0.0)),
              @TotalAutoFactExec = SUM(ISNULL(TotalAutoValorFactExec,0.0)),
              @TotalCustoReal    = SUM(ISNULL(TotalCustosReais,0.0)) + 
                                   ISNULL((SELECT SUM(Quantidade*PrecoUnit) FROM COP_MovimentosCusto WHERE ObraID = @ObraId AND ItemId IS NULL),0.0),
              @TotalCustoInd     = SUM(ISNULL(TotalCustosInd,0.0)),
              @TotalCustoIndExec = SUM(ISNULL(TotalCustosIndExec,0.0)),
              @TotalVendaTax     = SUM(ISNULL(TotalItemVendaTax,0.0)),
              @TotalVendaTaxDesc = SUM(ISNULL(TotalItemVendaTaxDesc,0.0))             
      FROM  #BudgetTree
      WHERE  Depth = 0
          
      /**+ Retrieve results according parameters **/
     
      SELECT  @OrcId OrcId,
              ItemId,
              ItemCod,
              ItemDesc,
              Abrev,
              Quant,
              QuantExec,
              Unidade,
              Formula,
              PrecoCustoFormula,
              PrecoVenda,
              PrecoExecFormula,
              BT.ClasseId,
              GC.Descricao AS Classe,
              BT.SubEmpId,
              GS.Descricao AS Especialidade,
              AutorizacaoId,
              IsGroup,
              Depth,
              ParentId,
              ParentOrder,
              OrderPath,
              IsSubTotal,
              TotalItemCusto,
              TotalItemVenda,
              TotalItemExec,
              convert(DECIMAL(30,10),CASE @TotalCusto WHEN 0 THEN 0 ELSE ROUND((TotalItemCusto/@TotalCusto)*100,0) END) AS PesoCusto,
              convert(DECIMAL(30,10),CASE @TotalVenda WHEN 0 THEN 0 ELSE ROUND((TotalItemVenda/@TotalVenda)*100,0) END) AS PesoVenda,
              convert(DECIMAL(30,10),CASE @TotalExec WHEN 0 THEN 0 ELSE ROUND((TotalItemExec/@TotalExec)*100,0) END) AS PesoExec,
              CASE TotalItemCusto WHEN 0 THEN 0.000 ELSE ROUND(TotalItemVenda/(TotalItemCusto+TotalCustosInd),3) END AS KVenda,
              TotalAutoQuantFact,
              TotalAutoQuantFactExec,
              TotalAutoValorFact,
              TotalAutoValorFactExec,
              TotalCustosReais,
              TotalCustosInd,
              TotalCustosIndExec,
              TotalItemVendaTax,
              TotalItemVendaTaxDesc,
              @DecDC DecDC, @DecDD DecDD, @DecDEC DecDEC, @DecDES DecDES, 
              @DecDI DecDI, @DecDN DecDN, @DecDRS DecDRS, @DecDS DecDS, @DecDUO DecDUO,
              Classificacao
              
      FROM  #BudgetTree BT
      LEFT JOIN Geral_Classe GC ON GC.ClasseId=BT.ClasseId
      LEFT JOIN Geral_SubEmpreitada GS ON GS.SubEmpId=BT.SubEmpId
      ORDER BY Orderpath
END
GO
--

ALTER PROCEDURE [dbo].[COP_GetAuto](	@OrcId int, 
								@AutoId uniqueidentifier, 
								@Modo int = 1,
								@Depth int = 99999, 
								@WithTotals bit = 1, 
								@IgnoreZeroAcumulatedLines bit = 0) AS
/*
**************************************************************************************************************
* Name: COP_GetAuto
* Objective: Devolve o articulado do auto de acordo aos parâmetros seleccionados
* Parameters:
*	@OrcId: Codigo do Orçamento
*	@AutoId: Identificador do Auto
*	@Modo:  Adjudicado = 1, Executado = 2, Auto de Produção = 3 (Quantidade->Executado, Preço Unitário -> Venda)
*	@Depth: 0 .. n = Niveís do articulado a ser apresentados [Default 99999]
*   @WithTotals: 1 = com totais x grupos, 0 = no totals!! [Default 1]")
*	@IgnoreZeroAcumulatedLines: Ignora linhas com zeros.
**************************************************************************************************************
*/
CREATE TABLE #AutoTree 
(
	  ItemId				INT				NOT NULL
	, ItemCod				NVARCHAR(40)	NULL
	, ItemDesc				VARCHAR(4000)   NULL
	, Unidade				VARCHAR(8)      NULL
	, ClasseID				INT				NULL
	, EspecialidadeID		INT				NULL
	, OriginalQuant			DECIMAL(30,10)	NULL
	, OriginalQuantExec		DECIMAL(30,10)	NULL
	, OriginalPU			DECIMAL(30,10)	NULL
	, OriginalPUExec		DECIMAL(30,10)	NULL
	, QuantFact				DECIMAL(30,10)	NULL
	, ValorFact				DECIMAL(30,10)  NULL
	, AMQuant				DECIMAL(30,10)	NULL
	, AMValor				DECIMAL(30,10)  NULL
	, TMQuant				DECIMAL(30,10)	NULL
	, TMValor				DECIMAL(30,10)  NULL
	, TMenosQuant			DECIMAL(30,10)	NULL
	, TMenosValor			DECIMAL(30,10)  NULL
	, Acumulado				DECIMAL(30,10)	NULL
	, AcumuladoValor		DECIMAL(30,10)  NULL
	, Saldo					DECIMAL(30,10)  NULL
	, Excesso				DECIMAL(30,10)  NULL
	, QuantFactExec			DECIMAL(30,10)	NULL
	, ValorFactExec			DECIMAL(30,10)  NULL
	, AMQuantExec			DECIMAL(30,10)	NULL
	, AMValorExec			DECIMAL(30,10)  NULL
	, TMQuantExec			DECIMAL(30,10)	NULL
	, TMValorExec			DECIMAL(30,10)  NULL
	, TMenosQuantExec		DECIMAL(30,10)	NULL
	, TMenosValorExec		DECIMAL(30,10)  NULL
	, AcumuladoExec			DECIMAL(30,10)	NULL
	, AcumuladoValorExec	DECIMAL(30,10)  NULL
	, SaldoExec				DECIMAL(30,10)  NULL
	, ExcessoExec			DECIMAL(30,10)  NULL
	, IsGroup				BIT				NOT NULL
	, Depth					INT				NOT NULL
	, ParentId				INT             NULL
	, ParentOrder			INT             NULL
	, OrderPath				VARCHAR(2048)	NOT NULL
	, IsSubTotal			BIT				NOT NULL
	, TotalItem				DECIMAL(30,10)  NULL
	, AcumuladoTMenos		DECIMAL(30,10)  NULL
	, AcumuladoTMenosExec	DECIMAL(30,10)	NULL
	, Classificacao			TINYINT			NOT NULL
	, ItemDescAbrev			NVARCHAR(100)	NULL
)
BEGIN

	SET NOCOUNT ON

	DECLARE @DepthCounter AS INT
		
	SELECT  @DepthCounter = 0

	/**+ Insert only roots elements... (ParentId = -1) **/
	INSERT INTO #AutoTree

		SELECT Orcamentos_Item.ItemId AS ItemId
			, Orcamentos_Item.ItemCod AS ItemCod
			, Orcamentos_Item.ItemDesc AS ItemDesc
			, Orcamentos_Item.Unidade AS Unidade
			, Orcamentos_Item.ClasseID AS ClasseID
			, Orcamentos_Item.SubEmpID AS EspecialidadeID
			, Orcamentos_Item.Quant AS OriginalQuant
			, Orcamentos_Item.QuantExec AS OriginalQuantExec
			, (CASE WHEN Orcamentos_Item.Classificacao=1 AND @Modo = 3 THEN COP_AutoItems_Pai.PrecoUnitario ELSE COP_AutoItems.PrecoUnitario END) AS OriginalPU
			, (CASE WHEN Orcamentos_Item.Classificacao=1 AND @Modo = 3 THEN COP_AutoItems_Pai.PrecoUnitarioExec ELSE COP_AutoItems.PrecoUnitarioExec END) AS OriginalPUExec
			, COP_AutoItems.QuantFact
			, COP_AutoItems.ValorFact
			, COP_AutoItems.AMQuant
			, COP_AutoItems.AMValor
			, COP_AutoItems.TMQuant
			, COP_AutoItems.TMValor
			, COP_AutoItems.TMenosQuant
			, COP_AutoItems.TMenosValor
			, COP_AutoItems.Acumulado - COP_AutoItems.TMenosQuant
			, (COP_AutoItems.Acumulado  - COP_AutoItems.TMenosQuant) * COP_AutoItems.PrecoUnitario AS AcumuladoValor
			, COP_AutoItems.Saldo
			, COP_AutoItems.Excesso
			, COP_AutoItems.QuantFactExec
			, COP_AutoItems.ValorFactExec
			, COP_AutoItems.AMQuantExec
			, COP_AutoItems.AMValorExec
			, COP_AutoItems.TMQuantExec
			, COP_AutoItems.TMValorExec
			, COP_AutoItems.TMenosQuantExec
			, COP_AutoItems.TMenosValorExec
			, COP_AutoItems.AcumuladoExec - COP_AutoItems.TMenosQuantExec
			, (COP_AutoItems.AcumuladoExec  - COP_AutoItems.TMenosQuantExec) * COP_AutoItems.PrecoUnitarioExec AS AcumuladoValorExec
			, COP_AutoItems.SaldoExec
			, COP_AutoItems.ExcessoExec
			, Orcamentos_Item.IsGroup AS IsGroup
			, @DepthCounter AS Depth
			, Orcamentos_Item.ParentId AS ParentId
			, Orcamentos_Item.ParentOrder AS ParentOrder
			, STR(Orcamentos_Item.Classificacao,5) +  STR(Orcamentos_Item.ParentOrder,5) + '.'
			, 0
			, CASE  WHEN @Modo = 1 THEN ISNULL(COP_AutoItems.ValorFact,0)
					WHEN @Modo = 2 THEN ISNULL(COP_AutoItems.ValorFactExec,0)
					WHEN @Modo = 3 AND Orcamentos_Item.Classificacao<>1 THEN ISNULL(COP_AutoItems.AMQuantExec,0) * ISNULL(COP_AutoItems.PrecoUnitario,0) + 
							         	                                     ISNULL(COP_AutoItems.TMQuantExec,0) * ISNULL(COP_AutoItems.PrecoUnitario,0)
					WHEN @Modo = 3 AND Orcamentos_Item.Classificacao=1  THEN ISNULL(COP_AutoItems.AMQuantExec,0) * ISNULL(COP_AutoItems_Pai.PrecoUnitario,0) + 
							         	                                     ISNULL(COP_AutoItems.TMQuantExec,0) * ISNULL(COP_AutoItems_Pai.PrecoUnitario,0)
				END AS   TotalItem
			, (SELECT ISNULL(SUM(TMenosQuant),0) FROM COP_AutoItems WHERE COP_AutoItems.ItemID = Orcamentos_Item.ItemId AND Fechado = 1) AS AcumuladoTMenos
			, (SELECT ISNULL(SUM(TMenosQuantExec),0) FROM COP_AutoItems WHERE COP_AutoItems.ItemID = Orcamentos_Item.ItemId AND Fechado = 1) AS AcumuladoTMenosExec
			, Orcamentos_Item.Classificacao
			, Orcamentos_Item.Abrev AS ItemDescAbrev
		FROM COP_AutoItems
		INNER JOIN COP_Autos ON COP_AutoItems.AutoID = COP_Autos.ID
		INNER JOIN Orcamentos_Item ON COP_AutoItems.ItemID = Orcamentos_Item.ItemId
		LEFT JOIN COP_AutoItems COP_AutoItems_Pai ON COP_AutoItems_Pai.ItemID = Orcamentos_Item.ItemPaiID AND COP_AutoItems_Pai.AutoID = COP_Autos.ID
		WHERE COP_Autos.ID = @AutoId AND Orcamentos_Item.ParentID IN (-1, -2) --**+ Only root itens
	
	/**+ Insert all childrens... **/
	WHILE @@ROWCOUNT > 0
	BEGIN
		SET @DepthCounter = @DepthCounter + 1
		
		INSERT INTO #AutoTree
			SELECT Orcamentos_Item.ItemId AS ItemId
				, Orcamentos_Item.ItemCod AS ItemCod
				, Orcamentos_Item.ItemDesc AS ItemDesc
				, Orcamentos_Item.Unidade AS Unidade
				, Orcamentos_Item.ClasseID AS ClasseID
				, Orcamentos_Item.SubEmpID AS EspecialidadeID
				, Orcamentos_Item.Quant AS OriginalQuant
				, Orcamentos_Item.QuantExec AS OriginalQuantExec
			, (CASE WHEN Orcamentos_Item.Classificacao=1 AND @Modo = 3 THEN COP_AutoItems_Pai.PrecoUnitario ELSE COP_AutoItems.PrecoUnitario END) AS OriginalPU
			, (CASE WHEN Orcamentos_Item.Classificacao=1 AND @Modo = 3 THEN COP_AutoItems_Pai.PrecoUnitarioExec ELSE COP_AutoItems.PrecoUnitarioExec END) AS OriginalPUExec
				, COP_AutoItems.QuantFact
				, COP_AutoItems.ValorFact
				, COP_AutoItems.AMQuant
				, COP_AutoItems.AMValor
				, COP_AutoItems.TMQuant
				, COP_AutoItems.TMValor
				, COP_AutoItems.TMenosQuant
				, COP_AutoItems.TMenosValor
				, COP_AutoItems.Acumulado - COP_AutoItems.TMenosQuant
				, (COP_AutoItems.Acumulado - COP_AutoItems.TMenosQuant) * COP_AutoItems.PrecoUnitario AS AcumuladoValor
				, COP_AutoItems.Saldo
				, COP_AutoItems.Excesso
				, COP_AutoItems.QuantFactExec
				, COP_AutoItems.ValorFactExec
				, COP_AutoItems.AMQuantExec
				, COP_AutoItems.AMValorExec
				, COP_AutoItems.TMQuantExec
				, COP_AutoItems.TMValorExec
				, COP_AutoItems.TMenosQuantExec
				, COP_AutoItems.TMenosValorExec
				, COP_AutoItems.AcumuladoExec - COP_AutoItems.TMenosQuantExec
				, (COP_AutoItems.AcumuladoExec - COP_AutoItems.TMenosQuantExec) * COP_AutoItems.PrecoUnitarioExec AS AcumuladoValorExec
				, COP_AutoItems.SaldoExec
				, COP_AutoItems.ExcessoExec
				, Orcamentos_Item.IsGroup AS IsGroup
				, @DepthCounter AS Depth
				, Orcamentos_Item.ParentId AS ParentId
				, Orcamentos_Item.ParentOrder AS ParentOrder
				, RTRIM(AT.OrderPath) + STR(Orcamentos_Item.ParentOrder,5) + '.'
				, 0
				, CASE  WHEN @Modo = 1 THEN ISNULL(COP_AutoItems.ValorFact,0)
						WHEN @Modo = 2 THEN ISNULL(COP_AutoItems.ValorFactExec,0)
						WHEN @Modo = 3 AND Orcamentos_Item.Classificacao<>1 THEN ISNULL(COP_AutoItems.AMQuantExec,0) * ISNULL(COP_AutoItems.PrecoUnitario,0) + 
							         											 ISNULL(COP_AutoItems.TMQuantExec,0) * ISNULL(COP_AutoItems.PrecoUnitario,0)
						WHEN @Modo = 3 AND Orcamentos_Item.Classificacao=1  THEN ISNULL(COP_AutoItems.AMQuantExec,0) * ISNULL(COP_AutoItems_Pai.PrecoUnitario,0) + 
							         											 ISNULL(COP_AutoItems.TMQuantExec,0) * ISNULL(COP_AutoItems_Pai.PrecoUnitario,0)
					END AS   TotalItem
				, (SELECT ISNULL(SUM(TMenosQuant),0)
					FROM COP_AutoItems
					WHERE COP_AutoItems.ItemID = Orcamentos_Item.ItemId
							AND Fechado = 1) AS AcumuladoTMenos
				, (SELECT ISNULL(SUM(TMenosQuantExec),0)
					FROM COP_AutoItems
					WHERE COP_AutoItems.ItemID = Orcamentos_Item.ItemId AND Fechado = 1) 
					AS AcumuladoTMenosExec
				, Orcamentos_Item.Classificacao
				, Orcamentos_Item.Abrev AS ItemDescAbrev
			FROM COP_AutoItems
				INNER JOIN COP_Autos ON COP_AutoItems.AutoID = COP_Autos.ID
				INNER JOIN Orcamentos_Item ON COP_Autos.OrcamentoID = Orcamentos_Item.OrcId AND COP_AutoItems.ItemID = Orcamentos_Item.ItemId
				LEFT JOIN COP_AutoItems COP_AutoItems_Pai ON COP_AutoItems_Pai.ItemID = Orcamentos_Item.ItemPaiID AND COP_AutoItems_Pai.AutoID = COP_Autos.ID
				INNER JOIN #AutoTree AS AT ON Orcamentos_Item.ParentId = AT.ItemId AND AT.Depth = @DepthCounter - 1
			WHERE COP_Autos.ID = @AutoId
	END
	
	--/** SE FOR ADJUDICADO = 1 OU AUTO DE PRODUÇÃO = 3 APAGA ITENS DE CLASSIFICAÇÃO = 3 e 1 **/
	IF (@Modo = 1)
		DELETE FROM #AutoTree WHERE Classificacao IN (1,3)

	ELSE IF (@Modo = 3)
			DELETE FROM #AutoTree WHERE Classificacao = 3
	
	ELSE IF (@Modo = 2)	/**+ EM EXECUTADO TRATA SE NECESSÁRIO OS CUSTOS INDIRECTOS **/
	BEGIN
	
		DECLARE @ItemId AS INT
	
		SELECT TOP 1 @ItemId=ItemId
		  FROM #AutoTree
		 WHERE Classificacao = 3
		   AND QuantFactExec > 0

		IF @@ROWCOUNT > 0
		BEGIN
		
			/**+ Insert root... (ItemId = -1) **/
			INSERT INTO #AutoTree (ItemId, ItemCod, ItemDesc, ItemDescAbrev, IsGroup, Depth, ParentId, ParentOrder, OrderPath, IsSubTotal, Classificacao)
			SELECT -1, OO.OrcCod, OO.OrcDesc, OO.DescAbrev, 1 AS IsGroup, 0 AS Depth, -9999 AS ParentId, 
					0 AS ParentOrder, STR(0,5) AS OrderPath, 0 AS IsSubTotal, 0 AS Classificacao
			  FROM Orcamentos_Orcamento OO 
			 WHERE OrcId = @OrcId
		
			/**+ Insert root for Indirect Costs... (ItemId = -2) **/
			INSERT INTO #AutoTree (ItemId, ItemCod, ItemDesc, ItemDescAbrev, IsGroup, Depth, ParentId, ParentOrder, OrderPath, IsSubTotal, Classificacao)
			SELECT -2, 'CI', 'Custos Indirectos', 'Custos Indirectos', 1 AS IsGroup, 0 AS Depth, -9999 AS ParentId, 
					1 AS ParentOrder, STR(3,5) AS OrderPath, 0 AS IsSubTotal, 3 AS Classificacao
			/** OS TEXTOS SÃO LOCALIZADOS NOS MAPAS **/
			
		END
	END

	/**+ Recalc totals - pending improve performance **/
	DECLARE @xItemId   int
	DECLARE RecalcTotalsCursor CURSOR FOR
		SELECT ItemId
		FROM #AutoTree
		WHERE IsGroup = 1
		ORDER BY OrderPath DESC
	
	OPEN RecalcTotalsCursor
	
	FETCH NEXT FROM RecalcTotalsCursor INTO @xItemId
	
	WHILE (@@fetch_status = 0)
	BEGIN
		UPDATE #AutoTree
		SET		TotalItem			= (SELECT SUM(ISNULL(TotalItem,0))			FROM #AutoTree WHERE ParentId = @xItemId),
				ValorFact			= (SELECT SUM(ISNULL(ValorFact,0))			FROM #AutoTree WHERE ParentId = @xItemId),
				AMValor				= (SELECT SUM(ISNULL(AMValor,0))			FROM #AutoTree WHERE ParentId = @xItemId),
				TMValor				= (SELECT SUM(ISNULL(TMValor,0))			FROM #AutoTree WHERE ParentId = @xItemId),
				TMenosValor			= (SELECT SUM(ISNULL(TMenosValor,0))		FROM #AutoTree WHERE ParentId = @xItemId),
				Acumulado			= (SELECT SUM(ISNULL(Acumulado,0))			FROM #AutoTree WHERE ParentId = @xItemId),
				AcumuladoValor		= (SELECT SUM(ISNULL(AcumuladoValor,0))		FROM #AutoTree WHERE ParentId = @xItemId),
				Saldo				= (SELECT SUM(ISNULL(Saldo,0))				FROM #AutoTree WHERE ParentId = @xItemId),
				Excesso				= (SELECT SUM(ISNULL(Excesso,0))			FROM #AutoTree WHERE ParentId = @xItemId),
				ValorFactExec		= (SELECT SUM(ISNULL(ValorFactExec,0))		FROM #AutoTree WHERE ParentId = @xItemId),
				AMValorExec			= (SELECT SUM(ISNULL(AMValorExec,0))		FROM #AutoTree WHERE ParentId = @xItemId),
				TMValorExec			= (SELECT SUM(ISNULL(TMValorExec,0))		FROM #AutoTree WHERE ParentId = @xItemId),
				TMenosValorExec		= (SELECT SUM(ISNULL(TMenosValorExec,0))	FROM #AutoTree WHERE ParentId = @xItemId),
				AcumuladoExec		= (SELECT SUM(ISNULL(AcumuladoExec,0))		FROM #AutoTree WHERE ParentId = @xItemId),
				AcumuladoValorExec	= (SELECT SUM(ISNULL(AcumuladoValorExec,0)) FROM #AutoTree WHERE ParentId = @xItemId),
				SaldoExec			= (SELECT SUM(ISNULL(SaldoExec,0))			FROM #AutoTree WHERE ParentId = @xItemId),
				ExcessoExec			= (SELECT SUM(ISNULL(ExcessoExec,0))		FROM #AutoTree WHERE ParentId = @xItemId)
		WHERE ItemId				=  @xItemId
		
		FETCH NEXT FROM RecalcTotalsCursor INTO @xItemId
	END
	CLOSE RecalcTotalsCursor
	DEALLOCATE RecalcTotalsCursor
	
	/**+ Insert another line with totals by group (after last item in node tree) **/
	IF @WithTotals = 1
	BEGIN
	
		INSERT INTO #AutoTree
			SELECT ItemId
				, ItemCod
				, ItemDesc
				, Unidade
				, ClasseID
				, EspecialidadeID
				, OriginalQuant
				, OriginalQuantExec
				, OriginalPU
				, OriginalPUExec
				, QuantFact
				, ValorFact
				, AMQuant
				, AMValor
				, TMQuant
				, TMValor
				, TMenosQuant
				, TMenosValor
				, Acumulado
				, AcumuladoValor
				, Saldo
				, Excesso
				, QuantFactExec
				, ValorFactExec
				, AMQuantExec
				, AMValorExec
				, TMQuantExec
				, TMValorExec
				, TMenosQuantExec
				, TMenosValorExec
				, AcumuladoExec
				, AcumuladoValorExec
				, SaldoExec
				, ExcessoExec
				, IsGroup
				, Depth
				, ParentId
				, ParentOrder
				, OrderPath + '99999.'
				, 1 as IsSubTotal
				, TotalItem
				, 0
				, 0
				, Classificacao
				, ItemDescAbrev
			FROM #AutoTree
			WHERE IsGroup = 1
		
		IF (@Modo = 1)
			DELETE FROM #AutoTree WHERE (QuantFact = 0 AND TotalItem = 0)
		ELSE IF (@Modo = 2 OR @Modo = 3)
			DELETE FROM #AutoTree WHERE (QuantFactExec = 0 AND TotalItem = 0)
	
	END
	
	IF (@Modo = 1)
		DELETE FROM #AutoTree WHERE Classificacao = 3
			
	IF (@IgnoreZeroAcumulatedLines = 1)
	BEGIN
		IF (@Modo = 1 OR @Modo = 3) 
			DELETE FROM #AutoTree WHERE (AcumuladoValor = 0)
		ELSE IF (@MODO = 2) 
			DELETE FROM #AutoTree WHERE (AcumuladoValorExec = 0)
	END
	
	/**+ Retrieve results according parameters **/
	SELECT @OrcId AS OrcID
		, @AutoId AS AutoID
		, TAT.ItemId
		, TAT.ItemCod
		, TAT.ItemDesc
		, TAT.Unidade
		, TAT.ClasseID
		, TAT.EspecialidadeID
		, TAT.OriginalQuant
		, TAT.OriginalQuantExec
		, TAT.OriginalPU
		, TAT.OriginalPUExec
		, TAT.QuantFact
		, TAT.ValorFact
		, TAT.AMQuant
		, TAT.AMValor
		, TAT.TMQuant
		, TAT.TMValor
		, TAT.TMenosQuant
		, TAT.TMenosValor
		, TAT.Acumulado
		, TAT.AcumuladoValor
		, TAT.Saldo
		, TAT.Excesso
		, TAT.QuantFactExec
		, TAT.ValorFactExec
		, TAT.AMQuantExec
		, TAT.AMValorExec
		, TAT.TMQuantExec
		, TAT.TMValorExec
		, TAT.TMenosQuantExec
		, TAT.TMenosValorExec
		, TAT.AcumuladoExec
		, TAT.AcumuladoValorExec
		, TAT.SaldoExec
		, TAT.ExcessoExec
		, TAT.IsGroup
		, TAT.Depth
		, TAT.ParentId
		, TAT.ParentOrder
		, TAT.OrderPath
		, TAT.IsSubTotal
		, TAT.TotalItem
		, TAT.AcumuladoTMenos
		, TAT.AcumuladoTMenosExec
		, TAT.Classificacao
		, OO.DecDC, OO.DecDD, OO.DecDEC, OO.DecDES, OO.DecDI
		, OO.DecDN, OO.DecDRS, OO.DecDS, OO.DecDUO
		, TAT.ItemDescAbrev
	FROM  #AutoTree TAT, Orcamentos_Orcamento OO
	WHERE  Depth <= @Depth AND OO.OrcId = @OrcId
	ORDER BY Orderpath

END
GO
ALTER PROCEDURE [dbo].[GCP_VND_ActualizaDocumentoVenda_LinhasCopiadas] 
		@bitDocNovo			AS BIT
	,	@bitLinhasNovas		AS BIT
	,	@bitLinhasAlteradas	AS BIT
	,   @intOperacaoControlaQtdSatisfeita AS INT
AS 

	DECLARE @strERRO	VARCHAR(4000) 
	
	-------------------
	-- Nota: O objectivo dos ABS nos cálculos: --
	-- "ABS(LCSLinha.Quantidade) - ABS(XLCS.[QT])" --> Calcula-se a diferenca em valor absoluto, porque apenas queremos saber a diferença com o valor existente
	-- "(LDSOrigCopia.[Quantidade]  /ABS(LDSOrigCopia.[Quantidade])" --> Coloca o resultado da diferença com o mesmo sinal que a quantidade. 
	-------------------
	
	-- Actualização da LinhasDocStatus
	IF @bitDocNovo = 0 
	BEGIN 
		IF @bitLinhasAlteradas = 1
		BEGIN
			-- Actualiza as quantidades das linhas de Compras --
			UPDATE LDSOrigCopia SET 
				LDSOrigCopia.[QuantCopiada] = 
				CASE WHEN (CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89) AND XLCS.FC = 0 THEN
					LDSOrigCopia.[QuantCopiada] - ((ABS(LCSLinha.Quantidade) - ABS(XLCS.[QT])) / [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				ELSE
					LDSOrigCopia.[QuantCopiada] - (((ABS(LCSLinha.Quantidade) * LCLinha.FactorConv) - (ABS(XLCS.[QT]) * XLCS.[FC])) / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				END
			FROM [dbo].[LinhasComprasStatus] LDSOrigCopia 
			INNER JOIN [dbo].[LinhasCompras] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinhasCompras
			INNER JOIN [dbo].[#TmpLinhas] XLCS ON LDSOrigCopia.[IdLinhasCompras] = XLCS.[IDLOC] 
			INNER JOIN [dbo].[LinhasDocStatus] LCSLinha ON LCSLinha.[IDLinhasDoc] = XLCS.[ID]
			INNER JOIN [dbo].[LinhasDoc] LCLinha ON LCLinha.[ID] = LCSLinha.[IDLinhasDoc]
			WHERE XLCS.[EBD] = 3 AND XLCS.[MOC] = 'C' AND (LDOrigCopia.FactorConv <> 0 OR CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89)
			
			-- Actualiza as quantidades das linhas de Vendas --
			UPDATE LDSOrigCopia SET 
				LDSOrigCopia.[QuantCopiada] = 
				CASE WHEN (CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89) AND XLCS.FC = 0 THEN
					LDSOrigCopia.[QuantCopiada] - ((ABS(LCSLinha.Quantidade) - ABS(XLCS.[QT])) / [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				ELSE
					LDSOrigCopia.[QuantCopiada] - (((ABS(LCSLinha.Quantidade) * LCLinha.FactorConv) - (ABS(XLCS.[QT]) * XLCS.[FC])) / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				END
			FROM [dbo].[LinhasDocStatus] LDSOrigCopia 
			INNER JOIN [dbo].[LinhasDoc] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinhasDoc
			INNER JOIN [dbo].[#TmpLinhas] XLCS ON LDSOrigCopia.[IDLinhasDoc] = XLCS.[IDLOC] 
			INNER JOIN [dbo].[LinhasDocStatus] LCSLinha ON LCSLinha.[IDLinhasDoc] = XLCS.[ID]
			INNER JOIN [dbo].[LinhasDoc] LCLinha ON LCLinha.[ID] = LCSLinha.[IDLinhasDoc]
			WHERE XLCS.[EBD] = 3 AND XLCS.[MOC] = 'V' AND (LDOrigCopia.FactorConv <> 0 OR CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89)
			
			-- Actualiza as quantidades das linhas de Internos --
			UPDATE LDSOrigCopia SET 
				LDSOrigCopia.[QuantCopiada] =
				CASE WHEN (CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89) AND XLCS.FC = 0 THEN
					LDSOrigCopia.[QuantCopiada] - ((ABS(LCSLinha.Quantidade) - ABS(XLCS.[QT])) / [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				ELSE
					LDSOrigCopia.[QuantCopiada] - (((ABS(LCSLinha.Quantidade) * LCLinha.FactorConv) - (ABS(XLCS.[QT]) * XLCS.[FC])) / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				END
			FROM [dbo].[LinhasInternosStatus] LDSOrigCopia 
			INNER JOIN [dbo].[LinhasInternos] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinha
			INNER JOIN [dbo].[#TmpLinhas] XLCS ON LDSOrigCopia.[IDLinha] = XLCS.[IDLOC] 
			INNER JOIN [dbo].[LinhasDocStatus] LCSLinha ON LCSLinha.[IDLinhasDoc] = XLCS.[ID]
			INNER JOIN [dbo].[LinhasDoc] LCLinha ON LCLinha.[ID] = LCSLinha.[IDLinhasDoc]
			WHERE XLCS.[EBD] = 3 AND XLCS.[MOC] = 'N' AND (LDOrigCopia.FactorConv <> 0 OR CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89)
			
			-- Actualiza as quantidades das linhas de Stocks --
			UPDATE LDSOrigCopia SET 
				LDSOrigCopia.[QuantCopiada] = 
				CASE WHEN (CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89) AND XLCS.FC = 0 THEN
					LDSOrigCopia.[QuantCopiada] - ((ABS(LCSLinha.Quantidade) - ABS(XLCS.[QT])) / [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				ELSE
					LDSOrigCopia.[QuantCopiada] - (((ABS(LCSLinha.Quantidade) * LCLinha.FactorConv) - (ABS(XLCS.[QT]) * XLCS.[FC])) / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				END
			FROM [dbo].[LinhasStkStatus] LDSOrigCopia 
			INNER JOIN [dbo].[LinhasStk] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinha
			INNER JOIN [dbo].[#TmpLinhas] XLCS ON LDSOrigCopia.[IDLinha] = XLCS.[IDLOC] 
			INNER JOIN [dbo].[LinhasDocStatus] LCSLinha ON LCSLinha.[IDLinhasDoc] = XLCS.[ID]
			INNER JOIN [dbo].[LinhasDoc] LCLinha ON LCLinha.[ID] = LCSLinha.[IDLinhasDoc]
			WHERE XLCS.[EBD] = 3 AND XLCS.[MOC] = 'S' AND (LDOrigCopia.FactorConv <> 0 OR CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89)
			
			IF @@ERROR <> 0 
			BEGIN 
				SET @strERRO = 'Erro ao actualizar as quantidades copiadas da cópia de linhas.' 
				EXEC [dbo].[GCP_InsereErro] 'E', 204006, @strERRO 
				GOTO ERRO 
			END 
		END
	END 

	IF @bitLinhasNovas = 1
	BEGIN
			-- Actualiza as quantidades das linhas de Compras --
			UPDATE LDSOrigCopia SET 
				LDSOrigCopia.[QuantCopiada] = 
				CASE WHEN (CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89) AND XLCS.FC = 0 THEN
					LDSOrigCopia.[QuantCopiada] + (ABS(XLCS.[QT]) / [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				ELSE
					LDSOrigCopia.[QuantCopiada] + (ABS(XLCS.[QT]) * XLCS.[FC] / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				END
			FROM [dbo].[LinhasComprasStatus] LDSOrigCopia 
			INNER JOIN [dbo].[LinhasCompras] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinhasCompras
			INNER JOIN [dbo].[#TmpLinhas] XLCS ON LDSOrigCopia.[IdLinhasCompras] = XLCS.[IDLOC]
			WHERE (XLCS.[EBD] = 2 OR (XLCS.[EBD] = 3 AND @bitDocNovo = 1)) AND XLCS.[MOC] = 'C' AND (LDOrigCopia.FactorConv <> 0 OR CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89)
			
			-- Actualiza as quantidades das linhas de Vendas --
			UPDATE LDSOrigCopia SET 
				LDSOrigCopia.[QuantCopiada] = 
				CASE WHEN (CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89) AND XLCS.FC = 0 THEN
					LDSOrigCopia.[QuantCopiada] + (ABS(XLCS.[QT]) / [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				ELSE
					LDSOrigCopia.[QuantCopiada] + (ABS(XLCS.[QT]) * XLCS.[FC] / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				END
			FROM [dbo].[LinhasDocStatus] LDSOrigCopia 
			INNER JOIN [dbo].[LinhasDoc] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinhasDoc
			INNER JOIN [dbo].[#TmpLinhas] XLCS ON LDSOrigCopia.[IDLinhasDoc] = XLCS.[IDLOC] 
			WHERE (XLCS.[EBD] = 2 OR (XLCS.[EBD] = 3 AND @bitDocNovo = 1)) AND XLCS.[MOC] = 'V' AND (LDOrigCopia.FactorConv <> 0 OR CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89)
			
			-- Actualiza as quantidades das linhas de Internos --
			UPDATE LDSOrigCopia SET 
				LDSOrigCopia.[QuantCopiada] = 
				CASE WHEN (CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89) AND XLCS.FC = 0 THEN
					LDSOrigCopia.[QuantCopiada] + (ABS(XLCS.[QT]) / [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				ELSE
					LDSOrigCopia.[QuantCopiada] + (ABS(XLCS.[QT]) * XLCS.[FC] / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				END
			FROM [dbo].[LinhasInternosStatus] LDSOrigCopia 
			INNER JOIN [dbo].[LinhasInternos] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinha
			INNER JOIN [dbo].[#TmpLinhas] XLCS ON LDSOrigCopia.[IDLinha] = XLCS.[IDLOC] 
			WHERE (XLCS.[EBD] = 2 OR (XLCS.[EBD] = 3 AND @bitDocNovo = 1)) AND XLCS.[MOC] = 'N' AND (LDOrigCopia.FactorConv <> 0 OR CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89)
			
			-- Actualiza as quantidades das linhas de Stocks --
			UPDATE LDSOrigCopia SET 
				LDSOrigCopia.[QuantCopiada] = 
				CASE WHEN (CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89) AND XLCS.FC = 0 THEN
					LDSOrigCopia.[QuantCopiada] + (ABS(XLCS.[QT]) / [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				ELSE
					LDSOrigCopia.[QuantCopiada] + (ABS(XLCS.[QT]) * XLCS.[FC] / LDOrigCopia.FactorConv * [dbo].[GCP_DevolveSinalLinha] (LDSOrigCopia.[Quantidade]))
				END
			FROM [dbo].[LinhasStkStatus] LDSOrigCopia 
			INNER JOIN [dbo].[LinhasSTK] LDOrigCopia ON LDOrigCopia.Id=LDSOrigCopia.IdLinha
			INNER JOIN [dbo].[#TmpLinhas] XLCS ON LDSOrigCopia.[IDLinha] = XLCS.[IDLOC] 
			WHERE (XLCS.[EBD] = 2 OR (XLCS.[EBD] = 3 AND @bitDocNovo = 1)) AND XLCS.[MOC] = 'S' AND (LDOrigCopia.FactorConv <> 0 OR CAST(XLCS.TL AS INT) < 60 OR CAST(XLCS.TL AS INT) > 89)
		
		IF @@ERROR <> 0 
		BEGIN 
			SET @strERRO = 'Erro ao actualizar as quantidades copiadas da cópia de linhas.' 
			EXEC [dbo].[GCP_InsereErro] 'E', 204006, @strERRO 
			GOTO ERRO 
		END 
		
	END
	
	/* Validação das quantidades copiadas */
	SET @strERRO = ''
 
	IF EXISTS		(
						SELECT		TOP 1 1
						FROM		[dbo].[LinhasComprasStatus] LCSOrigCopia
						INNER JOIN	[dbo].[#TmpLinhas] XLCS ON LCSOrigCopia.[IDLinhasCompras] = XLCS.[IDLOC] 
						WHERE		XLCS.[MOC] = 'C'
								AND	(ROUND(ABS(LCSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LCSOrigCopia.[Quantidade]), 10))
					)

		SET @strERRO = 'Existem quantidades copiadas que ultrapassam a quantidade da linha do documento original.'
	
	ELSE IF EXISTS	(
						SELECT		TOP 1 1
						FROM		[dbo].[LinhasDocStatus] LCSOrigCopia
						INNER JOIN	[dbo].[#TmpLinhas] XLCS ON LCSOrigCopia.[IDLinhasDoc] = XLCS.[IDLOC] 
						WHERE		XLCS.[MOC] = 'V'
								AND	(ROUND(ABS(LCSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LCSOrigCopia.[Quantidade]), 10))
					)
	
		SET @strERRO = 'Existem quantidades copiadas que ultrapassam a quantidade da linha do documento original.'
		
	ELSE IF EXISTS	(
						SELECT		TOP 1 1
						FROM		[dbo].[LinhasInternosStatus] LCSOrigCopia
						INNER JOIN	[dbo].[#TmpLinhas] XLCS ON LCSOrigCopia.[IDLinha] = XLCS.[IDLOC] 
						WHERE		XLCS.[MOC] = 'N'
								AND	(ROUND(ABS(LCSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LCSOrigCopia.[Quantidade]), 10))
					)
	
		SET @strERRO = 'Existem quantidades copiadas que ultrapassam a quantidade da linha do documento original.'
		
	ELSE IF EXISTS	(
						SELECT		TOP 1 1
						FROM		[dbo].[LinhasStkStatus] LCSOrigCopia
						INNER JOIN	[dbo].[#TmpLinhas] XLCS ON LCSOrigCopia.[IDLinha] = XLCS.[IDLOC] 
						WHERE		XLCS.[MOC] = 'S'
								AND	(ROUND(ABS(LCSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LCSOrigCopia.[Quantidade]), 10))
					)
	
		SET @strERRO = 'Existem quantidades copiadas que ultrapassam a quantidade da linha do documento original.'

	IF LEN(@strERRO) > 0 
	BEGIN
			 
		IF @intOperacaoControlaQtdSatisfeita  = 0 -- Aviso 
			EXEC [dbo].[GCP_InsereErro] 'A', 204007, @strERRO 
 		ELSE IF  @intOperacaoControlaQtdSatisfeita  = 1 -- Erro 
			EXEC [dbo].[GCP_InsereErro] 'E', 204007, @strERRO 

			

		UPDATE [dbo].[LinhasComprasStatus]
		SET [QuantCopiada] = [Quantidade]
		FROM [dbo].[LinhasComprasStatus] LCSOrigCopia
		INNER JOIN	[dbo].[#TmpLinhas] XLCS ON LCSOrigCopia.[IDLinhasCompras] = XLCS.[IDLOC] 
		WHERE XLCS.[MOC] = 'C' AND (ROUND(ABS(LCSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LCSOrigCopia.[Quantidade]), 10))

		UPDATE [dbo].[LinhasDocStatus]
		SET [QuantCopiada] = [Quantidade]
		FROM [dbo].[LinhasDocStatus] LCSOrigCopia
		INNER JOIN	[dbo].[#TmpLinhas] XLCS ON LCSOrigCopia.[IdLinhasDoc]  = XLCS.[IDLOC] 
		WHERE XLCS.[MOC] = 'V' AND (ROUND(ABS(LCSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LCSOrigCopia.[Quantidade]), 10))

		UPDATE [dbo].[LinhasInternosStatus]
		SET [QuantCopiada] = [Quantidade]
		FROM [dbo].[LinhasInternosStatus] LCSOrigCopia
		INNER JOIN	[dbo].[#TmpLinhas] XLCS ON LCSOrigCopia.[IdLinha] = XLCS.[IDLOC] 
		WHERE XLCS.[MOC] = 'N' AND (ROUND(ABS(LCSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LCSOrigCopia.[Quantidade]), 10))

		UPDATE [dbo].[LinhasStkStatus]
		SET [QuantCopiada] = [Quantidade]
		FROM [dbo].[LinhasStkStatus] LCSOrigCopia
		INNER JOIN	[dbo].[#TmpLinhas] XLCS ON LCSOrigCopia.[IDLinha] = XLCS.[IDLOC] 
		WHERE XLCS.[MOC] = 'S' AND (ROUND(ABS(LCSOrigCopia.[QuantCopiada]), 10) > ROUND(ABS(LCSOrigCopia.[Quantidade]), 10))
	END
	 

ERRO:
GO
-- *********************************************
-- USADA COMO APOIO Á SP [COP_ComparaOrcamentos]
-- *********************************************

ALTER PROCEDURE [dbo].[COP_GetFullBudget]( @OrcId int,
                                      @Depth int = 99999, 
                                      @ShowItems bit = 0,
                                      @ShowCap bit = 0,
                                      @ShowSubCap bit = 0,
                                      @IdentSpaces bit = 0
                                    ) AS
CREATE TABLE #BudgetTree
(
      ItemId					int             NOT NULL,
      ItemCod					nvarchar(40)    NULL,
      ItemDesc					varchar(4000)   NULL,
      Quant						DECIMAL(30,10)	NULL,
      QuantExec					DECIMAL(30,10)  NULL,
      Unidade					nvarchar(8)     NULL,
      Formula					nvarchar(512)   NULL,
      PrecoCustoFormula			DECIMAL(30,10)  NULL,
      PrecoExecFormula			DECIMAL(30,10)  NULL,
      PrecoVenda				DECIMAL(30,10)  NULL,
      ClasseId					int             NULL,
      SubEmpId					int             NULL,
      AutorizacaoId				int             NULL,
      IsGroup					Bit             NOT NULL,
      Depth						int             NOT NULL,
      ParentId					int             NULL,
      ParentOrder				int             NULL,
      OrderPath					varchar(2048)   NOT NULL,
      IsSubTotal				Bit             NOT NULL,     
      TotalItemCusto			DECIMAL(30,10)  NULL,
      TotalItemVenda			DECIMAL(30,10)  NULL,
      TotalItemExec				DECIMAL(30,10)  NULL,
      TotalItemVendaTax			DECIMAL(30,10)  NULL,
      TotalItemVendaTaxDesc		DECIMAL(30,10)  NULL,
      ItemIdHistorico			int				NULL,
      Abrev						varchar(100)    NULL,
      Classificacao             int             NULL
)
/*
**************************************************************************************
* Name: COP_GetFullBudget
* Objective: Devolve o articulado do orçamento de acordo aos parâmetros seleccionados
* Parameters:
*     @OrcId: Codigo do orçamento
*     @Depth: 0 .. n = Niveís do articulado a ser apresentados [Default 99999]
*     @ShowItems
*	  @ShowCap
*	  @ShowSubCap
*     @IdentSpaces
**************************************************************************************
*/
BEGIN
      SET NOCOUNT ON
      DECLARE @DepthCounter			AS int
      DECLARE @TotalCusto			AS DECIMAL(30,10)
      DECLARE @TotalVenda			AS DECIMAL(30,10)
      DECLARE @TotalExec			AS DECIMAL(30,10)
      DECLARE @TotalCustoCI			AS DECIMAL(30,10)
      DECLARE @TotalExecCI			AS DECIMAL(30,10)
      DECLARE @TotalVendaTax		AS DECIMAL(30,10)
      DECLARE @TotalVendaTaxDesc	AS DECIMAL(30,10)

      DECLARE @TaxaBI				AS DECIMAL(30,10)
      DECLARE @TaxaGG				AS DECIMAL(30,10)
      DECLARE @TaxaBaja				AS DECIMAL(30,10)

      DECLARE @DecDC				AS SmallINT
      DECLARE @DecDUO				AS SmallINT
      DECLARE @DecDEC				AS SmallINT
      DECLARE @DecDES				AS SmallINT
      DECLARE @DecDI				AS SmallINT
      DECLARE @DecDS				AS SmallINT
      DECLARE @DecDRS				AS SmallINT
      DECLARE @DecDN				AS SmallINT
      DECLARE @DecDD				AS SmallINT
      DECLARE @DecMoeda				AS SmallINT

      SET @DepthCounter = 0
      SET @TotalCusto = 0
      SET @TotalVenda = 0
      SET @TotalExec = 0
      SET @TotalCustoCI = 0
      SET @TotalExecCI = 0

      SELECT  @DecDC = O.DecDC, @DecDUO = O.DecDUO, @DecDEC = O.DecDEC, @DecDES = O.DecDES
, @DecDI = O.DecDI, @DecDS = O.DecDS, @DecDRS = O.DecDRS, @DecDN = O.DecDN, @DecDD = O.DecDD
        FROM Orcamentos_Orcamento O
       WHERE OrcId = @OrcID
        
      SELECT TOP 1 @DecMoeda = Moedas.DecArredonda 
        FROM Moedas 
       INNER JOIN COP_Parametros ON Moedas.Moeda = COP_Parametros.Moeda

      SELECT @TaxaBI=TaxaBIndustrial, @TaxaGG=TaxaGGerais, @TaxaBaja=TaxaBaja FROM Orcamentos_Orcamento WHERE OrcId=@OrcId

      /**+ Insert only roots elements... (ParentId = -1 and -2) **/
      INSERT INTO #BudgetTree
        SELECT OI.ItemId AS ItemId,
               OI.ItemCod AS ItemCod,
               OI.ItemDesc AS ItemDesc,
               OI.Quant AS Quant,
               OI.QuantExec AS QuantExec,
               OI.Unidade AS Unidade,
               OI.Formula AS Formula,
               OI.PrecoCustoFormula AS PrecoCustoFormula,
               OI.PrecoExecFormula AS PrecoExecFormula,
               SUM(ValoresModo.venda) AS PrecoVenda,
               OI.ClasseId,
               OI.SubEmpId,
               OI.AutorizacaoId,
               OI.IsGroup AS IsGroup,
               @DepthCounter AS Depth,
               OI.ParentId AS ParentId,
               OI.ParentOrder AS ParentOrder,
               STR((CASE WHEN OI.Classificacao = 4 THEN 4 WHEN OI.Classificacao IN (3, 6) THEN 3 ELSE 0 END),5) + STR(OI.ParentOrder,5) + '.',
               0 as IsSubTotal,
               round(ISNULL(OI.Quant,0.0) * ISNULL(OI.PrecoCustoFormula,0.0),@DecDC) AS TotalItemCusto,
               round(ISNULL(OI.Quant,0.0) * ISNULL(SUM(ValoresModo.venda),0.0),@DecDC) AS TotalItemVenda,
               round(ISNULL(OI.QuantExec,0.0) * ISNULL(OI.PrecoExecFormula,0.0),@DecDC) AS TotalItemExec,
               dbo.COP_CalculaTaxas( @TaxaBI,
                                     @TaxaGG,
                                     0,
                                     round(ISNULL(OI.Quant,0.0) * ISNULL(SUM(ValoresModo.venda),0.0),@DecDC),
                                     round(ISNULL(OI.Quant,0.0) * ISNULL(OI.PrecoCustoFormula,0.0),@DecDC),
                                     @DecDC
                                    ) AS TotalItemVendaTax,
               dbo.COP_CalculaTaxas( @TaxaBI,
                                     @TaxaGG,
                                     @TaxaBaja,
                                     round(ISNULL(OI.Quant,0.0) * ISNULL(SUM(ValoresModo.venda),0.0),@DecDC),
                                     round(ISNULL(OI.Quant,0.0) * ISNULL(OI.PrecoCustoFormula,0.0),@DecDC),
                                     @DecDC
                                    ) AS TotalItemVendaTaxDesc,
               OI.ItemIdHistorico AS ItemIdHistorico,
               OI.Abrev AS Abrev,
               OI.Classificacao         
               FROM (SELECT ParentId, Modo,
                     CASE modo WHEN 1 THEN SUM(ISNULL(OIT.material, 0.0) + ISNULL(OIT.pessoal, 0.0) + ISNULL(OIT.equipamento, 0.0) + ISNULL(OIT.diverso, 0.0)) END AS venda
                     FROM   Orcamentos_ItemValores AS OIT
                     GROUP BY ParentId, Modo) AS ValoresModo
               RIGHT OUTER JOIN Orcamentos_Item OI ON ValoresModo.ParentId = OI.ItemId 
        WHERE OI.ParentId IN (-1, -2) --**+ only root nodes
          AND OI.OrcId = @OrcId  --**+ according budget parameter
        GROUP BY OI.ItemId, OI.ItemCod,
                 OI.ItemDesc, OI.Quant, OI.QuantExec,
                 OI.Unidade, OI.Formula,
                 OI.PrecoCustoFormula, OI.PrecoExecFormula,
                 OI.ClasseId, OI.SubEmpId, OI.AutorizacaoId,
                 OI.ParentId, OI.ParentOrder, OI.IsGroup, 
                 OI.ItemIdHistorico, OI.Abrev, OI.Classificacao 

      /**+ Insert all childrens... **/
      WHILE @@ROWCOUNT > 0
      BEGIN
        SET @DepthCounter = @DepthCounter + 1
        INSERT INTO #BudgetTree
          SELECT OI.ItemId AS ItemId,
                 OI.ItemCod AS ItemCod,
                 (CASE @IdentSpaces WHEN 0 THEN OI.ItemDesc ELSE SPACE(@DepthCounter*4)+OI.ItemDesc END) AS ItemDesc,
                 OI.Quant AS Quant,
                 OI.QuantExec AS QuantExec,
                 OI.Unidade AS Unidade,
                 OI.Formula as Formula,
                 OI.PrecoCustoFormula AS PrecoCustoFormula,
                 OI.PrecoExecFormula AS PrecoExecFormula,
                 SUM(ValoresModo.venda) AS PrecoVenda,
                 OI.ClasseId,
                 OI.SubEmpId,
                 OI.AutorizacaoId,
                 OI.IsGroup AS IsGroup,
                 @DepthCounter AS Depth,
                 OI.ParentId AS ParentId,
                 OI.ParentOrder AS ParentOrder,
                 RTRIM(BT.OrderPath) + STR(OI.ParentOrder,5) + '.' as OrderPath,
                 0 as IsSubTotal,
                 round(ISNULL(OI.Quant,0.0) * ISNULL(OI.PrecoCustoFormula,0.0),@DecDC) AS TotalItemCusto,
                 round(ISNULL(OI.Quant,0.0) * ISNULL(SUM(ValoresModo.venda),0.0),@DecDC) AS TotalItemVenda,
                 round(ISNULL(OI.QuantExec,0.0) * ISNULL(OI.PrecoExecFormula,0.0),@DecDC) AS TotalItemExec,
                 dbo.COP_CalculaTaxas( @TaxaBI,
                                       @TaxaGG,
                                       0,
                                       round(ISNULL(OI.Quant,0.0) * ISNULL(SUM(ValoresModo.venda),0.0),@DecDC),
                                       round(ISNULL(OI.Quant,0.0) * ISNULL(OI.PrecoCustoFormula,0.0),@DecDC),
                                       @DecDC
                                      ) AS TotalItemVendaTax,
                 dbo.COP_CalculaTaxas( @TaxaBI,
                                       @TaxaGG,
                                       @TaxaBaja,
                                       round(ISNULL(OI.Quant,0.0) * ISNULL(SUM(ValoresModo.venda),0.0),@DecDC),
                                       round(ISNULL(OI.Quant,0.0) * ISNULL(OI.PrecoCustoFormula,0.0),@DecDC),
                                       @DecDC
                                      ) AS TotalItemVendaTaxDesc,
                 OI.ItemIdHistorico AS ItemIdHistorico,
                 OI.Abrev AS Abrev,
                 OI.Classificacao         
          FROM #BudgetTree AS BT
          INNER JOIN Orcamentos_Item OI ON OI.ParentId = BT.ItemId AND BT.Depth = @DepthCounter - 1 AND OI.OrcId = @OrcId
          LEFT OUTER JOIN (SELECT ParentId, Modo,
                             CASE modo WHEN 1 THEN SUM(ISNULL(OIT.material, 0.0) + ISNULL(OIT.pessoal, 0.0) + ISNULL(OIT.equipamento, 0.0) + ISNULL(OIT.diverso, 0.0)) END AS venda
                           FROM Orcamentos_ItemValores AS OIT
                           GROUP BY ParentId, Modo) AS ValoresModo
            ON ValoresModo.ParentId = (CASE WHEN OI.Tipo = 1 THEN OI.ItemPaiID ELSE OI.ItemId END) 
          GROUP BY OI.ItemId, OI.ItemCod,
                   OI.ItemDesc, OI.Quant, OI.QuantExec, OI.Unidade,
                   OI.PrecoCustoFormula, OI.PrecoExecFormula, OI.Formula,
                   OI.ClasseId, OI.SubEmpId, OI.AutorizacaoId,
                   OI.ParentId, OI.ParentOrder, BT.OrderPath, OI.IsGroup, 
                   OI.ItemIdHistorico, OI.Abrev, OI.Classificacao
      END


    /**+ Insert root... (ItemId = -1) **/
    INSERT INTO #BudgetTree (ItemId, ItemCod, ItemDesc, IsGroup, Depth, ParentId, ParentOrder, 
                             OrderPath, IsSubTotal, Classificacao)
    SELECT -1, OO.OrcCod, OO.OrcDesc, 1 AS IsGroup, 0 AS Depth, -9999 AS ParentId, 
            0 AS ParentOrder, STR(0,5) AS OrderPath, 0 AS IsSubTotal, 0 AS Classificacao
      FROM Orcamentos_Orcamento OO 
     WHERE OrcId = @OrcId	  
      
    ---- CUSTOS FIXOS
    --INSERT INTO #BudgetTree (ItemId, ItemCod, ItemDesc, Depth, Quant, QuantExec
    --, PrecoCustoFormula, PrecoExecFormula
    --, TotalItemCusto,TotalItemExec, Unidade, Classificacao, ParentId, IsGroup, OrderPath, IsSubTotal, ParentOrder )
    --SELECT -100 -1 * CI.CustIndId, CI.Codigo, CI.Descricao, 1
    --, CI.[Percent]
    --, CI.[PercentExec]
    --		, ISNULL((SELECT SUM(Diverso) FROM Orcamentos_CustIndValores WHERE CustIndId=CI.CustIndId AND Modo=0),0)
    --		, ISNULL((SELECT SUM(Diverso) FROM Orcamentos_CustIndValores WHERE CustIndId=CI.CustIndId AND Modo=2),0)
    --		, (CASE WHEN CI.[Percent] = 0 THEN 0 ELSE ISNULL((SELECT SUM(Diverso) FROM Orcamentos_CustIndValores WHERE CustIndId=CI.CustIndId AND Modo=0),0) * (CI.[Percent] / 100) END) AS TotalItemCusto
    --		, (CASE WHEN CI.[PercentExec] = 0 THEN 0 ELSE ISNULL((SELECT SUM(Diverso) FROM Orcamentos_CustIndValores WHERE CustIndId=CI.CustIndId AND Modo=2),0) * (CI.[PercentExec] / 100) END) AS TotalItemExec
    --		, '%', 4, -3, 0, STR(4,5) + STR((ROW_NUMBER () OVER (ORDER BY CI.CustIndId)),5), 0, 0
    --  FROM Orcamentos_CustInd CI 
    -- WHERE CI.OrcId = @OrcId

        DECLARE @ItemId AS INT
    
        SELECT TOP 1 @ItemId=ItemId
          FROM #BudgetTree
         WHERE Classificacao = 3

        IF @@ROWCOUNT > 0
        BEGIN
            /**+ Insert root for Indirect Costs... (ItemId = -2) **/
            INSERT INTO #BudgetTree (ItemId, ItemCod, ItemDesc, IsGroup, Depth, ParentId, ParentOrder, OrderPath, IsSubTotal, Classificacao)
            SELECT -2, 'C.I.', 'C.I.', 1, 0, -9998, 1, STR(3,5), 0, 3
            
            --/**+ Insert root for Fixed Costs... (ItemId = -3) **/
            --INSERT INTO #BudgetTree (ItemId, ItemCod, ItemDesc, IsGroup, Depth, ParentId, ParentOrder, OrderPath, IsSubTotal, Classificacao)
            --SELECT -3, 'C.F.', 'C.F.', 1, 0, -9997,  2, STR(4,5), 0, 4
            --/** OS TEXTOS SÃO LOCALIZADOS NOS MAPAS **/		
        END

      /**+ Recalc totals - pending improve performance **/
      DECLARE @xItemId int
      DECLARE RecalcTotalsCursor CURSOR FOR
        SELECT ItemId --, OrderPath, Depth
        FROM #BudgetTree
        WHERE IsGroup = 1
        ORDER BY OrderPath DESC
      
      OPEN RecalcTotalsCursor
      FETCH NEXT FROM RecalcTotalsCursor INTO @xItemId
      WHILE (@@fetch_status = 0)
      BEGIN
        UPDATE #BudgetTree
          SET TotalItemCusto          = ISNULL((SELECT SUM(ISNULL(TotalItemCusto,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0),
              TotalItemVenda          = ISNULL((SELECT SUM(ISNULL(TotalItemVenda,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0),
              TotalItemExec           = ISNULL((SELECT SUM(ISNULL(TotalItemExec,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0),
              TotalItemVendaTax	      = ISNULL((SELECT SUM(ISNULL(TotalItemVendatax,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0),
              TotalItemVendaTaxDesc   = ISNULL((SELECT SUM(ISNULL(TotalItemVendaTaxDesc,0.0)) FROM #BudgetTree WHERE ParentId = @xItemId),0.0)
          WHERE ItemId = @xItemId
         FETCH NEXT FROM RecalcTotalsCursor INTO @xItemId
      END
      CLOSE RecalcTotalsCursor
      DEALLOCATE RecalcTotalsCursor

      /**+ Get global totals **/
      SELECT  @TotalCusto = SUM(ISNULL(TotalItemCusto,0.0)),
              @TotalVenda = SUM(ISNULL(TotalItemVenda,0.0)),
              @TotalExec = SUM(ISNULL(TotalItemExec,0.0)),
              @TotalVendaTax = SUM(ISNULL(TotalItemVendaTax,0.0)),
              @TotalVendaTaxDesc = SUM(ISNULL(TotalItemVendaTaxDesc,0.0))
      FROM  #BudgetTree
      WHERE  Depth = 0
          
      /**+ Retrieve results according parameters **/
      SELECT  @OrcId OrcId,
              ItemId,
              ItemCod,
              ItemDesc,
              Quant,
              QuantExec,
              Unidade,
              Formula,
              PrecoCustoFormula,
              PrecoVenda,
              PrecoExecFormula,
              BT.ClasseId,
              GC.Descricao AS Classe,
              BT.SubEmpId,
              GS.Descricao AS Especialidade,
              AutorizacaoId,
              IsGroup,
              Depth,
              ParentId,
              ParentOrder,
              OrderPath,
              IsSubTotal,
              TotalItemCusto,
              TotalItemVenda,
              TotalItemExec,
              convert(DECIMAL(30,10),CASE @TotalCusto WHEN 0 THEN 0 ELSE ROUND((TotalItemCusto/@TotalCusto)*100,0) END) AS PesoCusto,
              convert(DECIMAL(30,10),CASE @TotalVenda WHEN 0 THEN 0 ELSE ROUND((TotalItemVenda/@TotalVenda)*100,0) END) AS PesoVenda,
              convert(DECIMAL(30,10),CASE @TotalExec WHEN 0 THEN 0 ELSE ROUND((TotalItemExec/@TotalExec)*100,0) END) AS PesoExec,
              CASE TotalItemCusto WHEN 0 THEN 0.000 ELSE ROUND(TotalItemVenda/TotalItemCusto,3) END AS KVenda,
              TotalItemVendaTax,
              TotalItemVendaTaxDesc,
              ItemIdHistorico,
              Abrev,
              Classificacao              
      FROM  #BudgetTree BT
      LEFT JOIN Geral_Classe GC ON GC.ClasseId=BT.ClasseId
      LEFT JOIN Geral_SubEmpreitada GS ON GS.SubEmpId=BT.SubEmpId
      WHERE (@ShowItems=1 AND Depth <= @Depth)
         OR (@ShowCap=1 AND @ShowSubCap=0 AND IsGroup=1 AND ParentId=-1)
         OR (@ShowCap=1 AND @ShowSubCap=1 AND IsGroup=1)
      ORDER BY Orderpath
END
GO
ALTER PROCEDURE [dbo].[GCP_VND_ActualizaDocumentoVenda_LinhasStk] @bitDocNovo AS BIT, @uidIDCabecDoc AS UNIQUEIDENTIFIER, @strFilial AS VARCHAR(3), @strTipoDoc AS VARCHAR(5), @strSerie AS VARCHAR(5), @intNumDoc AS INT, 
@strSeccao AS VARCHAR(2), @bitLigaStocks AS BIT, @strTipoMovStk AS VARCHAR(1), @strNatureza AS VARCHAR(1), @fltCambio AS FLOAT, @fltCambioMStk AS FLOAT, @intArredondamentoValoresMStk AS FLOAT, @intArredondamentoPrecosMStk AS FLOAT, @bitLinhasNovas AS BIT, @bitLinhasAlteradas AS BIT
AS 
DECLARE @strERRO VARCHAR(4000) 
DECLARE @intSentidoCambios Int
  
	SET NOCOUNT ON 

    EXEC ADM_DaSentidoCambio @intSentidoCambios OUTPUT

	IF @bitDocNovo = 0 
	BEGIN 
		IF @bitLinhasAlteradas = 1
		BEGIN
			UPDATE LS SET 
				LS.[IDCabecOrig] = @uidIDCabecDoc, LS.[Modulo] = 'V', LS.[Filial] = @strFilial, LS.[TipoDoc] = @strTipoDoc, LS.[Serie] = @strSerie, LS.[NumDoc] = @intNumDoc, LS.[Seccao] = @strSeccao, LS.[NumLinha] = XLS.[NL], LS.[Artigo] = XLS.[AR], LS.[Quantidade] = ABS(XLS.[QT]), LS.[PCM] = XLS.[PCM]
, LS.[PrecUnit] = CASE WHEN XLS.[DV] = 1 
									THEN ABS(ROUND((XLS.[PCMDV] * XLS.[FC]),@intArredondamentoPrecosMStk))
									ELSE CASE WHEN @intSentidoCambios = 0 
                                        THEN CASE WHEN (XLS.[RI]=1 AND XLS.[QT]<>0) THEN ABS(ROUND(((ABS(XLS.[PU])-ABS(XLS.[TIVA]/XLS.[QT]))/@fltCambio*@fltCambioMStk),@intArredondamentoPrecosMStk)) ELSE ABS(ROUND((XLS.[PU]/@fltCambio*@fltCambioMStk),@intArredondamentoPrecosMStk)) END
                                        ELSE CASE WHEN (XLS.[RI]=1 AND XLS.[QT]<>0) THEN ABS(ROUND(((ABS(XLS.[PU])-ABS(XLS.[TIVA]/XLS.[QT]))*@fltCambio/@fltCambioMStk),@intArredondamentoPrecosMStk)) ELSE ABS(ROUND((XLS.[PU]*@fltCambio/@fltCambioMStk),@intArredondamentoPrecosMStk)) END
										END
									END
, LS.[Data] = XLS.[DTS], LS.[TipoLinha] = XLS.[TL], LS.[Armazem] = XLS.[AZ], LS.[Localizacao] = XLS.[LO], LS.[Lote] = XLS.[LT], LS.[FactorConv] = XLS.[FC], LS.[IDLinhaOrig] = XLS.[ID], LS.[NumLinDocOrig] = XLS.[NL]
, LS.[DescontoComercial] = CASE WHEN XLS.[DV] = 1 
											THEN 0
											ELSE CASE WHEN @intSentidoCambios = 0 
                                                THEN ABS(ROUND((XLS.[DC]/@fltCambio*@fltCambioMStk),@intArredondamentoValoresMStk))
                                                ELSE ABS(ROUND((XLS.[DC]*@fltCambio/@fltCambioMStk),@intArredondamentoValoresMStk))
                                                END
											END
, LS.[Formula] = XLS.[FOR], LS.[VariavelA] = XLS.[VA], LS.[VariavelB] = XLS.[VB], LS.[VariavelC] = XLS.[VC], LS.[QntFormula] = XLS.[QTF], LS.[Descricao] = XLS.[DES], LS.[Unidade] = XLS.[UN], LS.[Arred] = XLS.[ARRED], LS.[ObraID] = XLS.[OID], LS.[Devolucao] = XLS.[DV], LS.[PCMDevolucao] = XLS.[PCMDV]
				, LS.[ID] = XLS.[ID], LS.[IDLinhaPai] = XLS.[IDLP]
				, LS.[TipoDocumento] = DV.[TipoDocumento], LS.[PrecoUnitario] = 0
				, LS.[EntradaSaida] = 
					CASE WHEN DV.[PagarReceber] = 'R'
						THEN CASE WHEN XLS.[QT] >= 0 THEN DV.[TipoDocStk] ELSE DV.[NTipoMovStk] END
						ELSE CASE WHEN XLS.[QT] >= 0 THEN DV.[NTipoMovStk] ELSE DV.[TipoDocStk] END
					END
				, LS.[ActPCM] = 
					CASE WHEN DV.[PagarReceber] = 'R'
						THEN CASE WHEN XLS.[QT] >= 0 THEN DV.[ActPCM] ELSE DV.[NActualizaPCM] END
						ELSE CASE WHEN XLS.[QT] >= 0 THEN DV.[NActualizaPCM] ELSE DV.[ActPCM] END
					END
				, LS.[ActPCU] = 
					CASE WHEN DV.[PagarReceber] = 'R'
						THEN CASE WHEN XLS.[QT] >= 0 THEN DV.[ActPCU] ELSE DV.[NActualizaPCU] END
						ELSE CASE WHEN XLS.[QT] >= 0 THEN DV.[NActualizaPCU] ELSE DV.[ActPCU] END
					END
				, LS.[ActUltEntrada] = 
					CASE WHEN DV.[PagarReceber] = 'R'
						THEN CASE WHEN XLS.[QT] >= 0 THEN DV.[ActUltEntrada] ELSE DV.[NActualizaUltimaEntrada] END
						ELSE CASE WHEN XLS.[QT] >= 0 THEN DV.[NActualizaUltimaEntrada] ELSE DV.[ActUltEntrada] END
					END
				, LS.[ActUltSaida] = 
					CASE WHEN DV.[PagarReceber] = 'R'
						THEN CASE WHEN XLS.[QT] >= 0 THEN DV.[ActUltSaida] ELSE DV.[NActualizaUltimaSaida] END
						ELSE CASE WHEN XLS.[QT] >= 0 THEN DV.[NActualizaUltimaSaida] ELSE DV.[ActUltSaida] END
					END
			FROM [dbo].[LinhasStk] LS 
			INNER JOIN [dbo].[CabecDoc] CD ON CD.[Id] = @uidIDCabecDoc
			INNER JOIN [dbo].[#TmpLinhas] XLS ON LS.[IDLinhaOrig] = XLS.[ID] 
			INNER JOIN [dbo].[DocumentosVenda] DV ON DV.[Documento] = @strTipoDoc 
			LEFT JOIN [dbo].[LinhasDoc] LDO ON LDO.[Id] = XLS.[IDLDO]
			LEFT JOIN [dbo].[CabecDoc] CDO ON CDO.[Id] = LDO.[IdCabecDoc]
			LEFT JOIN [dbo].[DocumentosVenda] DVO ON DVO.[Documento] = CDO.[TipoDoc]
			WHERE XLS.[MS] = 'S'
			  AND (XLS.[DOMS] = 0 OR (XLS.[DOMS] = 1 AND ((XLS.[DON] <> @strNatureza) OR ((XLS.[DON] = @strNatureza) AND (NOT XLS.[IDLEST] IS NULL OR NOT CD.[IdCabecEstorno] IS NULL))) OR (DVO.[TipoDocStk] <> @strTipoMovStk)))
			  AND XLS.[EBD] = 3 

			IF @@ERROR <> 0 
			BEGIN 
				SET @strERRO = 'Erro ao actualizar os registos na tabela LinhasStk.' 
				EXEC [dbo].[GCP_InsereErro] 'E', 297001, @strERRO 
				GOTO ERRO 
			END 
		END
	END 

	IF @bitLinhasNovas = 1
	BEGIN
		INSERT INTO [dbo].[LinhasStk](IDCabecOrig, Modulo, Filial, TipoDoc, Serie, NumDoc, Seccao, NumLinha, Artigo, Quantidade, PCM, PrecUnit, Data, TipoLinha
			, Armazem, Localizacao, Lote, FactorConv, IDLinhaOrig, NumLinDocOrig, DescontoComercial
			, Formula, VariavelA, VariavelB, VariavelC, QntFormula, Descricao, Id, Unidade, Arred
			, ObraID, Devolucao, PCMDevolucao, IDLinhaPai
			, TipoDocumento, PrecoUnitario, EntradaSaida, ActPCM, ActPCU, ActUltEntrada, ActUltSaida) 
		SELECT @uidIDCabecDoc, 'V', @strFilial, @strTipoDoc, @strSerie, @intNumDoc, @strSeccao, LD.[NL], LD.[AR], ABS(LD.[QT]), LD.[PCM]
, CASE WHEN LD.[DV] = 1 
				THEN ABS(ROUND((LD.[PCMDV] * LD.[FC]),@intArredondamentoPrecosMStk))
				ELSE CASE WHEN @intSentidoCambios = 0 
                        THEN CASE WHEN (LD.[RI]=1 AND LD.[QT]<>0) THEN ABS(ROUND(((ABS(LD.[PU])-ABS(LD.[TIVA]/LD.[QT]))/@fltCambio*@fltCambioMStk),@intArredondamentoPrecosMStk)) ELSE ABS(ROUND((LD.[PU]/@fltCambio*@fltCambioMStk),@intArredondamentoPrecosMStk)) END
                        ELSE CASE WHEN (LD.[RI]=1 AND LD.[QT]<>0) THEN ABS(ROUND(((ABS(LD.[PU])-ABS(LD.[TIVA]/LD.[QT]))*@fltCambio/@fltCambioMStk),@intArredondamentoPrecosMStk)) ELSE ABS(ROUND((LD.[PU]*@fltCambio/@fltCambioMStk),@intArredondamentoPrecosMStk)) END
					END
			  END
, LD.[DTS], LD.[TL], LD.[AZ], LD.[LO], LD.[LT], LD.[FC], LD.[ID], LD.[NL]
			, CASE WHEN LD.[DV] = 1 
				THEN 0
				ELSE CASE WHEN @intSentidoCambios = 0 
                   THEN ABS(ROUND((LD.[DC]/@fltCambio*@fltCambioMStk),@intArredondamentoValoresMStk))
                   ELSE ABS(ROUND((LD.[DC]/@fltCambio/@fltCambioMStk),@intArredondamentoValoresMStk))
				END
			  END
			, LD.[FOR], LD.[VA], LD.[VB], LD.[VC], LD.[QTF], LD.[DES], LD.[ID], LD.[UN], LD.[ARRED]
			, LD.[OID], LD.[DV], LD.[PCMDV], LD.[IDLP]
			, DV.[TipoDocumento], 0
			, CASE WHEN DV.[PagarReceber] = 'R'
					THEN CASE WHEN LD.[QT] >= 0 THEN DV.[TipoDocStk] ELSE DV.[NTipoMovStk] END
					ELSE CASE WHEN LD.[QT] >= 0 THEN DV.[NTipoMovStk] ELSE DV.[TipoDocStk] END
				END
			, CASE WHEN DV.[PagarReceber] = 'R'
					THEN CASE WHEN LD.[QT] >= 0 THEN DV.[ActPCM] ELSE DV.[NActualizaPCM] END
					ELSE CASE WHEN LD.[QT] >= 0 THEN DV.[NActualizaPCM] ELSE DV.[ActPCM] END
				END
			, CASE WHEN DV.[PagarReceber] = 'R'
					THEN CASE WHEN LD.[QT] >= 0 THEN DV.[ActPCU] ELSE DV.[NActualizaPCU] END
					ELSE CASE WHEN LD.[QT] >= 0 THEN DV.[NActualizaPCU] ELSE DV.[ActPCU] END
				END
			, CASE WHEN DV.[PagarReceber] = 'R'
					THEN CASE WHEN LD.[QT] >= 0 THEN DV.[ActUltEntrada] ELSE DV.[NActualizaUltimaEntrada] END
					ELSE CASE WHEN LD.[QT] >= 0 THEN DV.[NActualizaUltimaEntrada] ELSE DV.[ActUltEntrada] END
				END
			, CASE WHEN DV.[PagarReceber] = 'R'
					THEN CASE WHEN LD.[QT] >= 0 THEN DV.[ActUltSaida] ELSE DV.[NActualizaUltimaSaida] END
					ELSE CASE WHEN LD.[QT] >= 0 THEN DV.[NActualizaUltimaSaida] ELSE DV.[ActUltSaida] END
				END 
		FROM [dbo].[#TmpLinhas] LD 
		INNER JOIN [dbo].[CabecDoc] CD ON CD.[Id] = @uidIDCabecDoc
		INNER JOIN [dbo].[DocumentosVenda] DV ON DV.[Documento] = @strTipoDoc 
		LEFT JOIN [dbo].[LinhasDoc] LDO ON LDO.[Id] = LD.[IDLDO]
		LEFT JOIN [dbo].[CabecDoc] CDO ON CDO.[Id] = LDO.[IdCabecDoc]
		LEFT JOIN [dbo].[DocumentosVenda] DVO ON DVO.[Documento] = CDO.[TipoDoc]
		WHERE LD.[MS] = 'S'
		  AND (LD.[DOMS] = 0 OR (LD.[DOMS] = 1 AND ((LD.[DON] <> @strNatureza) OR ((LD.[DON] = @strNatureza) AND (NOT LD.[IDLEST] IS NULL OR NOT CD.[IdCabecEstorno] IS NULL))) OR (DVO.[TipoDocStk] <> @strTipoMovStk)))
		  AND ([EBD] = 2 OR ([EBD] = 3 AND @bitDocNovo = 1)) 

		IF @@ERROR <> 0 
		BEGIN 
			SET @strERRO = 'Erro ao inserir os registos na tabela LinhasStk.' 
			EXEC [dbo].[GCP_InsereErro] 'E', 297002, @strERRO 
			GOTO ERRO
		END 
	END
ERRO:
GO
ALTER  PROCEDURE [dbo].[GCP_DaRegraPrecoDescontos]
		@Regra			nvarchar(3)		
,		@Campo1			nvarchar(50)	OUT
,		@Campo2			nvarchar(50)	OUT
,		@Artigo			nvarchar(48)	= NULL	
,		@Unidade		nvarchar(5)		= NULL
,		@Cliente		nvarchar(30)	= NULL
,		@Familia		nvarchar(30)	= NULL
,		@TipoCliente	nvarchar(30)	= NULL
,		@Marca      	nvarchar(10)	= NULL -- CR.761
,		@Contrato		NVARCHAR(46)	= NULL 
AS

SET NOCOUNT ON 
SET DATEFORMAT DMY

/* *****************************************************************************************
*		Regras de Cálculo
***************************************************************************************** */
	IF  @Regra = 1 		--> GcpRegrasDescPrec.gcpArtigo
		SET @Campo1= @Artigo
	
	ELSE IF @Regra = 2 		--> GcpRegrasDescPrec.gcpFamilia
		SET @Campo1= @Familia 

	ELSE IF @Regra = 4 		--> GcpRegrasDescPrec.gcpCliente
		SET @Campo1 = @Cliente

	ELSE IF @Regra = 5 		--> GcpRegrasDescPrec.gcpTipoCliente
		SET @Campo1 = @TipoCliente

	ELSE IF @Regra = 6 		--> GcpRegrasDescPrec.gcpClienteArtigo
	BEGIN
		SET @Campo1= @Cliente 
		SET @Campo2 = @Artigo 
	END

	ELSE IF @Regra = 7 		--> GcpRegrasDescPrec.gcpClienteFamilia
	BEGIN
		SET @Campo1 =  @Cliente 
		SET @Campo2 =  @Familia
	END

	ELSE IF @Regra = 9 		--> GcpRegrasDescPrec.gcpTipoClienteArtigo
	BEGIN
		SET @Campo1 =  @TipoCliente 
		SET @Campo2 =  @Artigo 
	END
	
	-- CR.761
	ELSE IF @Regra = 10 	--> GcpRegrasDescPrec.gcpTipoClienteFamilia
	BEGIN
		SET @Campo1 =  @TipoCliente 
		SET @Campo2 =  @Familia
	END

	ELSE IF @Regra = 11		--> GcpRegrasDescPrec.gcpMarca
	BEGIN
		SET @Campo1 =  @Marca -- Colocar @Marca
	END

	ELSE IF @Regra = 12		--> GcpRegrasDescPrec.gcpFamiliaMarca
	BEGIN
		SET @Campo1 =  @Familia 
		SET @Campo2 =  @Marca -- Colocar @Marca
	END
	--^CR.761
	ELSE IF @Regra = 13		--> GcpRegrasDescPrec.gcpContratoArtigo 
	BEGIN
		SET @Campo1 =  @Contrato 
		SET @Campo2 =  @Artigo 
	END
	ELSE IF @Regra = 14		--> GcpRegrasDescPrec.gcpContratoFamilia  
	BEGIN
		SET @Campo1 =  @Contrato 
		SET @Campo2 =  @Familia 
	END
	ELSE IF @Regra = 15		--> GcpRegrasDescPrec.gcpContratoMarca   
	BEGIN
		SET @Campo1 =  @Contrato 
		SET @Campo2 =  @Marca 
	END
	ELSE
	BEGIN
		SET @Campo1 =	@TipoCliente
		SET @Campo2 =	@Familia 
	END
--
GO
ALTER  PROCEDURE [dbo].[GCP_EST_Resumo_Compras] 
	@MoedaVisualizacao     VARCHAR    (3),
	@MoedaBase             BIT            = 1,  -- 0 -> Alternativa; 1 -> Base;
	@SentidoCambio         SMALLINT       = 0,  -- 0 -> Directo; 1 -> Invertido;
	@CambioActualHistorico BIT            = 0,  -- 0 -> Historico; 1 -> Actual;

	@DataIni               DATETIME       = '',
	@DataFinal             DATETIME       = '',
	@Tipo                  NVARCHAR   (1) = 'M',  -- 'M' ->mensal; 'D' -> Diario; 'T' -> Trimestral */
	@WhereRestricoes       NVARCHAR   (4000) = '',
	@Filial                VARCHAR    (3) = '',
	@Documentos            NVARCHAR   (4000) = '',
	@TipoData              NVARCHAR   (1) = 'I',
	@DocConvertidos        BIT            = 1

AS

	DECLARE @txtCambio        VARCHAR(20)
	DECLARE @fltCambioActual  FLOAT
	DECLARE @intCasasDecimais INTEGER
	DECLARE @txtCasasDecimais VARCHAR(10)
	DECLARE @TipoDoc          NVARCHAR(3)
	DECLARE @txtSelect        NVARCHAR(4000)
	DECLARE @txtTipoData      NVARCHAR(30)

	IF @DataIni = '' SET @DataIni = CONVERT(DATETIME,CONVERT(NVARCHAR,YEAR(GETDATE())) + '-01-01')
	IF @DataFinal = '' SET @DataFinal = GETDATE()

	
------- DEFINIÇÕES DA MOEDA DE VISUALIZAÇÃO

	SELECT @fltCambioActual = Venda, @intCasasDecimais = DecArredonda FROM Moedas WHERE Moeda = @MoedaVisualizacao
	IF @@ROWCOUNT = 0
		RAISERROR ('Moeda %s nao existe!', 16, 1, @MoedaVisualizacao)

	SET @txtCasasDecimais = RTRIM(CONVERT(NVARCHAR,@intCasasDecimais))

	IF @CambioActualHistorico=0
		IF @MoedaBase=1 
			SET @txtCambio='CambioMBase' 
 		ELSE 
			SET @txtCambio='CambioMAlt'
	ELSE
		SET @txtCambio=RTRIM(CONVERT(NVARCHAR,@fltCambioActual))

------- FIM DEFINIÇÕES DA MOEDA DE VISUALIZAÇÃO

	IF @TipoData = 'I' 
		SET @txtTipoData = 'Doc.DataIntroducao' 
        ELSE 
		SET @txtTipoData = 'Doc.DataDoc'

	IF @Tipo = 'M' 
		SET @txtSelect = 'SELECT MONTH(' + @txtTipoData + ') AS Mes, ' 
	ELSE 
		IF @Tipo = 'D' 
			SET @txtSelect = 'SELECT DAY(' + @txtTipoData + ') AS Dia, '
	     	ELSE 
			SET @txtSelect = 'SELECT DATEPART(QUARTER,' + @txtTipoData + ') AS Trimestre, '

	IF @SentidoCambio=0
		SET @txtSelect = @txtSelect + 'YEAR(' + @txtTipoData + ') AS Ano, ' +
                'SUM(ROUND(doc.TotalMerc * '               + @txtCambio + ' / doc.Cambio, ' + @txtCasasDecimais + ') - ROUND(doc.TotalDesc * ' + @txtCambio + ' / doc.Cambio, ' + @txtCasasDecimais + ') )  AS TotalLiquido, ' +
                'SUM(ROUND(doc.TotalMerc * '               + @txtCambio + ' / doc.Cambio, ' + @txtCasasDecimais + ') )  AS Mercadoria, ' +
                'SUM(ROUND(doc.TotalIva * '                + @txtCambio + ' / doc.Cambio, ' + @txtCasasDecimais + ') )  AS IVA, ' +
                'SUM(ROUND(doc.TotalDesc * '               + @txtCambio + ' / doc.Cambio, ' + @txtCasasDecimais + ') )  As Descontos, ' +
                'SUM(ROUND(doc.TotalOutros * '             + @txtCambio + ' / doc.Cambio, ' + @txtCasasDecimais + ') )  AS Outros, ' +
                'SUM(ROUND(doc.TotalDespesasAdicionais * ' + @txtCambio + ' / doc.Cambio, ' + @txtCasasDecimais + ') )  AS Despesas ' +
                'FROM CabecCompras doc '
	ELSE
		SET @txtSelect = @txtSelect + 'YEAR(' + @txtTipoData + ') AS Ano, ' +
                'SUM(ROUND(doc.TotalMerc / '               + @txtCambio + ' * doc.Cambio, ' + @txtCasasDecimais + ') - ROUND(doc.TotalDesc / ' + @txtCambio + ' * doc.Cambio, ' + @txtCasasDecimais + ') )  AS TotalLiquido, ' +
                'SUM(ROUND(doc.TotalMerc / '               + @txtCambio + ' * doc.Cambio, ' + @txtCasasDecimais + ') )  AS Mercadoria, ' +
                'SUM(ROUND(doc.TotalIva / '                + @txtCambio + ' * doc.Cambio, ' + @txtCasasDecimais + ') )  AS IVA, ' +
                'SUM(ROUND(doc.TotalDesc / '               + @txtCambio + ' * doc.Cambio, ' + @txtCasasDecimais + ') )  As Descontos, ' +
                'SUM(ROUND(doc.TotalOutros / '             + @txtCambio + ' * doc.Cambio, ' + @txtCasasDecimais + ') )  AS Outros, ' +
                'SUM(ROUND(doc.TotalDespesasAdicionais / ' + @txtCambio + ' * doc.Cambio, ' + @txtCasasDecimais + ') )  AS Despesas ' +
                'FROM CabecCompras doc '
	
	--MF BID:545341/567194
	IF @DocConvertidos = 0
        SET @txtSelect = @txtSelect + ' INNER JOIN (SELECT DISTINCT lc1.IdCabecCompras FROM LinhasCompras lc1 INNER JOIN CabecComprasStatus cds ON cds.IdCabecCompras = lc1.IdCabecCompras LEFT JOIN LinhasCompras lc2 ON lc2.IDLinhaEstorno = lc1.Id WHERE (cds.Estado<>''T'' OR (cds.Estado=''T'' AND lc2.IDLinhaEstorno IS NOT NULL))) LinhasEstorno ON doc.Id = LinhasEstorno.IdCabecCompras '
		
	SET @txtSelect = @txtSelect + 'WHERE ' + @txtTipoData + ' >= ''' + CONVERT(NVARCHAR,CONVERT(SMALLDATETIME,@DataIni)) + ''' AND ' + @txtTipoData + ' <= ''' + CONVERT(NVARCHAR,CONVERT(SMALLDATETIME,@DataFinal)) + ''' '
 
    IF @WhereRestricoes <> ''
        SET @txtSelect = @txtSelect + ' AND ' + @WhereRestricoes

	SET @txtSelect = @txtSelect + ' AND doc.ID NOT IN (Select Distinct IDCabecCompras From CabecComprasStatus Where Anulado=1)'

	IF @Filial<>''
		SET @txtSelect = @txtSelect + 'AND doc.Filial = ''' + @Filial + ''' '
	IF @Documentos<>''
		SET @txtSelect = @txtSelect + 'AND doc.Tipodoc IN ' + @Documentos
	ELSE
		SET @txtSelect = @txtSelect + 'AND doc.TipoDoc IN (SELECT Documento FROM DocumentosCompra WHERE SugestaoEstat=1) '

	IF @Tipo = 'M'
		SET @txtSelect = @txtSelect + 'GROUP BY MONTH(' + @txtTipoData + '), YEAR(' + @txtTipoData + ') '
	ELSE
		IF @Tipo = 'D'
			SET @txtSelect = @txtSelect + 'GROUP BY DAY(' + @txtTipoData + '), YEAR(' + @txtTipoData + ') '
		ELSE
			SET @txtSelect = @txtSelect + 'GROUP BY DATEPART(QUARTER,' + @txtTipoData + '), YEAR(' + @txtTipoData + ') '
	
	SET @txtSelect = @txtSelect + 'ORDER BY 2,1 '
	EXEC (@txtSelect)
GO
/****** Object:  StoredProcedure [dbo].[COP_Orcamentos_CustIndUpdate]    Script Date: 11/21/2008 16:14:29 ******/
ALTER PROCEDURE [dbo].[COP_Orcamentos_CustIndUpdate]
      @SPType     int = 0,
      @CustIndId  int = -1 output,
      @ParentId   int = -1,
      @Codigo     nvarchar(20) = '',
      @Descricao  nvarchar(50) = '',
      @Quant      DECIMAL(30,10) = 0,
      @QuantExec  DECIMAL(30,10) = 0,
      @Unidade    nvarchar(5) = NULL,
      @ClasseId   int = -1,
      @SubEmpId   int = -1,
      @Percent    DECIMAL(30,10) = 0,
      @PercentExec DECIMAL(30,10) = 0,
      @Tipo       smallint = 0,
      @Incidencia smallint = 0     
 
AS
      IF @SPType = 1               /* -=- Insert -=- */
            BEGIN
                  DECLARE @MaxId int
                  SELECT @MaxId = ISNULL(MAX(CustIndId),0)+1
                  FROM Orcamentos_CustInd
            
                  INSERT INTO Orcamentos_CustInd
                  (CustIndId, OrcId, Codigo, Descricao, Quant, 
                  QuantExec, Unidade, ClasseId, SubEmpId, [Percent], PercentExec, Tipo,Incidencia)
                  VALUES (@MaxId, @ParentId, @Codigo, @Descricao, @Quant, 
                  @QuantExec, @Unidade, @ClasseId, @SubEmpId, @Percent, @PercentExec, @Tipo,@Incidencia)

                  SET @CustIndId = @MaxId

            END
      ELSE IF @SPType = 2                /* -=- Update -=- */
            BEGIN
                  UPDATE Orcamentos_CustInd
                  SET OrcId = @ParentId,
                  Codigo = @Codigo,
                  Descricao = @Descricao,
                  Quant = @Quant,
                  QuantExec = @QuantExec,
                  Unidade = @Unidade,
                  ClasseId = @ClasseId,
                  SubEmpId = @SubEmpId,
                  [Percent] = @Percent,
                  PercentExec = @PercentExec,
		          Tipo=@Tipo,
                  Incidencia=@Incidencia
                  WHERE CustIndId = @CustIndId
            END
      ELSE IF @SPType = 3                /* -=- Delete -=- */
            BEGIN
                  DELETE FROM Orcamentos_CustInd
                  WHERE CustIndId = @CustIndId
            END
GO
ALTER  PROCEDURE [dbo].[GCP_EST_Resumo_Compras_Linhas]
	@MoedaVisualizacao     VARCHAR    (3),
	@MoedaBase             BIT            = 1,  -- 0 -> Alternativa; 1 -> Base;
	@SentidoCambio         SMALLINT       = 0,  -- 0 -> Directo; 1 -> Invertido;
	@CambioActualHistorico BIT            = 0,  -- 0 -> Historico; 1 -> Actual;

	@DataIni               DATETIME       = '',
	@DataFinal             DATETIME       = '',
	@Tipo                  NVARCHAR   (1) = 'M',  -- 'M' ->mensal; 'D' -> Diario; 'T' -> Trimestral */
    @WhereRestricoes       NVARCHAR   (4000) = '',
	@Filial                VARCHAR    (3) = '',
	@Documentos            NVARCHAR(4000) = '',
	@TipoData              NVARCHAR   (1) = 'I',
	@DocConvertidos        BIT            = 1


AS
	DECLARE @txtCambio        VARCHAR(20)
	DECLARE @fltCambioActual  FLOAT
	DECLARE @intCasasDecimais INTEGER
	DECLARE @txtCasasDecimais VARCHAR(10)
	DECLARE @TipoDoc          NVARCHAR(3)
	DECLARE @txtSELECT        NVARCHAR(4000)
	DECLARE @txtTipoData      NVARCHAR(30)


	IF @DataIni = '' 
		SET @DataIni = CONVERT(DATETIME,CONVERT(NVARCHAR,YEAR(GETDATE())) + '-01-01')
	IF @DataFinal = '' 
		SET @DataFinal = GETDATE()

------- DEFINIÇÕES DA MOEDA DE VISUALIZAÇÃO

	SELECT @fltCambioActual = Venda, @intCasasDecimais = DecArredonda FROM Moedas WHERE Moeda = @MoedaVisualizacao
	IF @@ROWCOUNT = 0
		RAISERROR ('Moeda %s nao existe!', 16, 1, @MoedaVisualizacao)

	SET @txtCasasDecimais = RTRIM(CONVERT(NVARCHAR,@intCasasDecimais))

	IF @CambioActualHistorico=0
		IF @MoedaBase=1 
			SET @txtCambio='CambioMBase' 
 		ELSE 
			SET @txtCambio='CambioMAlt'
	ELSE
		SET @txtCambio=RTRIM(CONVERT(NVARCHAR,@fltCambioActual))

------- FIM DEFINIÇÕES DA MOEDA DE VISUALIZAÇÃO

	IF @TipoData = 'I' 
		SET @txtTipoData = 'Doc.DataIntroducao' 
        ELSE 
		SET @txtTipoData = 'Doc.DataDoc'

	IF @Tipo = 'M' 
		SET @txtSELECT = 'SELECT MONTH(' + @txtTipoData + ') AS Mes, ' 
	ELSE 
		IF @Tipo = 'D' 
			SET @txtSELECT = 'SELECT DAY(' + @txtTipoData + ') AS Dia, '
	     	ELSE 
			SET @txtSELECT = 'SELECT DATEPART(QUARTER,' + @txtTipoData + ') AS Trimestre, '

 
	IF @SentidoCambio=0
		SET @txtSELECT = @txtSELECT + 'YEAR(' + @txtTipoData + ') AS Ano, SUM(Linhas.Quantidade * Linhas.FactorConv) AS Quantidade, ' +
	     'SUM(ROUND(Linhas.PrecoLiquido * '                                         + @txtCambio + ' / doc.Cambio, ' + @txtCasasDecimais + ') )  AS TotalLiquido, ' +
	     'SUM(ROUND(Linhas.TotalIliquido * '                                        + @txtCambio + ' / doc.Cambio, ' + @txtCasasDecimais + ') )  AS Mercadoria, ' +
	     'SUM(-ROUND((Linhas.TotalDA + Linhas.TotalDC + Linhas.TotalDF) * '            + @txtCambio + ' / doc.Cambio, ' + @txtCasasDecimais + ') )  As Descontos, ' +
	     'SUM(ROUND((Linhas.CustoAdicionalManual + Linhas.CustoAdicionalRateio) * ' + @txtCambio + ' / doc.Cambio, ' + @txtCasasDecimais + ') )  AS Despesas ' +
	     'FROM LinhasCompras Linhas INNER JOIN '
	ELSE
		SET @txtSELECT = @txtSELECT + 'YEAR(' + @txtTipoData + ') AS Ano, SUM(Linhas.Quantidade * Linhas.FactorConv) AS Quantidade, ' +
	     'SUM(ROUND(Linhas.PrecoLiquido / '                                         + @txtCambio + ' * doc.Cambio, ' + @txtCasasDecimais + ') )  AS TotalLiquido, ' +
	     'SUM(ROUND(Linhas.TotalIliquido / '                                        + @txtCambio + ' * doc.Cambio, ' + @txtCasasDecimais + ') )  AS Mercadoria, ' +
	     'SUM(-ROUND((Linhas.TotalDA + Linhas.TotalDC + Linhas.TotalDF) / '           + @txtCambio + ' * doc.Cambio, ' + @txtCasasDecimais + ') )  As Descontos, ' +
	     'SUM(ROUND((Linhas.CustoAdicionalManual + Linhas.CustoAdicionalRateio) / ' + @txtCambio + ' * doc.Cambio, ' + @txtCasasDecimais + ') )  AS Despesas ' +
	     'FROM LinhasCompras Linhas INNER JOIN '


    IF @WhereRestricoes <> ''
    BEGIN
        IF CHARINDEX('Artigo.Familia',@WhereRestricoes,0) > 0
            SET @txtSelect = @txtSelect + 'Artigo ON linhas.Artigo = Artigo.Artigo INNER JOIN '

        SET @txtSELECT = @txtSELECT + 'CabecCompras Doc ON linhas.IdCabecCompras = Doc.Id ' 

        --MF BID:545341/567194
		IF @DocConvertidos = 0
            SET @txtSelect = @txtSelect + 'INNER JOIN (SELECT DISTINCT lc1.IdCabecCompras FROM LinhasCompras lc1 INNER JOIN CabecComprasStatus cds ON cds.IdCabecCompras = lc1.IdCabecCompras LEFT JOIN LinhasCompras lc2 ON lc2.IDLinhaEstorno = lc1.Id WHERE (cds.Estado<>''T'' OR (cds.Estado=''T'' AND lc2.IDLinhaEstorno IS NOT NULL))) LinhasEstorno ON doc.Id = LinhasEstorno.IdCabecCompras '

        IF CHARINDEX('COP_Obras.Codigo',@WhereRestricoes,0) > 0
            SET @txtSelect = @txtSelect + ' INNER JOIN COP_Obras ON doc.ObraID = COP_Obras.ID'

        SET @txtSelect = @txtSelect + ' WHERE ((linhas.Tipolinha>=''10'' AND linhas.tipolinha<=''29'') OR (linhas.Tipolinha=''91'')) AND ' + @txtTipoData + ' >= ''' + CONVERT(NVARCHAR,CONVERT(SMALLDATETIME,@DataIni)) + ''' AND ' + @txtTipoData + ' <= ''' + CONVERT(NVARCHAR,CONVERT(SMALLDATETIME,@DataFinal)) + ''' '

        SET @txtSelect = @txtSelect + ' AND ' + @WhereRestricoes
    END

	SET @txtSelect = @txtSelect + ' AND doc.ID NOT IN (Select Distinct IDCabecCompras From CabecComprasStatus Where Anulado=1)'
	
	IF @Filial<>''
		SET @txtSELECT = @txtSELECT + 'AND doc.Filial = ''' + @Filial + ''' '
	IF @Documentos<>''
		SET @txtSELECT = @txtSELECT + 'AND doc.Tipodoc IN ' + @Documentos
	ELSE
		SET @txtSELECT = @txtSELECT + 'AND doc.TipoDoc IN (SELECT Documento FROM DocumentosCompra WHERE SugestaoEstat=1) '
	IF @Tipo = 'M'
		SET @txtSELECT = @txtSELECT + 'GROUP BY MONTH(' + @txtTipoData + '), YEAR(' + @txtTipoData + ') '
	ELSE
		IF @Tipo = 'D'
			SET @txtSELECT = @txtSELECT + 'GROUP BY DAY(' + @txtTipoData + '), YEAR(' + @txtTipoData + ') '
		ELSE
	    	SET @txtSELECT = @txtSELECT + 'GROUP BY DATEPART(QUARTER,' + @txtTipoData + '), YEAR(' + @txtTipoData + ') '
	SET @txtSELECT = @txtSELECT + 'ORDER BY 2,1 '
	EXEC (@txtSELECT)
	print @txtSELECT
GO
ALTER   PROCEDURE [dbo].[COP_Orcamentos_MedicaoSelect]
@SPType int = 0,
@MedId int = 0,
@ItemId int = 0,
@IsExec bit = 0
AS
IF @SPType = 4   /* -=- GetList -=- */
BEGIN
/* Nao implementado */
SELECT MedOrcId, Descricao
FROM Orcamentos_Medicao
WHERE ItemId = @ItemId
ORDER BY Ordem
END
ELSE IF @SPType = 5  /* -=- GetIdList -=- */
BEGIN
SELECT MedOrcId
FROM Orcamentos_Medicao
WHERE ItemId = @ItemId
AND IsExec = @IsExec
ORDER BY Ordem
END
ELSE IF @SPType = 6  /* -=- GetRecord -=- */
BEGIN
SELECT *
FROM Orcamentos_Medicao
WHERE MedOrcId = @MedId
END
ELSE IF @SPType = 7  /* -=- GetAcoList -=- */
BEGIN
SELECT PesosAcoId, Diametro, Peso
FROM Orcamentos_PesosAco
END
GO
--  
-- [COP_Orcamentos_MedicaoUpdate] - Update, Insert and Delete data on COP_Orcamentos_MedicaoUpdate  
--    

ALTER PROCEDURE [dbo].[COP_Orcamentos_MedicaoUpdate]  @SPType		int = 0,
	@MedId 			int = -1 output,
	@ItemId			int = -1,
	@Desc			nvarchar(75) = '',
	@Partes			DECIMAL(30,10) = 0,
	@Comprimento	DECIMAL(30,10) = 0,
	@Largura		DECIMAL(30,10) = 0,
	@Altura			DECIMAL(30,10) = 0,
	@Peso			DECIMAL(30,10) = 0,
	@Ordem			int = 0,
	@IsAco			bit = 0,
	@IsExec			bit = 0,
    @ItemCriadorID	int = NULL,
    @EFormula		tinyint = 3
AS  
BEGIN  
	IF @SPType = 1			/* -=- Insert -=- */
		BEGIN
			DECLARE @MaxId int
			SELECT @MaxId = ISNULL(MAX(MedOrcId),0)+1
			FROM Orcamentos_Medicao
			INSERT INTO Orcamentos_Medicao
			(MedOrcId, ItemId, Descricao, Partes, Comprimento,
			Largura, Altura, Peso, Ordem, IsAco, IsExec, ItemCriadorID, EFormula)
			VALUES (@MaxId, @ItemId, @Desc, @Partes, @Comprimento,
			@Largura, @Altura, @Peso, @Ordem, @IsAco, @IsExec, @ItemCriadorID, @EFormula)
			SET @MedId = @MaxId
		END
	ELSE IF @SPType = 2			/* -=- Update -=- */
		BEGIN
			UPDATE Orcamentos_Medicao
			SET ItemId = @ItemId,
			Descricao = @Desc,
			Partes = @Partes,
			Comprimento = @Comprimento,
			Largura = @Largura,
			Altura = @Altura,
			Peso = @Peso,
			Ordem = @Ordem,
			IsAco = @IsAco,
			IsExec = @IsExec,
			ItemCriadorID = @ItemCriadorID,
            EFormula = @EFormula
			WHERE MedOrcId = @MedId
		END
	ELSE IF @SPType = 3			/* -=- Delete -=- */
		BEGIN
			DELETE FROM Orcamentos_Medicao
			WHERE MedOrcId = @MedId
		END  
END
GO
ALTER  PROCEDURE [dbo].[COP_Orcamentos_PesosAcoSelect]
	@SPType		int = 0,
	@PesosAcoId	int = 0,
	@ItemId		int = 0,
	@IsExec		bit = 0
AS
	IF @SPType = 5		/* -=- GetIdList -=- */
		BEGIN
			SELECT PesosAcoId
			FROM Orcamentos_PesosAco
		END
	ELSE IF @SPType = 6		/* -=- GetRecord -=- */
		BEGIN
			SELECT *
			FROM Orcamentos_PesosAco
			WHERE PesosAcoId = @PesosAcoId
		END
GO
ALTER PROCEDURE [dbo].[COP_CorreccaoErrosIntegridade] AS
BEGIN

      EXEC STD_DropTempTable #ItensValidos
      EXEC STD_DropTempTable #CIItensValidos

      SELECT ItemId INTO #ItensValidos FROM Orcamentos_Item WHERE OrcID IN (SELECT OrcID FROM Orcamentos_Orcamento)
      SELECT CustIndID INTO #CIItensValidos FROM Orcamentos_CustInd WHERE OrcID IN (SELECT OrcID FROM Orcamentos_Orcamento)

      --*********************************************************************************************************************************
      --*********************    Orçamento
      --*********************************************************************************************************************************

      --Items Orçamento - orçamento (Items sem orçamento)
      DELETE FROM COP_AutosItemSubstituicao WHERE ItemID IN (SELECT ItemID FROM #ItensValidos)

      UPDATE COP_PedidoPrecoItems SET ItemID = NULL, TrabItemOrcaID = NULL WHERE ItemID IN (SELECT ItemID FROM #ItensValidos)

      --Items Orçamento - Items orçamento (Estrutura hierárquica)
      UPDATE Orcamentos_Item SET ParentID = -1 WHERE ParentID NOT IN (-1,-2) AND ParentID NOT IN (SELECT ItemID FROM #ItensValidos)

      --Items Orçamento - Items orçamento (Obra - Subempreitada) (Items de subempreitada sem item correspondente na obra principal)
      UPDATE Orcamentos_Item SET ItemPaiID = NULL WHERE ItemPaiID NOT IN (SELECT ItemID FROM #ItensValidos)

      --Items valores - Items orçamento (Valores de items inexistentes)
      DELETE FROM Orcamentos_ItemValores WHERE ParentID NOT IN (SELECT ItemID FROM #ItensValidos)

      --Custos Indirectos - Valores (Valores sem item)
      DELETE FROM Orcamentos_CustIndValores WHERE CustIndID NOT IN (SELECT CustIndID FROM #CIItensValidos)

      --Recursos (Orçamento) - Items orçamento (Recursos de items inexistente)
      DELETE FROM Orcamentos_TrabItemOrca 
        WHERE (ItemID NOT IN (SELECT ItemID FROM #ItensValidos) AND CustIndID IS NULL)
           OR (CustIndID NOT IN (SELECT CustIndID FROM #CIItensValidos) AND ItemID IS NULL)

      --Fichas rendimento (Orçamento) - Items orçamento (Fichas de items inexistente)
      DELETE FROM Orcamentos_TrabalhoOrca
        WHERE (ItemID NOT IN (SELECT ItemID FROM #ItensValidos) AND CustIndID IS NULL)
           OR (CustIndID NOT IN (SELECT CustIndID FROM #CIItensValidos) AND ItemID IS NULL) 

      --Decomposição (Orçamento) - recursos (Recursos de fichas inexistentes)
      UPDATE COP_PedidoPrecoItems SET ItemID = NULL, TrabItemOrcaID = NULL
      WHERE TrabItemOrcaId IN (SELECT TrabItemOrcaId 
                                  FROM Orcamentos_TrabItemOrca 
                                 WHERE TrabalhoOrcaID NOT IN (SELECT TrabalhoOrcaID 
                                                                FROM Orcamentos_TrabalhoOrca) 
                                   AND TrabalhoOrcaID IS NOT NULL)

      DELETE FROM Orcamentos_TrabItemOrca 
     WHERE TrabalhoOrcaID NOT IN (SELECT TrabalhoOrcaID FROM Orcamentos_TrabalhoOrca) AND TrabalhoOrcaID IS NOT NULL

      --Medições - Items orçamento (Medições de items inexistentes)
      DELETE FROM Orcamentos_Medicao WHERE ItemID NOT IN (SELECT ItemID FROM #ItensValidos)

      --Items Orçamento - Entidades (Entidades inexistentes)
      UPDATE Orcamentos_Item SET FornID = -1 WHERE FornID <> -1 AND FornID NOT IN (SELECT EntidadeID FROM Geral_Entidade)

      --Autorizações - Autorizações (Estrutura Hierárquica)
      UPDATE Orcamentos_Autorizacao SET ParentID = -1 WHERE ParentID <> -1 AND ParentID NOT IN (SELECT AutorizacaoID FROM Orcamentos_Autorizacao)

      --Items Orçamento - Autorizações (Autorizações inexistentes)
      UPDATE Orcamentos_Item SET AutorizacaoID = -1 WHERE AutorizacaoID <> -1 AND AutorizacaoID NOT IN (SELECT AutorizacaoID FROM Orcamentos_Autorizacao)

      --*********************************************************************************************************************************
      --*********************    Diagramas
      --*********************************************************************************************************************************

      --Diagramas Projects - orçamentos (Diagramas de orçamentos inexistentes)
      DELETE FROM Diagramas_ProjectFileManager WHERE OrcID NOT IN (SELECT OrcID FROM Orcamentos_Orcamento)

      --Diagramas Crono Financeiro - Actividades (Diagramas com actividades inexistentes)
      UPDATE Diagramas_CronoFinanceiro SET ActivityID = -1 WHERE ActivityID <> -1 AND ActivityID NOT IN (SELECT ActivityID FROM Diagramas_Actividades)

      --Diagramas Crono Financeiro - orçamentos (Cronogramas financeiros de orçamentos inexistentes)
      DELETE FROM Diagramas_CronoFinanceiro WHERE OrcamentoID NOT IN (SELECT OrcID FROM Orcamentos_Orcamento)

      --Diagramas Crono Financeiro C. Ind. - Actividades (Diagramas com actividades inexistentes - C.Ind.)
      UPDATE Diagramas_CronoFinanceiroCIndirectos SET ActivityCIndID = -1 WHERE ActivityCIndID <> -1 AND ActivityCIndID NOT IN (SELECT ActivityCIndID FROM Diagramas_ActividadesCIndirectos)

      --Diagramas Crono Financeiro C. Ind. - orçamentos (Cronogramas financeiros de orçamentos inexistentes - C.Ind.)
      DELETE FROM Diagramas_CronoFinanceiroCIndirectos WHERE OrcamentoID NOT IN (SELECT OrcID FROM Orcamentos_Orcamento)

      --Diagramas Actividades - orçamentos (Diagramas de orçamentos inexistentes)
      DELETE FROM Diagramas_Actividades WHERE OrcID NOT IN (SELECT OrcID FROM Orcamentos_Orcamento)

      --Diagramas Actividades - Items (Actividade de items inexistentes)
      DELETE FROM Diagramas_Actividades WHERE ItemID NOT IN (SELECT ItemID FROM #ItensValidos)

      --Diagramas Actividades C. Ind. - orçamentos (Diagramas de orçamentos inexistentes - C.Ind.)
      DELETE FROM Diagramas_ActividadesCIndirectos WHERE OrcID NOT IN (SELECT OrcID FROM Orcamentos_Orcamento)

      --Diagramas Actividades C. Ind. - Custos Ind. (Actividade de items inexistentes - C.Ind.)
      DELETE FROM Diagramas_ActividadesCIndirectos WHERE ItemCIndID <> -1 AND ItemCIndID NOT IN (SELECT CustIndID FROM #CIItensValidos)

      --*********************************************************************************************************************************
      --*********************    Finalizar
      --*********************************************************************************************************************************


      --Items - orçamentos (Items sem orçamento)
      DELETE FROM Orcamentos_Item WHERE ItemId NOT IN (SELECT ItemId FROM #ItensValidos)

      --Custos Indirectos - orçamentos (Custos sem orçamento)
      DELETE FROM Orcamentos_CustInd WHERE CustIndId NOT IN (SELECT CustIndId FROM #CIItensValidos)

      EXEC STD_DropTempTable #ItensValidos
      EXEC STD_DropTempTable #CIItensValidos

END
--
GO
ALTER PROCEDURE [dbo].[GCP_ValidaActualizacao_Periodos] @strModulo AS VARCHAR(1), @strTipoDoc AS VARCHAR(5), @datDataDoc AS DATETIME
AS
DECLARE @strERRO	AS VARCHAR(512)
	
	SET NOCOUNT ON

	IF @strModulo = 'V'
	BEGIN
		IF EXISTS(SELECT TOP 1 [Documento] FROM [dbo].[PeriodosBloqueadosVendas] WHERE [Documento] = @strTipoDoc AND @datDataDoc BETWEEN [DataInicial] AND DateAdd(s,-1,DateAdd(d,1,[DataFinal]))) --BID: 574637/577702
		BEGIN
			SET @strERRO = 'O documento encontra-se dentro de um Período Bloqueado.'
			EXEC [dbo].[GCP_InsereErro] 'E', 021001, @strERRO
		END
	END
	ELSE
	BEGIN
		IF EXISTS(SELECT TOP 1 [Documento] FROM [dbo].[PeriodosBloqueadosCompras] WHERE [Documento] = @strTipoDoc AND @datDataDoc BETWEEN [DataInicial] AND DateAdd(s,-1,DateAdd(d,1,[DataFinal]))) --BID: 574637/577702
		BEGIN
			SET @strERRO = 'O documento encontra-se dentro de um Período Bloqueado.'
			EXEC [dbo].[GCP_InsereErro] 'E', 021001, @strERRO
		END
	END
GO
