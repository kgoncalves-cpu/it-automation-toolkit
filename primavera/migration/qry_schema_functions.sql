/*

    OpenDBDiff 0.13.0.191
    https://github.com/OpenDBDiff/OpenDBDiff

    Script created by P07-NADIA-HPDSK\user on 26/11/2024 at 12:23:55.

    Created on:  P07-NADIA-HPDSK
    Source:      PRIDBR10FIN on P07-NADIA-HPDSK\LP915SQL2019
    Destination: PRITBR08 on P07-NADIA-HPDSK\LP915SQL2019

    ### This script performs actions to change the Destination schema to the Source schema. ###

*/

USE [PRITBR08]
GO

ALTER FUNCTION [dbo].[GPR_UDF_DataInicioSugereOperacoes]
(
	@Artigo 		nvarchar(48),
	@Alternativa 	nvarchar(2),
	@Quantidade		float = 1,
	@DataIni 		datetime
)
RETURNS @OPERACOES TABLE 
(
	IDOperacao int NULL,
	Operacao smallint NULL,
	IDCentroTrabalho int NULL,
	DataIniPrevista datetime NULL,
	DataFimPrevista datetime NULL,
	Descricao nvarchar(50)	NULL,
	CoeficienteSobreposicao float NULL,
	CustoMaquina money NULL,
	CustoOperador money NULL,
	TempoFixo tinyint NULL,
	TempoPrevisto float NULL,
	TempoUnitario float NULL,
	TempoOperadorPrevisto float NULL,
	TempoOperadorUnitario float NULL,
	TempoMaquinaPrevisto float NULL,
	TempoMaquinaUnitario float NULL,
	TempoPreparacao float NULL,
	TempoEspera float NULL,
	TempoMovimentacao float NULL,
	UnidadeTempo nvarchar(10) NULL,
	OperacaoProducao nvarchar(15) NULL,
	ConsumoVar INT null,
	SubContratacao bit NULL,  
	ArtigoServico nvarchar(48),
	FatorOcupacao float NULL  
)
AS
BEGIN
	INSERT INTO @OPERACOES (IDOperacao, Operacao, IDCentroTrabalho, DataIniPrevista, DataFimPrevista, Descricao, CoeficienteSobreposicao, CustoMaquina, CustoOperador, TempoFixo, TempoPrevisto, TempoUnitario, TempoMaquinaPrevisto, TempoMaquinaUnitario, TempoOperadorPrevisto, TempoOperadorUnitario, TempoPreparacao, TempoEspera, TempoMovimentacao, UnidadeTempo, OperacaoProducao, ConsumoVar, SubContratacao, ArtigoServico, FatorOcupacao)	
	SELECT
		a.IDOperacao, 
		a.Operacao, 
		a.IDCentroTrabalho,
		@DataIni,
		@DataIni, 
		a.Descricao, 
		ISNULL(a.CoeficienteSobreposicao, 0) AS CoeficienteSobreposicao, 
		CASE b.CustoHoraMaquinaRevisto WHEN 0 THEN b.CustoHoraMaquinaCalculado ELSE b.CustoHoraMaquinaRevisto END,
		CASE b.CustoHoraOperadorRevisto WHEN 0 THEN b.CustoHoraOperadorCalculado ELSE b.CustoHoraOperadorRevisto END,
		a.TempoFixo, 
		Tempo = CASE a.TempoFixo WHEN 0 THEN (a.TempoOperacao / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END) * @Quantidade) + a.TempoPreparacao  + a.TempoEspera  + a.TempoMovimentacao WHEN 1 THEN a.TempoOperacao + a.TempoPreparacao  + a.TempoEspera  + a.TempoMovimentacao WHEN 2 THEN (CEILING(@Quantidade / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END)) * a.TempoOperacao) + a.TempoPreparacao  + a.TempoEspera  + a.TempoMovimentacao END,
		TempoUn = CASE a.TempoFixo WHEN 0 THEN ((a.TempoOperacao / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END) * @Quantidade) + a.TempoPreparacao  + a.TempoEspera  + a.TempoMovimentacao) / @Quantidade WHEN 1 THEN (a.TempoOperacao + a.TempoPreparacao  + a.TempoEspera  + a.TempoMovimentacao) / @Quantidade WHEN 2 THEN ((CEILING(@Quantidade / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END)) * a.TempoOperacao) + a.TempoPreparacao  + a.TempoEspera  + a.TempoMovimentacao) / @Quantidade END,
		TempoMaquina = CASE a.TempoFixo WHEN 0 THEN (a.TempoMaquina / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END) * @Quantidade) WHEN 1 THEN a.TempoMaquina WHEN 2 THEN (CEILING(@Quantidade / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END)) * a.TempoMaquina) END,
		TempoMaquinaUn = CASE a.TempoFixo WHEN 0 THEN (a.TempoMaquina / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END) * @Quantidade) / @Quantidade WHEN 1 THEN a.TempoMaquina / @Quantidade WHEN 2 THEN (CEILING(@Quantidade / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END)) * a.TempoMaquina) / @Quantidade END,
		TempoHomem = CASE a.TempoFixo WHEN 0 THEN (a.TempoOperador / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END) * @Quantidade) WHEN 1 THEN a.TempoOperador WHEN 2 THEN (CEILING(@Quantidade / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END)) * a.TempoOperador) END,
		TempoHomemUn = CASE a.TempoFixo WHEN 0 THEN (a.TempoOperador / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END) * @Quantidade) / @Quantidade WHEN 1 THEN a.TempoOperador / @Quantidade WHEN 2 THEN (CEILING(@Quantidade / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END)) * a.TempoOperador) / @Quantidade END,
		a.TempoPreparacao, a.TempoEspera, a.TempoMovimentacao,
		a.UnidadeTempo, a.OperacaoProducao, a.ConsumoVar, a.SubContratacao, a.ArtigoServico, a.FatorOcupacao  		
	FROM GPR_ArtigoOperacoes a INNER JOIN GPR_CentrosTrabalho b ON a.IDCentroTrabalho = b.IDCentroTrabalho
	WHERE (a.Artigo = @Artigo) AND (a.Alternativa = @Alternativa) 
	ORDER BY a.Operacao

	RETURN 
END
GO
ALTER FUNCTION [dbo].[GPR_UDF_DataFimSugereOperacoes]
(
	@Artigo 		nvarchar(48),
	@Alternativa 	nvarchar(2),
	@Quantidade		float = 1,
	@DataFim 		datetime
)
RETURNS @OPERACOES TABLE
(
	IDOperacao int NULL,
	Operacao smallint NULL,
	IDCentroTrabalho int NULL,
	DataIniPrevista datetime NULL,
	DataFimPrevista datetime NULL,
	Descricao nvarchar(50)	NULL,
	CoeficienteSobreposicao float NULL,
	CustoMaquina money NULL,
	CustoOperador money NULL,
	TempoFixo tinyint NULL,
	TempoPrevisto float NULL,
	TempoUnitario float NULL,
	TempoOperadorPrevisto float NULL,
	TempoOperadorUnitario float NULL,
	TempoMaquinaPrevisto float NULL,
	TempoMaquinaUnitario float NULL,
	TempoPreparacao float NULL,
	TempoEspera float NULL,
	TempoMovimentacao float NULL,
	UnidadeTempo nvarchar(10) NULL,
	OperacaoProducao nvarchar(15) NULL,
	ConsumoVar INT NULL,
	SubContratacao bit NULL,  
	ArtigoServico nvarchar(48),
	FatorOcupacao float NULL
)
AS
BEGIN
	INSERT INTO @OPERACOES (IDOperacao, Operacao, IDCentroTrabalho, DataIniPrevista, DataFimPrevista, Descricao, CoeficienteSobreposicao, CustoMaquina, CustoOperador, TempoFixo, TempoPrevisto, TempoUnitario, TempoMaquinaPrevisto, TempoMaquinaUnitario, TempoOperadorPrevisto, TempoOperadorUnitario, TempoPreparacao, TempoEspera, TempoMovimentacao, UnidadeTempo, OperacaoProducao, ConsumoVar, SubContratacao, ArtigoServico, FatorOcupacao)	
	SELECT 
		a.IDOperacao, 
		a.Operacao, 		
		a.IDCentroTrabalho,
		@DataFim,
		@DataFim, 
		a.Descricao,
		ISNULL(a.CoeficienteSobreposicao, 0) AS CoeficienteSobreposicao, 
		CASE b.CustoHoraMaquinaRevisto WHEN 0 THEN b.CustoHoraMaquinaCalculado ELSE b.CustoHoraMaquinaRevisto END, 
		CASE b.CustoHoraOperadorRevisto WHEN 0 THEN b.CustoHoraOperadorCalculado ELSE b.CustoHoraOperadorRevisto END,
		a.TempoFixo, 
		Tempo = CASE a.TempoFixo WHEN 0 THEN (a.TempoOperacao / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END) * @Quantidade) + a.TempoPreparacao  + a.TempoEspera  + a.TempoMovimentacao WHEN 1 THEN a.TempoOperacao + a.TempoPreparacao  + a.TempoEspera  + a.TempoMovimentacao WHEN 2 THEN (CEILING(@Quantidade / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END)) * a.TempoOperacao) + a.TempoPreparacao  + a.TempoEspera  + a.TempoMovimentacao END,
		TempoUn = CASE a.TempoFixo WHEN 0 THEN ((a.TempoOperacao / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END) * @Quantidade) + a.TempoPreparacao  + a.TempoEspera  + a.TempoMovimentacao) / @Quantidade WHEN 1 THEN (a.TempoOperacao + a.TempoPreparacao  + a.TempoEspera  + a.TempoMovimentacao) / @Quantidade WHEN 2 THEN ((CEILING(@Quantidade / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END)) * a.TempoOperacao) + a.TempoPreparacao  + a.TempoEspera  + a.TempoMovimentacao) / @Quantidade END,
		TempoMaquina = CASE a.TempoFixo WHEN 0 THEN (a.TempoMaquina / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END) * @Quantidade) WHEN 1 THEN a.TempoMaquina WHEN 2 THEN (CEILING(@Quantidade / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END)) * a.TempoMaquina) END,
		TempoMaquinaUn = CASE a.TempoFixo WHEN 0 THEN (a.TempoMaquina / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END) * @Quantidade) / @Quantidade WHEN 1 THEN a.TempoMaquina / @Quantidade WHEN 2 THEN (CEILING(@Quantidade / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END)) * a.TempoMaquina) / @Quantidade END,
		TempoHomem = CASE a.TempoFixo WHEN 0 THEN (a.TempoOperador / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END) * @Quantidade) WHEN 1 THEN a.TempoOperador WHEN 2 THEN (CEILING(@Quantidade / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END)) * a.TempoOperador) END,
		TempoHomemUn = CASE a.TempoFixo WHEN 0 THEN (a.TempoOperador / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END) * @Quantidade) / @Quantidade WHEN 1 THEN a.TempoOperador / @Quantidade WHEN 2 THEN (CEILING(@Quantidade / (CASE WHEN a.TempoOperacaoPor > 0 THEN a.TempoOperacaoPor ELSE 1 END)) * a.TempoOperador) / @Quantidade END,
		a.TempoPreparacao, a.TempoEspera, a.TempoMovimentacao,
		a.UnidadeTempo, a.OperacaoProducao, a.ConsumoVar, a.SubContratacao, a.ArtigoServico, a.FatorOcupacao
	FROM GPR_ArtigoOperacoes a INNER JOIN GPR_CentrosTrabalho b ON a.IDCentroTrabalho = b.IDCentroTrabalho 
	WHERE (a.Artigo = @Artigo) AND (a.Alternativa = @Alternativa) 
	ORDER BY a.Operacao desc

	RETURN 
END
GO
ALTER FUNCTION [dbo].[GPR_UDF_DaDisponibilidadeCapacidadeCentroTrabalho](@CalendarioTrabalho NVARCHAR(5), @Calendario NVARCHAR(5), @Modulo NVARCHAR(3) = NULL, @SubModulo NVARCHAR(3) = NULL, @Entidade NVARCHAR(50) = NULL, @DataInicio SMALLDATETIME, @DataFim SMALLDATETIME)
	RETURNS @TabelaCapacidade TABLE (DataHoraInicio DATETIME, DataHoraFim DATETIME, Duracao INT, FatorCapacidade REAL)
AS
BEGIN
		
	DECLARE @Ponto DATETIME
	DECLARE @FatorCapacidade REAL
	DECLARE @Tipo INT
	DECLARE @Nivel INT

	DECLARE @TabelaPontos TABLE (DataHora SMALLDATETIME, FatorCapacidade REAL, Tipo INT, Nivel INT)	
	
	DECLARE @PeriodoInicio DATETIME
	DECLARE @DataHoraInicio SMALLDATETIME
	DECLARE @DataHoraFim SMALLDATETIME
	
	DECLARE @FatorAtual REAL
	DECLARE @FatorExcecao REAL
	DECLARE @FatorBase REAL	
	
	-- PREENCHER FATOR DE CAPACIDADE DO CENTRO DE TRABALHO.
	SET @FatorBase = (SELECT FatorCapacidade FROM GPR_CentrosTrabalho WHERE CentroTrabalho = @Entidade)
	
	DECLARE XCURSOR CURSOR LOCAL FORWARD_ONLY FOR
	-- PERÍODOS DE DISPONIBILIDADE DO CENTRO DE TRABALHO.
	SELECT DataHoraInicio, DataHoraFim, @FatorBase AS FatorCapacidade, 0 AS Nivel 
	FROM BAS_UDF_DaDisponibilidadeCalendarioTrabalho(@CalendarioTrabalho,@Calendario,@Modulo,@SubModulo,@Entidade,@DataInicio,@DataFim)

	UNION ALL

	-- PERÍODOS DE EXCEPÇÃO DE CAPACIDADE DO CENTRO DE TRABALHO.
	SELECT GEC.Inicio AS DataHoraInicio, GEC.Fim AS DataHoraFim, GEC.FatorCapacidade, 1 AS Nivel
	FROM GPR_ExcecoesCapacidade GEC 
		   INNER JOIN GPR_CentrosTrabalho GCT ON GEC.IDCentroTrabalho = GCT.IDCentroTrabalho
	WHERE GCT.CentroTrabalho = @Entidade
		   AND CAST(FLOOR(CAST(GEC.Inicio AS REAL)) AS DATETIME) <= CAST(FLOOR(CAST(@DataFim AS REAL)) AS DATETIME) 
		   AND CAST(FLOOR(CAST(GEC.Fim AS REAL)) AS DATETIME) >= CAST(FLOOR(CAST(@DataInicio AS REAL)) AS DATETIME)
		   AND GEC.FatorCapacidade <> @FatorBase
	
	-- PREENCHER TABELA DE PONTOS.
	OPEN XCURSOR
	FETCH NEXT FROM XCURSOR INTO @DataHoraInicio, @DataHoraFim, @FatorCapacidade, @Nivel

	WHILE (@@FETCH_STATUS = 0)
	BEGIN
	
		INSERT INTO @TabelaPontos SELECT @DataHoraInicio, @FatorCapacidade, 0, @Nivel
		INSERT INTO @TabelaPontos SELECT @DataHoraFim, @FatorCapacidade, 1, @Nivel
	
		FETCH NEXT FROM XCURSOR INTO @DataHoraInicio, @DataHoraFim, @FatorCapacidade, @Nivel
	END

	CLOSE XCURSOR
	DEALLOCATE XCURSOR
	
	-- CONVERTER TABELA DE PONTOS EM TABELA DE PERÍODOS.
	DECLARE XCURSOR CURSOR LOCAL FORWARD_ONLY FOR
	SELECT Nivel, Tipo, DataHora, FatorCapacidade 
	FROM @TabelaPontos 
	ORDER BY DataHora, Nivel DESC, Tipo DESC 

	OPEN XCURSOR
	FETCH NEXT FROM XCURSOR INTO @Nivel, @Tipo, @Ponto, @FatorCapacidade

	DECLARE @CONTADOR TABLE (NIVEL INT, CONTADOR INT)
	
	INSERT INTO @CONTADOR  
	SELECT 0,0 UNION ALL SELECT 1,0 

	WHILE (@@FETCH_STATUS = 0)
	BEGIN
			
			IF (@Tipo = 0) /* INICIO */
			BEGIN
				
				UPDATE @CONTADOR SET CONTADOR = CONTADOR + 1 WHERE NIVEL = @Nivel

				IF (@Nivel = 0) /* APENAS CRIA NOVOS PERÍODOS QUANDO É UM PERÍODO DE TRABALHO */
				BEGIN
					
					SET @FatorAtual = @FatorCapacidade
					
					/* SE EXISTE UMA EXCEÇÃO DE CAPACIDADE ABERTA ATUALIZA O FATOR DE CAPACIDADE */
					IF ((SELECT TOP 1 CONTADOR FROM @CONTADOR WHERE NIVEL = 1) > 0) 
					BEGIN
						SET @FatorAtual = @FatorExcecao
					END

					IF (@PeriodoInicio IS NULL)
					BEGIN
						SET @PeriodoInicio = @Ponto
					END

				END
				ELSE BEGIN /* SE É UMA EXCEÇÃO FECHA PERÍODO ANTERIOR (SE EXISTIR ALGUM ABERTO) */

					/* TEM PERIODO INICIADO ? */
					IF (@PeriodoInicio IS NOT NULL) 
					BEGIN
						
						INSERT INTO @TabelaCapacidade 
						SELECT @PeriodoInicio, @Ponto, DATEDIFF(MI,@PeriodoInicio,@Ponto), @FatorAtual WHERE @Ponto > @PeriodoInicio

						SET @PeriodoInicio = NULL
					
					END
					
					/* SE EXISTE UM PERÍODO DE TRABALHO ABERTO INICIA NOVO PERÍODO */
					IF (((SELECT TOP 1 CONTADOR FROM @CONTADOR WHERE NIVEL = 0) > 0) AND (@PeriodoInicio IS NULL))
					BEGIN
						SET @PeriodoInicio = @Ponto
						SET @FatorAtual = @FatorCapacidade
					END
					
					SET @FatorExcecao = @FatorCapacidade

				END
			
			END
			ELSE BEGIN /* FIM */
				
				UPDATE @CONTADOR SET CONTADOR = CONTADOR - 1 WHERE NIVEL = @Nivel

				IF (NOT @PeriodoInicio IS NULL)
				BEGIN
				
					/* SE EXISTE UMA EXCEÇÃO DE CAPACIDADE ABERTA ATUALIZA O FATOR DE CAPACIDADE */
					IF ((SELECT TOP 1 CONTADOR FROM @CONTADOR WHERE NIVEL = 1) > 0)
					BEGIN
						SET @FatorAtual = @FatorExcecao
					END

					INSERT INTO @TabelaCapacidade
					SELECT @PeriodoInicio, @Ponto, DATEDIFF(MI,@PeriodoInicio,@Ponto), @FatorAtual WHERE @Ponto > @PeriodoInicio

					SET @PeriodoInicio = NULL
					
				END

				/* SE EXISTE UM PERÍODO DE TRABALHO ABERTO INICIA NOVO PERÍODO */
				IF (((SELECT TOP 1 CONTADOR FROM @CONTADOR WHERE NIVEL = 0) > 0) AND (@PeriodoInicio IS NULL))
				BEGIN
					SET @PeriodoInicio = @Ponto
					SET @FatorAtual = @FatorBase
				END
			
			END
		
		FETCH NEXT FROM XCURSOR INTO @Nivel, @Tipo, @Ponto, @FatorCapacidade
		
	END
	
	RETURN 

END
GO
ALTER FUNCTION [dbo].[GCP_UTIL_Lista2Tabela](@Lista TEXT,@Delimitador CHAR(1))
RETURNS @Tabela TABLE(Campo VARCHAR(40))
AS
---------------------------------------------------------------------
-- DESCRIÇÃO: Converte uma lista de chaves numa tabela.
-- LIMITAÇÕES: Cada cahave não pode ultrapassar 40 caracteres.
-- EXEMPLO: SELECT * FROM GCP_UTIL_Lista2Tabela( '1,2,3', ',')
---------------------------------------------------------------------
BEGIN

DECLARE
	@Buffer			VARCHAR(8000),
	@ListaBuffer	VARCHAR(8000),
	@Pos			SMALLINT,
	@OldPos			SMALLINT

	-- validação de delimitador
	IF @Delimitador IS NULL
		RETURN
	ELSE IF @Delimitador=''
		RETURN -- este delimitador não é aceite

	SELECT 	@OldPos=1,
		@Buffer='',
		@Pos=CHARINDEX(@Delimitador, @Lista, @OldPos)

	WHILE @Pos >= 1 
	BEGIN
		SELECT	@Buffer=SUBSTRING(@Lista, @OldPos, @Pos-@OldPos)
		INSERT 	@Tabela SELECT @Buffer
		SELECT 	@OldPos=@Pos+1,
			@Pos=CHARINDEX(@Delimitador, @Lista, @OldPos)
	END

	SELECT	@Buffer=SUBSTRING(@Lista, @OldPos, 8000)
	
	IF LEN(@Buffer) > 40
		BEGIN
		SET @ListaBuffer = @Buffer
		
		SELECT 	@OldPos=1,
			@Buffer='',
			@Pos=CHARINDEX(@Delimitador, @ListaBuffer, @OldPos)

		WHILE @Pos >= 1 
		BEGIN
			SELECT	@Buffer=SUBSTRING(@ListaBuffer, @OldPos, @Pos-@OldPos)
			INSERT 	@Tabela SELECT @Buffer
			SELECT 	@OldPos=@Pos+1,
				@Pos=CHARINDEX(@Delimitador, @ListaBuffer, @OldPos)
		END
		
		SELECT	@Buffer=SUBSTRING(@ListaBuffer, @OldPos, 8000)
	END
	
	INSERT 	@Tabela
	SELECT	@Buffer
	
	RETURN
END
GO
-- @Operacao	: ID da Operacao a que se quer ver o log
-- @DataInicial	: Data inicial a partir do qual serão listados os movimentos
-- @DataFinal	: Data final até à qual serão listados os movimentos
ALTER FUNCTION [dbo].[FN_GAB_EXE_OPERACOES_LOTE]
	(
			@Operac				NVARCHAR(10)
		,	@DataInicial		DATETIME
		,	@DataFinal			DATETIME
	)
RETURNS @TempLogOpLote TABLE
	(
			Operacao			NVARCHAR(10)
		,	Descricao			NVARCHAR(100)
		,	Aplicacao			NVARCHAR(10)
		,	Funcionario			NVARCHAR(30)
		,	DataInicioExecucao	DATETIME
		,	DataFimExecucao		DATETIME
		,	Relatorio			XML
	)
AS
BEGIN

	DECLARE @str		XML
	DECLARE @delimiter	NVARCHAR(10)
	DECLARE @Op			NVARCHAR(10)
	DECLARE @Desc		NVARCHAR(100)
	DECLARE @Apl		NVARCHAR(10)
	DECLARE @Func		NVARCHAR(30)

	INSERT INTO	@TempLogOpLote 
		(
				Operacao, Descricao, Aplicacao, Funcionario, DataInicioExecucao, DataFimExecucao, Relatorio
		)
	SELECT		
				O.Operacao, O.Descricao, O.Aplicacao, L.Funcionario, L.DataInicioExecucao, L.DataFimExecucao,
				CONVERT(XML, L.Relatorio) AS Relatorio
	FROM		
				LogOperacaoLote	L WITH (NOLOCK)
	INNER JOIN	OperacoesLote	O WITH (NOLOCK)	ON	O.Operacao = L.Operacao
	WHERE		
				L.Operacao = @Operac
		AND		L.DataInicioExecucao BETWEEN @DataInicial AND @DataFinal
	
	SELECT	@str = Relatorio, @Op = Operacao, @Desc = Descricao, @Apl = Aplicacao, @Func = Funcionario
	FROM	@TempLogOpLote

	-- CLEAN ALL LINES OF THE TABLE
	DELETE FROM @TempLogOpLote

	WHILE CHARINDEX(CHAR(10), CAST(@str AS NVARCHAR(MAX)), 1) > 0
	BEGIN 

		DECLARE @nextString		NVARCHAR(MAX)
		DECLARE @pos			BIGINT
		DECLARE @lenOriginal	BIGINT

		SET @delimiter		= CHAR(10)
		SET @nextString		= ''
		SET @str			= CAST(@str AS NVARCHAR(MAX)) + @delimiter

		SET @pos			= 1
		SET @lenOriginal	= LEN(CAST(@str AS NVARCHAR(MAX)))

		WHILE (@pos <= @lenOriginal)
		BEGIN
			
			SET @nextString = SUBSTRING(CAST(@str AS NVARCHAR(MAX)), 1, 65500)

			INSERT INTO @TempLogOpLote
				(
					Operacao, Descricao, Aplicacao, Funcionario, DataInicioExecucao, DataFimExecucao, Relatorio
				) 
			VALUES
				(
					'', '', '', '', '', '', RTRIM(@nextString)
				)

			SET @str = SUBSTRING(CAST(@str AS NVARCHAR(MAX)), LEN(@nextString), LEN(CAST(@str AS NVARCHAR(MAX))))
			SET @pos = @pos + 65500

		END

	END 

	-- UPDATE TABLE WITH THE REMAINING VALUES (ALL ROWS THE SAME)
	UPDATE @TempLogOpLote
	SET
			Operacao			= @Operac
		,	Descricao			= @Desc
		,	Aplicacao			= @Apl
		,	Funcionario			= @Func
		,	DataInicioExecucao	= @DataInicial
		,	DataFimExecucao		= @DataFinal

	RETURN

END
GO
--


-- Recebe o identificador de uma obra, uma data de referência e um identificador do mapa
-- Devolve uma tabela com os dados necessários para preencher o mapa Relatório Mensal de Produção
ALTER FUNCTION [dbo].[FN_COP_PRODUCAOMENSAL] (@ObraID AS UNIQUEIDENTIFIER, @DATE AS DATETIME, @ID AS UNIQUEIDENTIFIER)
RETURNS @TabelaDeValores TABLE
(
	[Guid]				uniqueidentifier	NOT NULL,
	DataCriacao			DATETIME			NOT NULL,
	TIPO				CHAR(1)			NULL,
    ANO                 INT				NULL,
    MES                 INT				NULL,
    NUMMES				INT				NULL,
	OCodigo				VARCHAR(40)		NULL,
    ODescricao			VARCHAR(512)	NULL,
    ODataConsignacao	DATETIME		NULL,
    ODataConclusao		DATETIME		NULL,
    ONumMesConclusao	INT				NULL,
    OValorAdjudicado	MONEY			NULL,
    OValorOrcamento		MONEY			NULL,
    NumMesReferencia	INT				NULL,
    PPNumeroMes			INT				NULL,
    PPValor				MONEY			NULL,
    PPTotValor			MONEY			NULL,
    CFNumeroMes			INT				NULL,
    CFValor				MONEY			NULL,
    CFTotValor			MONEY			NULL,
    Apresentados		MONEY			NULL,
    Aprovados			MONEY			NULL,
    Produzidos			MONEY			NULL,
    Facturados			MONEY			NULL,
    TMApresentados		MONEY			NULL,
    TMAprovados			MONEY			NULL,
    TMProduzidos		MONEY			NULL,
    TMFacturados		MONEY			NULL,
    EApresentados		MONEY			NULL,
    EAprovados			MONEY			NULL,
    EProduzidos			MONEY			NULL,
    EFacturados			MONEY			NULL,
    RevPrecos			MONEY			NULL,
    CSubempAut			MONEY			NULL,
    CSubempNAut			MONEY			NULL,
    CEquipamentos		MONEY			NULL,
    CPessoal			MONEY			NULL,
    CManuais			MONEY			NULL,
    CFornecimentos		MONEY			NULL
)
      WITH EXECUTE AS CALLER
AS
BEGIN
	-- Tipos:
	-- O: Cabeçalho da Obra
	-- C: Cronograma Financeiro
	-- G: Plano de Pagamentos
	-- T: Trabalhos Contratuais e Trabalhos a mais/menos
	-- E: Erros e Omissões
	-- R: Revisão de Preços
	-- S: Subempreitadas
	-- Q: Equipamentos
	-- P: Pessoal
	-- M: Custos Manuais
	-- F: Fornecimentos
	
	-- Tabela com os todos os meses da obra e valor para efectuar cálculos
	DECLARE @TabelaDeMeses AS TABLE
	(
		Ano			INT		NULL,
		Mes			INT		NULL,
		NumMes		INT		NULL,
		Valor		MONEY	NULL
	)
	
	-- Tabela para efectuar cálculos intermédios
	DECLARE @TabelaTemp1 TABLE
	(
		Ano			INT		NULL,
		Mes			INT		NULL,
		NumMes		INT		NULL
	)
	
	-- Tabela para efectuar cálculos intermédios
	DECLARE @TabelaTemp2 TABLE
	(
		Ano			INT		NULL,
		Mes			INT		NULL,
		Valor		MONEY	NULL
	)

	DECLARE @DataConsignacao AS DATETIME
	DECLARE @PrazoExecucao AS INTEGER
	
	SET @DataConsignacao = (SELECT DataConsignacao FROM COP_Obras WHERE ID = @ObraID)
	SET @PrazoExecucao = (SELECT PrazoExecucao FROM COP_Obras WHERE ID = @ObraID)
	
	-- Enumeração dos meses da obra
	INSERT INTO @TabelaTemp1(Ano, Mes, NumMes) 
			SELECT * FROM FN_COP_EnumeraMeses(@DataConsignacao,@PrazoExecucao)
			
			
	--> RESUMO: CUSTOS
	
	-- Obter valores do cronograma financeiro do reorçamento
	INSERT INTO @TabelaTemp2(Ano, Mes, Valor)
		SELECT 
			YEAR(CF.CurrentDate) AS ANO, 
			MONTH(CF.CurrentDate) AS MES,
			CF.Cost AS Valor			
		FROM Orcamentos_Orcamento ORC
			INNER JOIN Diagramas_CronoFinanceiro CF ON CF.OrcamentoId = ORC.OrcId
		WHERE ORC.ObraID = @ObraID AND ORC.OrcPrincipal = 1 AND CF.ActivityId = -1 AND CF.ModuleId = 2

	-- Actualização da tabela de meses (meses da obra e valor do cronograma financeiro)
	INSERT INTO @TabelaDeMeses(Ano, Mes, NumMes, Valor)
		SELECT T1.Ano, T1.Mes, T1.NumMes, ISNULL(T2.Valor,0)
		FROM @TabelaTemp1 T1
		LEFT JOIN @TabelaTemp2 T2 ON T1.Ano = T2.Ano AND T1.Mes = T2.Mes 

	-- Actualização da tabela de valores 
	INSERT INTO @TabelaDeValores ([Guid], DataCriacao, TIPO, ANO, MES, CFNumeroMes, CFValor, OValorOrcamento)
	SELECT
		@ID,
		GetDate(),
		'C' AS TIPO,
		TM.ANO AS ANO,
		TM.MES AS MES,
		TM.NUMMES AS CFNumeroMes,
		TM.Valor AS CFValor,
		(SELECT ORC.TotExec AS OValorOrcamento FROM Orcamentos_Orcamento ORC WHERE ORC.ObraID = @ObraID AND ORC.OrcPrincipal = 1) AS OValorOrcamento
	FROM 		
		@TabelaDeMeses TM
	
		
	--> RESUMO: PROVEITOS
	
	DELETE FROM @TabelaDeMeses
	DELETE FROM @TabelaTemp2
	
	-- Enumeração dos meses da obra provenientes do plano de pagamentos	
	INSERT INTO @TabelaTemp2(Ano, Mes, Valor)
	SELECT 
		YEAR(RPM.Mes) AS Ano,
		MONTH(RPM.Mes) AS Mes,
		RPM.Valor AS Valor
	FROM COP_RPlanoPag RP
		INNER JOIN COP_RPlanoPagMeses RPM ON RPM.RPlanoPagID = RP.ID
	WHERE RP.ObraID = @ObraID
	
	-- Actualização da tabela de meses (meses da obra e valor do plano de pagamentos)
	INSERT INTO @TabelaDeMeses(Ano, Mes, NumMes, Valor)
		SELECT T1.Ano, T1.Mes, T1.NumMes, ISNULL(T2.Valor,0)
		FROM @TabelaTemp1 T1
		LEFT JOIN @TabelaTemp2 T2 ON T1.Ano = T2.Ano AND T1.Mes = T2.Mes 
	
		
	-- Actualização da tabela de valores
	INSERT INTO @TabelaDeValores ([GUID], DataCriacao, TIPO, ANO, MES, PPNumeroMes, PPValor, OValorAdjudicado)
	SELECT 
		@ID,
		GetDate(),
		'G' AS TIPO,	
		TM.ANO AS ANO,
		TM.MES AS MES,
		TM.NUMMES AS CFNumeroMes,
		TM.Valor AS CFValor,
		(SELECT OB.ValorAdjudicacao FROM COP_Obras OB WHERE OB.ID = @ObraID)
	FROM 		
		@TabelaDeMeses TM
	
	--> RESUMO: OBRA
	INSERT INTO @TabelaDeValores ([GUID], DataCriacao, TIPO, ANO, MES, OCodigo, ODescricao, ODataConsignacao, ODataConclusao, ONumMesConclusao, OValorAdjudicado, OValorOrcamento, NumMesReferencia)
	SELECT 
		@ID,
		GetDate(),
		'O' AS TIPO,
		YEAR(@DATE) AS ANO,
		MONTH(@DATE) AS MES,
		OB.Codigo AS OCodigo, 
		OB.Descricao AS ODescricao,
		OB.DataConsignacao AS ODataConsignacao,
		OB.DataConclusaoPrevista AS ODataConclusao,
		TM.NumMes AS ONumMesConclusao,
		OB.ValorAdjudicacao AS OValorAdjudicado,
		ORC.TotExec AS OValorOrcamento,
		(SELECT	TM.NumMes AS NumMesReferencia FROM @TabelaDeMeses TM WHERE TM.Ano = YEAR(@DATE) AND TM.Mes = MONTH(@DATE))
	FROM COP_OBRAS OB
		INNER JOIN Orcamentos_Orcamento ORC ON ORC.ObraID = OB.ID AND ORC.OrcPrincipal = 1
		LEFT JOIN @TabelaDeMeses TM ON TM.Ano = YEAR(OB.DataConclusaoPrevista) AND TM.Mes = MONTH(OB.DataConclusaoPrevista)
	WHERE OB.ID = @ObraID AND ORC.OrcPrincipal = 1



	-- DETALHE: Proveitos

	-- Trabalhos Contratuais e Trabalhos a mais/menos
	INSERT INTO @TabelaDeValores ([GUID], DataCriacao, TIPO, ANO, MES, NUMMES, Apresentados, Aprovados, Produzidos, Facturados, TMApresentados, TMAprovados, TMProduzidos, TMFacturados)
	SELECT 
		@ID,
		GetDate(),
		'T' AS TIPO,
        ISNULL(YEAR(A2.Data),NM.Ano) AS Ano, 
        ISNULL(MONTH(A2.Data),NM.Mes) AS Mes,
		NM.NumMes AS NumMes,
        ISNULL(SUM( CASE A2.Estado WHEN 0 THEN A2.AMValor ELSE 0 END),0) AS Apresentados,
        ISNULL(SUM( CASE A2.Estado WHEN 1 THEN CASE WHEN A2.AMCabecDocID IS NULL THEN A2.AMValor ELSE 0 END ELSE 0 END),0) AS Aprovados,
        ISNULL(SUM( A2.AMValorExec),0) AS Produzidos,
        ISNULL(SUM( CASE A2.Estado WHEN 1 THEN CASE WHEN A2.AMCabecDocID IS NULL THEN 0 ELSE A2.AMValor END ELSE 0 END),0) AS Facturados,
        ISNULL(SUM( CASE A2.EstadoTM WHEN 0 THEN A2.TMValor ELSE 0 END - CASE A2.EstadoTMenos WHEN 0 THEN A2.TMenosValor ELSE 0 END	),0) AS TMApresentados,
        ISNULL(SUM( CASE A2.EstadoTM WHEN 1 THEN CASE WHEN A2.TMCabecDocID IS NULL THEN A2.TMValor ELSE 0 END ELSE 0 END - 
					CASE A2.EstadoTMenos WHEN 1 THEN CASE WHEN A2.TMCabecDocID IS NULL THEN A2.TMenosValor ELSE 0 END ELSE 0 END ),0) AS TMAprovados,
        ISNULL(SUM( A2.TMValorExec - A2.TMenosValorExec),0) AS TMProduzidos,
        ISNULL(SUM( CASE A2.EstadoTM WHEN 1 THEN CASE WHEN A2.TMCabecDocID IS NULL THEN 0 ELSE A2.TMValor END ELSE 0 END - 
					CASE A2.EstadoTMenos WHEN 1 THEN CASE WHEN A2.TMCabecDocID IS NULL THEN 0 ELSE A2.TMenosValor END ELSE 0 END ),0) AS TMFacturados
		FROM COP_Obras O1
		INNER JOIN COP_Autos A2 ON A2.ObraID = O1.ID 
		FULL JOIN @TabelaDeMeses NM ON NM.Ano = YEAR(A2.Data) AND NM.Mes = MONTH(A2.Data)
	WHERE (O1.ID = @ObraID OR O1.ObraPaiID = @ObraID OR O1.ID IS NULL) AND (O1.Tipo = 'O' OR O1.Tipo = 'C' OR O1.Tipo IS NULL)
		AND (A2.Data <= @DATE OR A2.Data IS NULL) 
		AND ( (O1.TipoContratoAdicionalID IN (SELECT ID FROM COP_TiposContratoAdicional WHERE ErrosOmissoes=0)) OR O1.TipoContratoAdicionalID IS NULL)
		AND NOT NM.NumMes IS NULL
	GROUP BY NM.Ano, NM.Mes, YEAR(A2.Data), MONTH(A2.Data), NM.NumMes
	ORDER BY NM.Ano DESC, NM.Mes DESC
	
    -- Erros e Omissões
	INSERT INTO @TabelaDeValores ([GUID], DataCriacao, TIPO, ANO, MES, NUMMES, EApresentados, EAprovados, EProduzidos, EFacturados)
	SELECT 
		@ID,
		GetDate(),
		'E' AS TIPO,
        ISNULL(YEAR(A2.Data),NM.Ano) AS Ano, 
        ISNULL(MONTH(A2.Data),NM.Mes) AS Mes,
        NM.NumMes AS NumMes,
        ISNULL(SUM( CASE A2.Estado WHEN 0 THEN A2.AMValor ELSE 0 END ),0) AS EOApresentados,
        ISNULL(SUM( CASE A2.Estado     WHEN 1 THEN CASE WHEN A2.AMCabecDocID IS NULL THEN A2.AMValor ELSE 0 END ELSE 0 END),0) AS EOAprovados,
        ISNULL(SUM( A2.AMValorExec),0) AS EOProduzidos,
        ISNULL(SUM( CASE A2.Estado WHEN 1 THEN CASE WHEN A2.AMCabecDocID IS NULL THEN 0 ELSE A2.AMValor  END ELSE 0 END),0) AS EOFacturados
	FROM COP_Obras O1
		INNER JOIN COP_Obras O2 ON O2.ObraPaiID = O1.ID
		INNER JOIN COP_TiposContratoAdicional TC1 ON TC1.ID = O2.TipoContratoAdicionalID 
		INNER JOIN COP_Autos A2 ON A2.ObraID = O2.ID
		FULL JOIN @TabelaDeMeses NM ON NM.Ano = YEAR(A2.Data) AND NM.Mes = MONTH(A2.Data)
	WHERE (O1.ID = @ObraID OR O1.ID IS NULL) 
		AND (O2.Tipo = 'C' OR O2.Tipo IS NULL) 
		AND (A2.Data <= @DATE OR A2.Data IS NULL) 
		AND (TC1.Tipo = 'EO' OR TC1.Tipo IS NULL)
		AND NOT NM.NumMes IS NULL
	GROUP BY NM.Ano, NM.Mes, YEAR(A2.Data), MONTH(A2.Data), NM.NumMes
	ORDER BY NM.Ano DESC, NM.Mes DESC


	-- Revisão de Preços
	INSERT INTO @TabelaDeValores ([GUID], DataCriacao, TIPO, ANO, MES, NUMMES, RevPrecos)
	SELECT 
		@ID,
		GetDate(),
		'R' AS TIPO,
		ISNULL(YEAR(RP1.Data),NM.Ano) AS Ano, 
        ISNULL(MONTH(RP1.Data),NM.Mes) AS Mes,
        NM.NumMes AS NumMes,
        ISNULL(SUM(RP1.ValorFacturado),0) AS RevPrecos
	FROM COP_Obras O3
		LEFT JOIN COP_RevisaoFacturas RP1 ON RP1.ObraID = O3.ID
		FULL JOIN @TabelaDeMeses NM ON NM.Ano = YEAR(RP1.Data) AND NM.Mes = MONTH(RP1.Data)
	WHERE (O3.ID = @ObraID OR O3.ID IS NULL) AND (RP1.Data <= @DATE OR RP1.Data IS NULL) AND NOT NM.NumMes IS NULL
	GROUP BY NM.Ano, NM.Mes, NM.NumMes, YEAR(RP1.Data), MONTH(RP1.Data)
	ORDER BY NM.Ano DESC, NM.Mes DESC
    
      
	-- DETALHE: Custos
      
    -- Subempreitadas
    INSERT INTO @TabelaDeValores ([GUID], DataCriacao, TIPO, ANO, MES, NUMMES, CSubempAut, CSubempNAut)
    SELECT 
		@ID,
		GetDate(),
		'S' AS TIPO,
		ISNULL(YEAR(A1.Data),NM.Ano) AS Ano,
		ISNULL(MONTH(A1.Data),NM.Mes) AS Mes, 
		NM.NumMes AS NumMes,
		ISNULL(SUM(CASE A1.Estado WHEN 1 THEN A1.AMValor ELSE 0 END),0) AS AUTSubempreitadas,
		ISNULL(SUM(CASE A1.Estado WHEN 0 THEN A1.AMValor ELSE 0 END),0) AS NAUTSubempreitadas
	FROM COP_Obras O1
		INNER JOIN COP_Obras O2 ON O2.ObraPaiID = O1.ID
		INNER JOIN COP_Autos A1	ON A1.ObraID = O2.ID
		FULL JOIN @TabelaDeMeses NM ON NM.Ano = YEAR(A1.Data) AND NM.Mes = MONTH(A1.Data)
	WHERE (O1.ID = @ObraID  OR O1.ID IS NULL)
		AND (O2.Tipo = 'S' OR O2.Tipo IS NULL)
		AND (A1.Data <= @DATE OR A1.Data IS NULL)
		AND NOT NM.NumMes IS NULL
	GROUP BY NM.Ano, NM.Mes, NM.NumMes, YEAR(A1.Data), MONTH(A1.Data)
	ORDER BY NM.Ano DESC, NM.NumMes DESC
	
	-- Equipamentos	
	INSERT INTO @TabelaDeValores ([GUID], DataCriacao, TIPO, ANO, MES, NUMMES, CEquipamentos)
	SELECT
		@ID,
		GetDate(),
		'Q' AS TIPO,
		ISNULL(YEAR(C1.Data),NM.Ano) AS Ano, 
		ISNULL(MONTH(C1.Data),NM.Mes) AS Mes, 
		NM.NumMes AS NumMes,
		(CASE C1.TipoRecurso
			WHEN 2 THEN	ISNULL(SUM(C1.Quantidade * PrecoUnit),0) 
			ELSE 0
		END) AS CEquipamentos
	FROM COP_MovimentosCusto C1
		FULL JOIN @TabelaDeMeses NM ON NM.Ano = YEAR(C1.Data) AND NM.Mes = MONTH(C1.Data)
	WHERE (C1.ObraID = @ObraID OR C1.ObraID IS NULL)
		AND (C1.Data  <= @DATE OR C1.Data IS NULL)
		AND (C1.TipoRecurso = 2 OR C1.TipoRecurso IS NULL)
		AND NOT NM.NumMes IS NULL
	GROUP BY C1.TipoRecurso, YEAR(C1.Data), MONTH(C1.Data), NM.Ano, NM.Mes, NM.NumMes
	ORDER BY NM.NumMes ASC

	-- Pessoal
	INSERT INTO @TabelaDeValores ([GUID], DataCriacao, TIPO, ANO, MES, NUMMES, CPessoal)
	SELECT
		@ID,
		GetDate(),
		'P' AS TIPO,
		ISNULL(YEAR(C1.Data),NM.Ano) AS Ano, 
		ISNULL(MONTH(C1.Data),NM.Mes) AS Mes, 
		NM.NumMes AS NumMes,
		(CASE C1.TipoRecurso
			WHEN 1 THEN	ISNULL(SUM(C1.Quantidade * PrecoUnit),0) 
			ELSE 0
		END) AS CPessoal
	FROM COP_MovimentosCusto C1
		FULL JOIN @TabelaDeMeses NM ON NM.Ano = YEAR(C1.Data) AND NM.Mes = MONTH(C1.Data)
	WHERE (C1.ObraID = @ObraID OR C1.ObraID IS NULL) 
		AND (C1.Data  <= @DATE OR C1.Data IS NULL)
		AND (C1.TipoRecurso = 2 OR C1.TipoRecurso = 1 OR C1.TipoRecurso IS NULL)
		AND NOT NM.NumMes IS NULL
	GROUP BY C1.TipoRecurso, YEAR(C1.Data), MONTH(C1.Data), NM.NumMes, NM.Ano, NM.Mes
	ORDER BY NM.NumMes ASC

	-- Custos Manuais
	INSERT INTO @TabelaDeValores ([GUID], DataCriacao, TIPO, ANO, MES, NUMMES, CManuais)
	SELECT 
		@ID,
		GetDate(),
		'M' AS TIPO,
		ISNULL(YEAR(C.Data),NM.Ano) AS Ano, 
		ISNULL(MONTH(C.Data),NM.Mes) AS Mes, 
		NM.NumMes AS NumMes,
		ISNULL(SUM(C.Quantidade * C.PrecoUnit),0) AS CManuais
	FROM COP_Custos C
		INNER JOIN COP_Obras O ON C.ObraID = O.ID 
		LEFT OUTER JOIN Geral_Classe ON C.ClasseID = Geral_Classe.ClasseId 
		LEFT OUTER JOIN Orcamentos_Item OI ON C.ItemId = OI.ItemId 
		FULL JOIN @TabelaDeMeses NM ON NM.Ano = YEAR(C.Data) AND NM.Mes = MONTH(C.Data)
	WHERE (O.ID=@ObraID OR O.ObraPaiID=@ObraID OR (O.ID IS NULL AND O.ObraPaiID IS NULL))
		AND (C.Data  <= @DATE OR C.Data IS NULL)
		AND (O.Tipo <> 'S' OR O.Tipo IS NULL)
		AND NOT NM.NumMes IS NULL
	GROUP BY YEAR(C.Data), MONTH(C.Data), NM.NumMes, NM.Ano, NM.Mes
	ORDER BY YEAR(C.Data) DESC, MONTH(C.Data) DESC	
	
	-- Fornecimentos
	INSERT INTO @TabelaDeValores ([GUID], DataCriacao, TIPO, ANO, MES, NUMMES, CFornecimentos)
	SELECT
		@ID,
		GetDate(),
		'F' AS TIPO,
		ISNULL(YEAR(C1.Data),NM.Ano) AS Ano, 
		ISNULL(MONTH(C1.Data),NM.Mes) AS Mes, 
		NM.NumMes AS NumMes,
		ISNULL(SUM(C1.Quantidade * PrecoUnit),0) AS CFornecimentos
	FROM COP_MovimentosCusto C1
		INNER JOIN COP_Obras O ON C1.ObraID = O.ID 
		FULL JOIN @TabelaDeMeses NM ON NM.Ano = YEAR(C1.Data) AND NM.Mes = MONTH(C1.Data)
	WHERE (C1.ObraID = @ObraID OR C1.ObraID IS NULL)
		AND (C1.Data  <= @DATE OR C1.Data IS NULL)
		AND (C1.Origem IN ('C','V','M') OR C1.Origem IS NULL)--Compras,Vendas,Contas Correntes
		AND (O.Tipo <> 'S' OR O.Tipo IS NULL)
		AND NOT NM.NumMes IS NULL
	GROUP BY C1.TipoRecurso, YEAR(C1.Data), MONTH(C1.Data), NM.NumMes, NM.Ano, NM.Mes
	ORDER BY YEAR(C1.Data) DESC, MONTH(C1.Data) DESC
	
	
	-- Actualização de totais em Custos
	DELETE FROM @TabelaTemp2
	
	INSERT INTO @TabelaTemp2
	SELECT ANO AS Ano, 
		MES AS Mes, 
		SUM(ISNULL(CSubempAut,0)+ISNULL(CEquipamentos,0)+ISNULL(CPessoal,0)+ISNULL(CManuais,0)+ISNULL(CFornecimentos,0)) AS Valor
	FROM @TabelaDeValores
	WHERE TIPO IN('S','Q','P','M','F')
	GROUP BY ANO, MES

	UPDATE @TabelaDeValores 
		SET CFTotValor = (SELECT tt.Valor FROM @TabelaTemp2 tt WHERE tt.Ano = [@TabelaDeValores].ANO AND tt.Mes = [@TabelaDeValores].MES)
		WHERE TIPO = 'C'
		
	UPDATE @TabelaDeValores 
		SET CFTotValor = 0
		WHERE TIPO = 'C' AND CFTotValor IS NULL
	
	-- Actualização de totais em Proveitos
	DELETE FROM @TabelaTemp2

	INSERT INTO @TabelaTemp2
		SELECT ANO AS Ano, 
			MES AS Mes, 
			SUM(ISNULL(Facturados,0)+ISNULL(TMFacturados,0)) AS Valor
		FROM @TabelaDeValores
		WHERE TIPO IN('T')
		GROUP BY ANO, MES

	UPDATE @TabelaDeValores 
		SET PPTotValor = (SELECT tt.Valor FROM @TabelaTemp2 tt WHERE tt.Ano = [@TabelaDeValores].ANO AND tt.Mes = [@TabelaDeValores].MES)
		WHERE TIPO = 'G'
		
	UPDATE @TabelaDeValores 
		SET PPTotValor = 0
		WHERE TIPO = 'G' AND PPTotValor IS NULL
		RETURN
   
END
GO
--

-- Recebe uma data e um número de dias
-- Acrescenta os dias e devolve uma tabela com todos os meses enumerados desde a data inicial até a final
ALTER FUNCTION [dbo].[FN_COP_EnumeraMeses] (@DataInicial AS DATETIME, @NumDias AS INT)
RETURNS @TabelaDeMeses TABLE
(
    Ano                 INT     NOT NULL,
    Mes                 INT     NOT NULL,
	NumeroMes			INT		NOT	NULL
)
AS
BEGIN
	DECLARE @DataFinal		DATETIME
	DECLARE @Counter		INT
	
	SET @DataFinal = DATEADD(DAY,@NumDias,@DataInicial)
	SET @Counter = 1

	WHILE @DataInicial <= @DataFinal
	BEGIN
		INSERT INTO @TabelaDeMeses(Ano, Mes, NumeroMes)
			SELECT YEAR(@DataInicial), MONTH(@DataInicial), @COUNTER
		
		SET @DataInicial = DATEADD(MONTH,1,@DataInicial)
		SET @COUNTER = @COUNTER + 1
	END
	
	RETURN
END
GO
ALTER FUNCTION [dbo].[Filtradadosnumericos] 
(
	@Entrada NVARCHAR(255)
) 
RETURNS VARCHAR(100) 
AS 
  BEGIN 
      DECLARE @Final NVARCHAR(255) 
      DECLARE @Indice INT, 
              @Tamanho INT, 
              @Aux CHAR 

      SELECT @Indice = 1, 
             @Tamanho = Len(@Entrada) 

      SET @Final = '' 

      WHILE @Indice <= @Tamanho 
        BEGIN 
            SET @Aux=Upper(Substring(@Entrada, @Indice, 1)) 

            IF @Aux IN ('1','2','3','4','5','6','7','8','9','0')
              SET @Final = @Final + @Aux 

            SET @Indice=@Indice + 1 
        END 

      --// show result   
      RETURN @Final 
  END
GO
--------------------------------------------------
-- Quantidades necessárias para as requisições
-- Usada no componente PWC. Atenção às alterações.
--
-- ObraId: Identificador da Obra
-- Data: Data de necessidade dos recursos
--------------------------------------------------
ALTER FUNCTION [dbo].[COP_Pedidos_CalculoNecessidades](@ObraID UNIQUEIDENTIFIER, @DescSubEmpreitadas NVARCHAR(50), @DescContAdicionais NVARCHAR(50), @DescGeral NVARCHAR(50), @Data DATETIME = NULL)
RETURNS @retCalculoNecessidades TABLE 
(
	ID				INT PRIMARY KEY  NOT NULL IDENTITY(1, 1), 
	TipoObra		NVARCHAR(50)	 NOT NULL, 
	ObraID			UNIQUEIDENTIFIER NOT NULL, 
	Necessidade		DECIMAL(30, 10)	 NULL, 
	ObraDesc		NVARCHAR(512)	 NULL,
	Tipo			INT				 NOT NULL,	--Tipo de recurso
	ClasseID		INT				 NULL,
	ClasseDescricao NVARCHAR(75)	 NULL,
	CompID			INT				 NOT NULL,
	Preco			DECIMAL(30, 10)	 NULL,
	CompCodigo		NVARCHAR(48)	 NOT NULL,
	CompDesc		NVARCHAR(100)	 NULL,
	CompDescLonga	NVARCHAR(4000)	 NULL,
	Un				NVARCHAR(5)		 NULL,
	Entidade		NVARCHAR(12)	 NULL,
	EntidadeNome	NVARCHAR(50)	 NULL,
	Data			DATETIME		 NULL,
	EstadoLinha		INT				 NOT NULL,
	Total			DECIMAL(18,3)	 NOT NULL, 
	Pedido			DECIMAL(18,3)	 NOT NULL,
	TipoObraCod		VARCHAR(1)		 NOT NULL
)
AS
BEGIN
	
	DECLARE @TableTemp AS TABLE 
	(
		ItemId			INT				 NOT NULL,
		TipoObra		NVARCHAR(50)	 NOT NULL, 
		ObraID			UNIQUEIDENTIFIER NOT NULL, 
		Necessidade		DECIMAL(30, 10)	 NULL, 
		ObraDesc		NVARCHAR(512)	 NULL,
		Tipo			INT				 NOT NULL,	--Tipo de recurso
		ClasseID		INT				 NULL,
		ClasseDescricao NVARCHAR(75)	 NULL,
		CompID			INT				 NOT NULL,
		Preco			DECIMAL(30, 10)	 NULL,
		CompCodigo		NVARCHAR(48)	 NOT NULL,
		CompDesc		NVARCHAR(100)	 NULL,
		CompDescLonga	NVARCHAR(4000)	 NULL,
		Un				NVARCHAR(5)		 NULL,
		Entidade		NVARCHAR(12)	 NULL,
		EntidadeNome	NVARCHAR(50)	 NULL,
		Data			DATETIME		 NULL,
		EstadoLinha		INT				 NULL,
		Total			DECIMAL(18,3)	 NULL, 
		Pedido			DECIMAL(18,3)	 NULL,
		TipoObraCod		VARCHAR(1)		 NOT NULL
	)
	
	DECLARE @Modo		 INT
	DECLARE @ItemId		 INT
	
	DECLARE @StartDate	 DATETIME
	DECLARE @ItemPai	 INTEGER
	
	DECLARE @DataVenc		DATETIME
	DECLARE @CompId			INT
	DECLARE @CompDesc		NVARCHAR(100)
	DECLARE @CompDescLonga	NVARCHAR(4000)
	DECLARE @ClasseId		INT
	DECLARE @TotalPedido	FLOAT
	DECLARE @Necessidade	FLOAT
	DECLARE @ID				INT
	DECLARE @LastId			INT
	DECLARE @ObraID2		UNIQUEIDENTIFIER
	
	SET @Modo = 2
	
	INSERT INTO @TableTemp(ItemId, TipoObra, ObraID, Necessidade, ObraDesc, Tipo, ClasseID, ClasseDescricao, CompID, Preco, CompCodigo, CompDesc, CompDescLonga, Un, Entidade, EntidadeNome, Data, TipoObraCod)
	SELECT 
		OI.ItemId,  
		CASE CO.tipo WHEN 'S' THEN @DescSubEmpreitadas WHEN 'C' THEN @DescContAdicionais ELSE @DescGeral END, 
		CO.ID,
		OTI.QuantTotal,
		CO.Descricao, 
		PC.Tipo, 
		ISNULL(OI.ClasseId, -1), 
		ISNULL(Geral_Classe.Descricao, (SELECT Geral_Classe.Descricao FROM Geral_Classe WHERE Geral_Classe.ClasseId = -1)), 
		OTI.ComponenteId, 
		OTI.Preco, 
		PC.Codigo,
		OTI.Desig, 
		OTI.DesigLonga, 
		PC.Un,
		F.Fornecedor,
		F.Nome, 
		CO.DataConsignacao,
		CO.Tipo 
		
	FROM COP_Obras AS CO 
	
	-- Recolha dos orçamentos da obra, contratos adicionais e subempreitadas
	INNER JOIN Orcamentos_Orcamento AS OO ON OO.ObraID = CO.ID                                        
										 AND OO.OrcPrincipal = 1 

	-- Recolha dos itens dos orçamentos
	INNER JOIN Orcamentos_Item AS OI ON OO.OrcId = OI.OrcId 

	LEFT JOIN Geral_Classe ON Geral_Classe.ClasseId = OI.ClasseId 

	INNER JOIN Orcamentos_TrabItemOrca AS OTI ON OI.ItemId = OTI.ItemId
	                                         AND OTI.Modo = @Modo 
	                                         -- Exclui os itens já fechados nos autos
											 AND OI.ItemId NOT IN (
																	SELECT COP_AutoItems.ItemID 
																	  FROM COP_AutoItems 
																	 INNER JOIN COP_Autos ON COP_AutoItems.AutoID = COP_Autos.ID 
																	 WHERE COP_AutoItems.Fechado = 1
																	   AND COP_Autos.ObraID = @ObraID
																  )
											 -- Só os recursos, ignora as percentagens
											 AND OTI.TipoValor = 0 
											 -- Excluir os recursos que são usados na ficha de valor manual ou de valores importados
											 AND OTI.ComponenteId NOT IN (
																			SELECT CPO.ObjetoId 
																			  FROM COP_Precos_estrutura CPE 
																			 INNER JOIN COP_Precos_Objetos CPO ON CPO.ID = CPE.ImportId 
																			 WHERE CPE.EstruturaId = (SELECT ISNULL(ORCResIntDirecta,0) FROM COP_Parametros) 
																			    OR CPE.EstruturaId = (SELECT ISNULL(ORCResImport,0) FROM COP_Parametros)
																		  ) 
	
	LEFT JOIN COP_PedidoPrecoItems AS PPI ON PPI.TrabItemOrcaID = OTI.TrabItemOrcaID 
	
	LEFT JOIN LinhasInternos AS LINT ON PPI.LinhaInternoID = LINT.Id 
	
	LEFT JOIN Fornecedores AS F ON LINT.Entidade = F.Fornecedor 
	
	INNER JOIN COP_Precos_Objetos AS PC ON OTI.ComponenteId = PC.ObjetoId 
	
	WHERE PC.TipoValor = 0
      AND (   -- orçamento da obra principal
              CO.ID = @ObraID										
              -- orçamentos dos contratos adicionais
           OR (CO.ObraPaiID = @ObraID AND CO.Tipo = 'C')				
              -- orçamentos de subempreitadas com fornecimento
           OR (CO.ObraPaiID = @ObraID AND CO.IncluiMateriais = 1 AND CO.Tipo = 'S')
          ) 	
                  
	---- Actualizar DataDaNecessidade
	
	DECLARE XCURSOR CURSOR LOCAL FOR
		SELECT ItemId FROM @TableTemp
	
	OPEN XCURSOR
	
	FETCH NEXT FROM XCURSOR INTO @ItemId
	
	WHILE @@FETCH_STATUS = 0
	BEGIN
		
		SET @StartDate = NULL

		SELECT @StartDate = MIN(DC.StartDate) 
		FROM Diagramas_Actividades DA 
		INNER JOIN Diagramas_CronoFinanceiro DC ON DA.ActivityId = DC.ActivityId AND DC.ModuleId = DA.ModuleId AND DA.ModuleId = @Modo AND DC.FilePathInUse = 1
		WHERE DA.ItemId = @ItemId
		
		SELECT @ItemPai = ParentID 
		FROM Orcamentos_Item
		WHERE ItemId = @ItemId
		
		WHILE ((@StartDate IS NULL) AND (@ItemPai IS NOT NULL) AND (@ItemPai > -1)) 
		BEGIN
		
			SELECT @StartDate = MIN(DC.StartDate) 
			FROM Diagramas_Actividades DA 
			INNER JOIN Diagramas_CronoFinanceiro DC ON DA.ActivityId = DC.ActivityId AND DC.ModuleId = DA.ModuleId AND DA.ModuleId = @Modo AND DC.FilePathInUse = 1
			WHERE DA.ItemId = @ItemPai
	
			SELECT @ItemPai = ParentID 
			FROM Orcamentos_Item
			WHERE ItemId = @ItemPai
			
		END
		
		IF (@StartDate IS NOT NULL)
			UPDATE @TableTemp
			SET Data = @StartDate
			WHERE ItemId = @ItemId
		
		FETCH NEXT FROM XCURSOR INTO @ItemId
	
	END
	
	CLOSE XCURSOR
	DEALLOCATE XCURSOR
	
	-- AGRUPAR Por Componente e Data
	
	IF @Data IS NOT NULL AND @Data != ''
	BEGIN
	
		INSERT INTO @retCalculoNecessidades (TipoObra, ObraID, Necessidade, ObraDesc, Tipo, ClasseID, ClasseDescricao, CompID, Preco, CompCodigo, CompDesc, CompDescLonga, Un, Entidade, EntidadeNome, Data, EstadoLinha, Total, Pedido, TipoObraCod)
		
		SELECT	TipoObra, ObraID, Sum(Necessidade), ObraDesc, Tipo, ClasseID, ClasseDescricao, 
				CompID, Preco, CompCodigo, CompDesc, CompDescLonga, Un, Entidade, EntidadeNome, Data, 
				3, 0, 0, TipoObraCod
		FROM @TableTemp
		WHERE Data <= @Data OR Data IS NULL
		GROUP BY TipoObra, ObraID, ObraDesc, Tipo, ClasseID, ClasseDescricao, 
				 CompID, Preco, CompCodigo, CompDesc, CompDescLonga, Un, Entidade, EntidadeNome, Data, TipoObraCod
				 
	END		 
	ELSE
	BEGIN
	
		INSERT INTO @retCalculoNecessidades (TipoObra, ObraID, Necessidade, ObraDesc, Tipo, ClasseID, ClasseDescricao, CompID, Preco, CompCodigo, CompDesc, CompDescLonga, Un, Entidade, EntidadeNome, Data, EstadoLinha, Total, Pedido, TipoObraCod)
		
		SELECT	TipoObra, ObraID, Sum(Necessidade), ObraDesc, Tipo, ClasseID, ClasseDescricao, 
				CompID, Preco, CompCodigo, CompDesc, CompDescLonga, Un, Entidade, EntidadeNome, Data, 
				3, 0, 0, TipoObraCod
		FROM @TableTemp
		GROUP BY TipoObra, ObraID, ObraDesc, Tipo, ClasseID, ClasseDescricao, 
				 CompID, Preco, CompCodigo, CompDesc, CompDescLonga, Un, Entidade, EntidadeNome, Data, TipoObraCod
	
	END

	-- Actualizar valores já pedidos

	DECLARE ZCURSOR CURSOR LOCAL FOR 
		SELECT DataVencimento, CompID as ComponenteID, CompDesc, CompDescLonga, ClasseID, 
			SUM(CONVERT(FLOAT, CASE WHEN QTCOM IS NULL AND FECHADO = 1 THEN 0 ELSE (CASE WHEN QTCOM > PEDIDO THEN QTCOM ELSE PEDIDO END) END)) as Pedido,
			ObraID
		FROM (
				SELECT CP.DataVencimento, CPI.CompID, CPI.CompDesc, CPI.CompDescLonga, CPI.ClasseID, CPI.Pedido, CPI.ObraID,
					(
						SELECT SUM(X.Quantidade) 
						FROM(
							SELECT SUM(ABS(LinhasDoc.Quantidade)) AS Quantidade 
							FROM LinhasDoc
							WHERE LinhasDoc.ModuloOrigemCopia='N' AND LinhasDoc.IdLinhaOrigemCopia = CPI.LinhaInternoID
							UNION ALL
							SELECT SUM(ABS(LinhasCompras.Quantidade)) AS Quantidade 
							FROM LinhasCompras
							WHERE LinhasCompras.ModuloOrigemCopia='N' AND LinhasCompras.IdLinhaOrigemCopia = CPI.LinhaInternoID
							UNION ALL
							SELECT SUM(ABS(LinhasInternos.Quantidade)) AS Quantidade 
							FROM LinhasInternos
							WHERE LinhasInternos.ModuloOrigemCopia='N' AND LinhasInternos.IdLinhaOrigemCopia = CPI.LinhaInternoID
							UNION ALL
							SELECT SUM(ABS(LinhasStk.Quantidade)) AS Quantidade 
							FROM LinhasStk
							WHERE LinhasStk.ModuloOrigemCopia='N' AND LinhasStk.IdLinhaOrigemCopia = CPI.LinhaInternoID 
						) as X 
					) as QTCOM
					, CASE WHEN LI.Estado IN ('F','N') THEN 1 ELSE 0 END as FECHADO 
				FROM COP_PedidoItems CPI
				INNER JOIN COP_Pedidos CP ON CP.ID = CPI.PedidoID	
				INNER JOIN COP_Obras CO ON CO.ID = CP.ObraID			
				LEFT JOIN LinhasInternos LI ON CPI.LinhaInternoID = LI.ID 
				WHERE CO.ID = @ObraID
			) as T 
		GROUP BY DataVencimento, CompID, CompDesc, CompDescLonga, ClasseID, ObraID

	OPEN ZCURSOR

	FETCH NEXT FROM ZCURSOR INTO @DataVenc, @CompId, @CompDesc, @CompDescLonga, @ClasseId, @TotalPedido, @ObraID2
	
	WHILE @@FETCH_STATUS = 0
	BEGIN
		
		SET @LastId = NULL

		DECLARE LCURSOR CURSOR LOCAL FOR 
			SELECT Necessidade - Pedido, ID 
			FROM @retCalculoNecessidades 
			WHERE ObraID = @ObraID2 AND CompID = @CompId AND CompDesc = @CompDesc AND CompDescLonga = @CompDescLonga AND ClasseID = @ClasseId AND Necessidade - Pedido > 0
			ORDER BY Data
		
		OPEN LCURSOR
		
		FETCH NEXT FROM LCURSOR INTO @Necessidade, @ID
		
		WHILE @@FETCH_STATUS = 0 AND @TotalPedido > 0
		BEGIN
			
			IF @TotalPedido > @Necessidade
				UPDATE @retCalculoNecessidades SET Pedido = Pedido + @Necessidade WHERE ID = @ID
			
			ELSE
				UPDATE @retCalculoNecessidades SET Pedido = Pedido + @TotalPedido WHERE ID = @ID
			
			SET @TotalPedido = @TotalPedido - @Necessidade
			SET @LastId = @ID
			
			FETCH NEXT FROM LCURSOR INTO @Necessidade, @ID
		END
		
		IF @TotalPedido > 0
			UPDATE @retCalculoNecessidades SET Pedido = Pedido + @TotalPedido WHERE ID = @LastId
		
		CLOSE LCURSOR
		DEALLOCATE LCURSOR
		
		FETCH NEXT FROM ZCURSOR INTO @DataVenc, @CompId, @CompDesc, @CompDescLonga, @ClasseId, @TotalPedido, @ObraID2
		
	END
	
	CLOSE ZCURSOR
	DEALLOCATE ZCURSOR

	RETURN;

END;
GO
ALTER FUNCTION [dbo].[CBL_Regularizacoes_DaValorRegularizacaoPeriodo]
	(
			@Exercicio			SMALLINT
		,	@Periodo			SMALLINT
		,	@IdDiferimento		UNIQUEIDENTIFIER
		,	@IdMovimento		UNIQUEIDENTIFIER
		,	@MesInicio			SMALLINT
	)
RETURNS DECIMAL(28,8)
AS
BEGIN
	
	DECLARE @Metodo				TINYINT
	DECLARE @ValorRegularizacao	DECIMAL(28,8)

	-- Método de Diferimento
	SET @Metodo = (SELECT Metodo FROM Diferimentos (NOLOCK) WHERE Id = @IdDiferimento)

	-- 1 - Método Linear Mensal
	IF @Metodo = 1
		
		SET @ValorRegularizacao = (SELECT dbo.[CBL_Regularizacoes_DaValorRegularizacao_LinearMensal]( @Exercicio, @Periodo, @IdDiferimento, @IdMovimento, @MesInicio ))

	-- 0 - Método Linear Diário
	ELSE IF @Metodo = 0
		
		SET @ValorRegularizacao	= (SELECT dbo.[CBL_Regularizacoes_DaValorRegularizacao_LinearDiario]( @Exercicio, @Periodo, @IdDiferimento, @IdMovimento, @MesInicio ))
		
	-- Devolve Valor de Regularização
	RETURN ( @ValorRegularizacao )

END
GO
/*
Devolve o valor a regularizar num período para um Movimento segundo o método linear diário
	@Exercicio:		Identificador do Exercício de Regularização
	@Periodo:		Identificador do Período de Regularização
	@IdDiferimento	Identificador de um diferimento
	@IdMovimento:	Identificador de uma linha de um documento contabilístico
	@MesInicio:		Identificador do Mês de Início da Empresa
*/
ALTER FUNCTION [dbo].[CBL_Regularizacoes_DaValorRegularizacao_LinearDiario]
	(
			@Exercicio			SMALLINT
		,	@Periodo			SMALLINT
		,	@IdDiferimento		UNIQUEIDENTIFIER
		,	@IdMovimento		UNIQUEIDENTIFIER
		,	@MesInicio			SMALLINT
	)
RETURNS DECIMAL(28,8)
AS
BEGIN
	
	DECLARE @Arredonda			SMALLINT
	DECLARE @TotalDiasReg		SMALLINT
	DECLARE @NumeroDiasReg		SMALLINT

	DECLARE @ExercicioUltReg	SMALLINT
	DECLARE @PeriodoUltReg		SMALLINT

	DECLARE @DataInicioReg		DATETIME
	DECLARE @DataFimReg			DATETIME
	DECLARE @DataUltReg			DATETIME
	DECLARE @DataRegActual		DATETIME

	DECLARE @MoedaOrigem		VARCHAR(3)

	DECLARE @ValorDiferir		DECIMAL(28,8)
	DECLARE @ValorDiferidoAcum	DECIMAL(28,8)
	DECLARE @ValorRegularizar	DECIMAL(28,8)
	
	-- ============================================================================================
	-- DIFERIMENTO
	--		Total de Dias a Diferir
	--		Data de Início da Regularização
	--		Data de Fim da Regularização
	SELECT
			@TotalDiasReg	= DATEDIFF(day, DataInicio, DataFim) + 1
		,	@DataInicioReg	= DataInicio
		,	@DataFimReg		= DataFim

	FROM	Diferimentos
	WHERE	ID = @IdDiferimento
	-- ============================================================================================

	-- ============================================================================================
	-- VALOR A DIFERIR
	--		Valor Diferir
	SELECT	
			@ValorDiferir = ValorDiferir

	FROM	LinhasDiferimentos	(NOLOCK)
	WHERE	IdDiferimento = @IdDiferimento AND IdMovimento = @IdMovimento
	-- ============================================================================================

	-- ============================================================================================
	-- ÚLTIMA REGULARIZAÇÃO
	--		Exercício Última Regularização
	--		Período Última Regularização
	--		Valor Diferido Acumulado
	SELECT	
			@ExercicioUltReg	= Exercicio
		,	@PeriodoUltReg		= Periodo
		,	@ValorDiferidoAcum	= ValorDiferidoAcumulado

	FROM	dbo.[CBL_Regularizacoes_DaUltimaRegularizacaoDiferimento]( NULL, NULL, @IdDiferimento, @IdMovimento )

	--	Se nunca foi regularizado
	IF @ExercicioUltReg IS NULL
	BEGIN
		--	[ValorDiferidoAcumulado] = 0
		SET @ValorDiferidoAcum	= 0
		--	[Data Última Regularização] = [Dia Anterior à Data de Início da Regularização]
		SET @DataUltReg			= (SELECT DATEADD(day, -1, @DataInicioReg))
	END
	-- Já foi regularizado
	ELSE
		--	[Data Última Regularização]
		SET @DataUltReg			= (SELECT dbo.[EAP_DaDataCivil]( @ExercicioUltReg, @PeriodoUltReg, 31, @MesInicio ))
	-- ============================================================================================

	-- ============================================================================================
	-- DATA REGULARIZAÇÃO ACTUAL
	SET @DataRegActual			= (SELECT dbo.[EAP_DaDataCivil]( @Exercicio, @Periodo, 31, @MesInicio ))
	-- ============================================================================================

	-- ============================================================================================
	-- Número de Dias a Regularizar
	SET @NumeroDiasReg			= (SELECT DATEDIFF(day, @DataUltReg, @DataRegActual) )
	-- ============================================================================================

	-- ============================================================================================
	-- Moeda Origem / Arredondamento
	SET @MoedaOrigem			= (SELECT Moeda        FROM Movimentos	(NOLOCK) WHERE Id    = @IdMovimento)
	SET @Arredonda				= (SELECT DecArredonda FROM Moedas		(NOLOCK) WHERE Moeda = @MoedaOrigem)
	-- ============================================================================================

	-- ============================================================================================
	-- VALOR A REGULARIZAR NO PERÍODO
	--
	--		[Data Regularização Actual] <= [Data da Última Regularização]
	IF @DataRegActual <= @DataUltReg
		
		SET @ValorRegularizar	= 0

	--		[Data Regularização Actual] >= [Data de Fim da Regularização]
	ELSE IF @DataRegActual >= @DataFimReg
		
		SET @ValorRegularizar	= ROUND( @ValorDiferir - @ValorDiferidoAcum, @Arredonda )

	--		[Data Regularização Actual] > [Data da Última Regularização]
	ELSE
		SET @ValorRegularizar	= ROUND( @ValorDiferir / @TotalDiasReg * @NumeroDiasReg, @Arredonda )
	-- ============================================================================================

	RETURN( @ValorRegularizar )
	
END
GO
/*
Devolve uma lista com a última Regularização de cada Diferimento
	@Exercicio:		Identificador do Exercício de Regularização
	@Periodo:		Identificador do Período de Regularização
	@IdDiferimento	Identificador de um diferimento
	@IdMovimento:	Identificador de uma linha de um documento contabilístico
*/
ALTER FUNCTION [dbo].[CBL_Regularizacoes_DaUltimaRegularizacaoDiferimento]
	(
			@Exercicio		SMALLINT			= NULL
		,	@Periodo		SMALLINT			= NULL
		,	@IdDiferimento	UNIQUEIDENTIFIER	= NULL
		,	@IdMovimento	UNIQUEIDENTIFIER	= NULL
	)
RETURNS TABLE
AS
RETURN
	(
		SELECT	RD.*
			,	ValorDiferidoAcumulado	=
					(
						SELECT	SUM(ValorDiferidoPeriodo)
						FROM	RegularizacoesDiferimentos	(NOLOCK)
						WHERE	IdDiferimento = RD.IdDiferimento AND IDMovimento = RD.IDMovimento
							AND (
									(Exercicio < RD.Exercicio)
								OR
									(Exercicio = RD.Exercicio AND Periodo <= RD.Periodo)
								)
					)
		FROM
			(
				SELECT	IdDiferimento, IdMovimento, MAX(Exercicio * 100 + Periodo) ExercicioPeriodo
				FROM	RegularizacoesDiferimentos	(NOLOCK)
				WHERE	NULLIF(@IdDiferimento,IdDiferimento) IS NULL
					AND NULLIF(@IdMovimento,IdMovimento)	 IS NULL	
					AND (
							(Exercicio < ISNULL(@Exercicio, 9999))
						OR
							(Exercicio = ISNULL(@Exercicio, 9999) AND Periodo <= ISNULL(@Periodo,9999))
						)
				GROUP BY	IdDiferimento, IdMovimento
			)												UR
		INNER JOIN	RegularizacoesDiferimentos	(NOLOCK)	RD	ON	RD.IdDiferimento	= UR.IdDiferimento
																AND RD.IdMovimento		= UR.IdMovimento
																AND	UR.ExercicioPeriodo	= (RD.Exercicio * 100 + RD.Periodo)
	)
GO
/*
Devolve uma lista das Regularizações com o Valor Acumulado
	@IdDiferimento	Identificador de um diferimento
	@IdMovimento:	Identificador de uma linha de um documento contabilístico
*/
ALTER FUNCTION [dbo].[CBL_Regularizacoes_DaRegularizacoesValorAcumulado]
	(
			@IdDiferimento			UNIQUEIDENTIFIER	= NULL
		,	@IdMovimento			UNIQUEIDENTIFIER	= NULL
	)
RETURNS @Regularizacoes TABLE
	(
			IdDiferimento			UNIQUEIDENTIFIER
		,	IdMovimento				UNIQUEIDENTIFIER
		,	NumRegularizacao		SMALLINT
		,	Exercicio				SMALLINT
		,	Periodo					SMALLINT
		,	ValorDiferidoPeriodo	DECIMAL(28,10)
		,	ValorDiferidoAcumulado	DECIMAL(28,10)
	)
AS
BEGIN
	
	DECLARE @Acumulado				DECIMAL(28,10)

	-- Regularizações
	INSERT INTO
			@Regularizacoes
	SELECT
			IdDiferimento			= IdDiferimento
		,	IdMovimento				= IdMovimento
		,	NumRegularizacao		= ROW_NUMBER() OVER(PARTITION BY IdDiferimento, IdMovimento ORDER BY Exercicio ASC, Periodo ASC)
		,	Exercicio				= Exercicio
		,	Periodo					= Periodo
		,	ValorDiferidoPeriodo	= ValorDiferidoPeriodo
		,	ValorDiferidoAcumulado	= 0
	FROM
			RegularizacoesDiferimentos	(NOLOCK)
	WHERE
			NULLIF(@IdDiferimento,IdDiferimento) IS NULL
		AND NULLIF(@IdMovimento,IdMovimento  ) IS NULL

	ORDER BY
			IdDiferimento, IdMovimento, Exercicio ASC, Periodo ASC

	-- Calcula Valor Acumulado
	UPDATE @Regularizacoes
	SET
			@Acumulado				= (CASE WHEN NumRegularizacao = 1 THEN ValorDiferidoPeriodo ELSE @Acumulado + ValorDiferidoPeriodo END)
		,	ValorDiferidoAcumulado	= @Acumulado

	RETURN
END
GO
-- Esta função faz o mapeamento entre o mês contabilístico e o mês civil correspondente.
ALTER FUNCTION [dbo].[CBL_MapeiaMesContabilisticoMesCivil] (@MesInicial Smallint, @MesContabilidade Smallint)
RETURNS SMALLINT
AS
BEGIN
	DECLARE @MesActual SMALLINT
	
	IF @MesContabilidade = 0 Or (@MesContabilidade > 12 And @MesContabilidade <= 15) 
        SET @MesActual = @MesContabilidade
    ELSE
    BEGIN
        SET @MesActual = @MesInicial + @MesContabilidade - 1
            
        IF @MesActual > 12 
			SET @MesActual = @MesActual - 12
    END 
        
	RETURN(@MesActual)
END
GO
-- Esta função faz o mapeamento entre o mês contabilístico e o ano civil correspondente.
ALTER FUNCTION [dbo].[CBL_MapeiaMesContabilisticoAnoCivil] (@MesCivil SmallInt, @MesInicialContabilidade SmallInt, @AnoExercicio SmallInt)
RETURNS SMALLINT
AS
BEGIN
	DECLARE @Ano SMALLINT
	DECLARE @intUltMes SMALLINT
    
    IF @MesCivil = 0 OR (@MesCivil >= 13 AND @MesCivil <= 15) 
        SET @Ano = @AnoExercicio
    ELSE
    BEGIN
		SET @intUltMes = dbo.CBL_MapeiaMesCivilMesContabilistico(@MesInicialContabilidade, 12) --Qual é o mês contabilistico de Dezembro?
	   
		IF dbo.CBL_MapeiaMesCivilMesContabilistico(@MesInicialContabilidade, @MesCivil) > @intUltMes 
			SET @Ano = @AnoExercicio + 1
		ELSE
			SET @Ano = @AnoExercicio
	END 
        
	RETURN(@Ano)
END
GO
-- Esta função faz o mapeamento entre o mês civil e o mês contabilistico correspondente.
ALTER FUNCTION [dbo].[CBL_MapeiaMesCivilMesContabilistico] (@MesInicial Smallint, @MesCivil Smallint)
RETURNS SMALLINT
AS
BEGIN
	DECLARE @MesActual SMALLINT
	
	IF @MesCivil = 0 OR @MesCivil = 13 OR @MesCivil = 14  OR @MesCivil = 15
	  SET  @MesActual = @MesCivil
	ELSE
	BEGIN
	SET @MesActual = @MesCivil - @MesInicial + 1
		
		IF @MesActual < 0 
            SET @MesActual = @MesActual + 12
        Else
			IF @MesActual = 0 
		        SET @MesActual = 12
	END 

	RETURN(@MesActual)
END
GO
-- Esta função faz o mapeamento entre o mês civil e o ano contabilistico correspondente.
ALTER FUNCTION [dbo].[CBL_MapeiaMesCivilAnoContabilistico] (@MesCivil SmallInt, @MesInicialContabilidade SmallInt, @AnoExercicio SmallInt)
RETURNS SMALLINT
AS
BEGIN
	DECLARE @Ano SMALLINT
	DECLARE @intUltMes SMALLINT
    
    IF @MesCivil = 0 OR (@MesCivil >= 13 AND @MesCivil <= 15) 
        SET @Ano = @AnoExercicio
    ELSE
    BEGIN
		SET @intUltMes = dbo.CBL_MapeiaMesCivilMesContabilistico(@MesInicialContabilidade, 12) --Qual é o mês contabilistico de Dezembro?
	   
		IF dbo.CBL_MapeiaMesCivilMesContabilistico(@MesInicialContabilidade, @MesCivil) > @intUltMes 
			SET @Ano = @AnoExercicio - 1
		ELSE
			SET @Ano = @AnoExercicio
	END 
        
	RETURN(@Ano)
END
GO
ALTER FUNCTION [dbo].[CBL_Extracto_DaCampoValorExtend]
(
	@CambioTrabalho				TINYINT,
	@CambioMoedaBase			FLOAT,
	@CambioMoedaAlt				FLOAT,
	@MoedaTrabalho				VARCHAR(3),
	@MoedaBase					VARCHAR(3),
	@MoedaAlternativa			VARCHAR(3),
	@MoedaReferencia			VARCHAR(3),
	@MTrabDecArredonda			SMALLINT,
	@SentidoCambios				BIT = 0,
	@Campo						VARCHAR(50)	= 'Valor',
	@CampoAlt					VARCHAR(50)	= 'ValorAlt'
)
RETURNS NVARCHAR(200)
AS
BEGIN

DECLARE @strSqlSelectValor NVARCHAR(200)

	-- SE @CambioTrabalho = 1 (Histórico) -> Usa valor directamente
	-- SE @CambioTrabalho = 0 (Actual) -> Transfere para a Moeda de trabalho ao câmbio actual
	IF @CambioTrabalho = 1 
		BEGIN
			IF @MoedaTrabalho = @MoedaBase 
				SET @strSqlSelectValor = 'ROUND(M.'+@Campo +',' + STR(@MTrabDecArredonda) + ')' 
			ELSE
				SET @strSqlSelectValor = 'ROUND(M.'+@CampoAlt +',' + STR(@MTrabDecArredonda) + ')' 
		END 
	ELSE
		BEGIN
			-- Ver artigo:
			-- http://www.primaverabss.com/pkb/PortalRender.aspx?PageID=04a1c96b-cc48-4f46-961b-dda93e36ace6&KBCategoryID=b4f81367-69bc-4203-906d-1bd5fe4772da&KBItemID=6c24f6a2-0216-4ba3-9805-33ee03599c80
			-- Apenas converte quando a Moeda de referência é diferente da moeda de trabalho
			-- Se o cambio = cambio actual e moeda de trabalho nao é a de referência, 
			-- então temos de converter o valor da moeda de referência para a moeda de reporting, utilizando o último câmbio
			IF @MoedaTrabalho <> @MoedaReferencia
				IF @MoedaTrabalho = @MoedaBase 
					SET @strSqlSelectValor = 'dbo.STD_TransfMOrigMTrb(M.'+@CampoAlt +',M.CambioMALt,' + 
											CAST(@CambioMoedaBase AS NVARCHAR) +',' + CAST(@CambioMoedaAlt AS NVARCHAR) + ',''' +
											@MoedaBase +''',''' + @MoedaAlternativa +''',''' + 
											@MoedaTrabalho +''',' + STR(@MTrabDecArredonda) +',' + STR(@SentidoCambios) + ')'
						
					ELSE
						SET @strSqlSelectValor = 'dbo.STD_TransfMOrigMTrb(M.'+@Campo +',M.Cambio,' + 
											CAST(@CambioMoedaBase AS NVARCHAR) +',' + CAST(@CambioMoedaAlt AS NVARCHAR) + ',''' +
											@MoedaBase +''',''' + @MoedaAlternativa +''',''' + 
											@MoedaTrabalho +''',' + STR(@MTrabDecArredonda) +',' + STR(@SentidoCambios) + ')'
					 
			ELSE
				BEGIN
					IF @MoedaTrabalho = @MoedaBase 
						SET @strSqlSelectValor = 'ROUND(M.'+@Campo +',' + STR(@MTrabDecArredonda) + ')' 
					ELSE
						SET @strSqlSelectValor = 'ROUND(M.'+@CampoAlt +',' + STR(@MTrabDecArredonda) + ')' 
				END 
		END
		
RETURN @strSqlSelectValor
END
GO
ALTER FUNCTION [dbo].[CBL_Extracto_DaCampoValor]
(
	@CambioTrabalho				TINYINT,
	@CambioMoedaBase			FLOAT,
	@CambioMoedaAlt				FLOAT,
	@MoedaTrabalho				VARCHAR(3),
	@MoedaBase					VARCHAR(3),
	@MoedaAlternativa			VARCHAR(3),
	@MoedaReferencia			VARCHAR(3),
	@MTrabDecArredonda			SMALLINT,
	@SentidoCambios				BIT = 0

)
RETURNS NVARCHAR(200)
AS
BEGIN

DECLARE	@Campo				VARCHAR(50)	
DECLARE	@CampoAlt			VARCHAR(50)	

	SET @Campo		= 'Valor'
	SET @CampoAlt	= 'ValorAlt'

RETURN  [dbo].[CBL_Extracto_DaCampoValorExtend]( 
												@CambioTrabalho				
											,	@CambioMoedaBase			
											,	@CambioMoedaAlt				
											,	@MoedaTrabalho				
											,	@MoedaBase					
											,	@MoedaAlternativa		
											,	@MoedaReferencia			
											,	@MTrabDecArredonda			
											,	@SentidoCambios			
											,	@Campo
											,	@CampoAlt
												)
END
GO
ALTER FUNCTION [dbo].[CBL_DaSaldosConta](@Ano SMALLINT, @Conta NVARCHAR(20), @Moeda NVARCHAR(6), @TipoLancamento VARCHAR(3) = '000')
RETURNS @Saldos TABLE 
(
		[Mes]			TINYINT
	,	[Saldo]			MONEY	NULL
	,	[SaldoAnt]		MONEY	NULL
)
AS
BEGIN
		DECLARE @Mes00 Money
		DECLARE @Mes01 Money
		DECLARE @Mes02 Money
		DECLARE @Mes03 Money
		DECLARE @Mes04 Money
		DECLARE @Mes05 Money
		DECLARE @Mes06 Money
		DECLARE @Mes07 Money
		DECLARE @Mes08 Money
		DECLARE @Mes09 Money
		DECLARE @Mes10 Money
		DECLARE @Mes11 Money
		DECLARE @Mes12 Money
		DECLARE @Mes13 Money
		DECLARE @Mes14 Money
		DECLARE @Mes15 Money

		-- Tipo Lançamento
		IF LEN(@TipoLancamento) = 0
		BEGIN
			
			SET @TipoLancamento = '000'
		END
	
		SELECT 	@Mes00 = Mes00DB - Mes00CR, 
				@Mes01 = Mes01DB - Mes01CR, 
				@Mes02 = Mes02DB - Mes02CR, 
				@Mes03 = Mes03DB - Mes03CR, 
				@Mes04 = Mes04DB - Mes04CR, 
				@Mes05 = Mes05DB - Mes05CR, 
				@Mes06 = Mes06DB - Mes06CR,
				@Mes07 = Mes07DB - Mes07CR,
				@Mes08 = Mes08DB - Mes08CR,
				@Mes09 = Mes09DB - Mes09CR,
				@Mes10 = Mes10DB - Mes10CR,
				@Mes11 = Mes11DB - Mes11CR,
				@Mes12 = Mes12DB - Mes12CR,
				@Mes13 = Mes13DB - Mes13CR,
				@Mes14 = Mes14DB - Mes14CR,
				@Mes15 = Mes15DB - Mes15CR
		FROM	[dbo].[AcumuladosContas]
		WHERE	Ano				= @Ano 
		AND		Conta			= @Conta 		
		AND		Moeda			= @Moeda
		AND		TipoLancamento	= @TipoLancamento
		
		INSERT @Saldos ([Mes],[Saldo]) VALUES (0,@Mes00)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (1,@Mes01)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (2,@Mes02)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (3,@Mes03)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (4,@Mes04)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (5,@Mes05)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (6,@Mes06)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (7,@Mes07)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (8,@Mes08)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (9,@Mes09)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (10,@Mes10)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (11,@Mes11)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (12,@Mes12)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (13,@Mes13)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (14,@Mes14)
		INSERT @Saldos ([Mes],[Saldo]) VALUES (15,@Mes15)
		
		IF EXISTS (SELECT Conta FROM [dbo].[AcumuladosContas] WHERE Ano = (@Ano -1) AND Conta = @Conta AND Moeda = @Moeda AND TipoLancamento = @TipoLancamento)
		BEGIN

			SELECT 	@Mes00 = Mes00DB -Mes00CR, 
					@Mes01 = Mes01DB - Mes01CR, 
					@Mes02 = Mes02DB - Mes02CR, 
					@Mes03 = Mes03DB - Mes03CR, 
					@Mes04 = Mes04DB - Mes04CR, 
					@Mes05 = Mes05DB - Mes05CR, 
					@Mes06 = Mes06DB - Mes06CR,
					@Mes07 = Mes07DB - Mes07CR,
					@Mes08 = Mes08DB - Mes08CR,
					@Mes09 = Mes09DB - Mes09CR,
					@Mes10 = Mes10DB - Mes10CR,
					@Mes11 = Mes11DB - Mes11CR,
					@Mes12 = Mes12DB - Mes12CR,
					@Mes13 = Mes13DB - Mes13CR,
					@Mes14 = Mes14DB - Mes14CR,
					@Mes15 = Mes15DB - Mes15CR
			FROM	[dbo].[AcumuladosContas] 
			WHERE	Ano = (@Ano -1) 
			AND		Conta = @Conta 
			AND		Moeda = @Moeda 
			AND		TipoLancamento = @TipoLancamento
		 
			UPDATE @Saldos SET [SaldoAnt] = @Mes00 WHERE Mes = 0
			UPDATE @Saldos SET [SaldoAnt] = @Mes01 WHERE Mes = 1
			UPDATE @Saldos SET [SaldoAnt] = @Mes02 WHERE Mes = 2		
			UPDATE @Saldos SET [SaldoAnt] = @Mes03 WHERE Mes = 3		
			UPDATE @Saldos SET [SaldoAnt] = @Mes04 WHERE Mes = 4		
			UPDATE @Saldos SET [SaldoAnt] = @Mes05 WHERE Mes = 5		
			UPDATE @Saldos SET [SaldoAnt] = @Mes06 WHERE Mes = 6		
			UPDATE @Saldos SET [SaldoAnt] = @Mes07 WHERE Mes = 7		
			UPDATE @Saldos SET [SaldoAnt] = @Mes08 WHERE Mes = 8		
			UPDATE @Saldos SET [SaldoAnt] = @Mes09 WHERE Mes = 9		
			UPDATE @Saldos SET [SaldoAnt] = @Mes10 WHERE Mes = 10		
			UPDATE @Saldos SET [SaldoAnt] = @Mes11 WHERE Mes = 11		
			UPDATE @Saldos SET [SaldoAnt] = @Mes12 WHERE Mes = 12		
			UPDATE @Saldos SET [SaldoAnt] = @Mes13 WHERE Mes = 13		
			UPDATE @Saldos SET [SaldoAnt] = @Mes14 WHERE Mes = 14		
			UPDATE @Saldos SET [SaldoAnt] = @Mes15 WHERE Mes = 15	
		END
		  
	RETURN 
END
GO
ALTER FUNCTION [dbo].[BAS_UDF_DaDisponibilidadeCalendarioTrabalho]
(
	@CalendarioTrabalho NVARCHAR(5), 
	@Calendario NVARCHAR(5), 
	@Modulo NVARCHAR(3) = NULL, 
	@SubModulo NVARCHAR(3) = NULL, 
	@Entidade NVARCHAR(50) = NULL, 
	@DataInicio SMALLDATETIME, 
	@DataFim SMALLDATETIME
) 
	RETURNS @TabelaDisponibilidade TABLE (DataHoraInicio DATETIME, DataHoraFim DATETIME, Duracao INT)
AS
BEGIN
	
	DECLARE @DiaDaSemana INT
	DECLARE @Nivel INT
	DECLARE @Tipo INT
	DECLARE @Dummyint INT
	DECLARE @Ponto DATETIME
	
	DECLARE @PeriodoInicio DATETIME
	DECLARE @CurrentNivel INT

	DECLARE @Data SMALLDATETIME
	
	SET @CurrentNivel = -1
	SET @Data = CAST(FLOOR(CAST(@DataInicio AS REAL)) AS DATETIME)  

	WHILE(@Data <= @DataFim)
	BEGIN	
	
		SET @DiaDaSemana = DATEPART(DW, @Data)
		
		DECLARE XCURSOR CURSOR LOCAL FORWARD_ONLY FOR
		
		-- PERÍODOS RELATIVOS AO CALENDÁRIO/HORÁRIO
		SELECT 0 AS Nivel, 0 AS Tipo,
			   DATEADD(MINUTE, DATEPART(HOUR, BHP.HoraInicio) * 60 + DATEPART(MINUTE, BHP.HoraInicio), @Data) AS Ponto, 
			   0 AS Ordem
		FROM BAS_CalendariosTrabalho BCT
			   INNER JOIN BAS_Calendarios BC ON BC.Calendario = BCT.Calendario
			   INNER JOIN BAS_CalendariosTrabalhoPeriodos BCTP ON BCTP.CalendarioTrabalho = BCT.CalendarioTrabalho
			   INNER JOIN BAS_Horarios BH ON BH.Horario = BCTP.Horario
			   INNER JOIN BAS_HorariosPeriodos BHP ON BHP.Horario = BH.Horario
		WHERE BCT.CalendarioTrabalho = @CalendarioTrabalho AND BCT.Ativo = 1 AND BC.Ativo = 1 AND BH.Activo = 1
			   AND ((BCTP.DataInicio <= @Data OR BCTP.DataInicio IS NULL) AND (BCTP.DataFim >= @Data OR BCTP.DataFim IS NULL))
			   AND BHP.DiaSemana = @DiaDaSemana - 1 AND 1 = CASE @DiaDaSemana WHEN 1 THEN BC.Domingo WHEN 2 THEN BC.Segunda WHEN 3 THEN BC.Terca WHEN 4 THEN BC.Quarta WHEN 5 THEN BC.Quinta WHEN 6 THEN BC.Sexta WHEN 7 THEN BC.Sabado END

		UNION ALL

		SELECT 0 AS Nivel, 1 AS Tipo,
			   DATEADD(MINUTE, CASE WHEN DATEPART(HOUR, BHP.HoraFim) = 0 AND DATEPART(MINUTE, BHP.HoraFim) = 0 THEN 24*60 ELSE DATEPART(HOUR, BHP.HoraFim) * 60 + DATEPART(MINUTE, BHP.HoraFim) END, @Data) AS Ponto, 
			   0 AS Ordem
		FROM BAS_CalendariosTrabalho BCT
			   INNER JOIN BAS_Calendarios BC ON BC.Calendario = BCT.Calendario
			   INNER JOIN BAS_CalendariosTrabalhoPeriodos BCTP ON BCTP.CalendarioTrabalho = BCT.CalendarioTrabalho
			   INNER JOIN BAS_Horarios BH ON BH.Horario = BCTP.Horario
			   INNER JOIN BAS_HorariosPeriodos BHP ON BHP.Horario = BH.Horario
		WHERE BCT.CalendarioTrabalho = @CalendarioTrabalho AND BCT.Ativo = 1 AND BC.Ativo = 1 AND BH.Activo = 1
			   AND ((BCTP.DataInicio <= @Data OR BCTP.DataInicio IS NULL) AND (BCTP.DataFim >= @Data OR BCTP.DataFim IS NULL))
			   AND BHP.DiaSemana = @DiaDaSemana - 1 AND 1 = CASE @DiaDaSemana WHEN 1 THEN BC.Domingo WHEN 2 THEN BC.Segunda WHEN 3 THEN BC.Terca WHEN 4 THEN BC.Quarta WHEN 5 THEN BC.Quinta WHEN 6 THEN BC.Sexta WHEN 7 THEN BC.Sabado END

		UNION ALL

		-- PERÍODOS DE EXCEPÇÃO DO CALENDÁRIO
		SELECT 1 AS Nivel, 0 AS Tipo,
			   CASE WHEN BPE.DataInicio < @Data THEN @Data ELSE BPE.DataInicio END AS Ponto,
			   1 AS Ordem
		FROM BAS_PeriodosExcecoes BPE
		WHERE BPE.Modulo = 'BAS' AND BPE.SubModulo = 'CAL' AND BPE.Entidade = @Calendario
			   AND CAST(FLOOR(CAST(BPE.DataInicio AS REAL)) AS DATETIME) <= @Data AND CAST(FLOOR(CAST(BPE.DataFim AS REAL)) AS DATETIME) >= @Data

		UNION ALL

		SELECT 1 AS Nivel, 1 AS Tipo,
			   CASE WHEN BPE.DataFim > DATEADD(DAY, 1, @Data) THEN DATEADD(DAY, 1, @Data) ELSE BPE.DataFim END AS Ponto, 
			   -1 AS Ordem
		FROM BAS_PeriodosExcecoes BPE
		WHERE BPE.Modulo = 'BAS' AND BPE.SubModulo = 'CAL' AND BPE.Entidade = @Calendario
			   AND CAST(FLOOR(CAST(BPE.DataInicio AS REAL)) AS DATETIME) <= @Data AND CAST(FLOOR(CAST(BPE.DataFim AS REAL)) AS DATETIME) >= @Data

		UNION ALL

		-- PERÍODOS DE EXCEPÇÃO DO CALENDÁRIO DE TRABALHO
		SELECT CASE BPE.Trabalhavel WHEN 0 THEN 2 ELSE 3 END AS Nivel, 0 AS Tipo,
			   CASE WHEN BPE.DataInicio < @Data THEN @Data ELSE BPE.DataInicio END AS Ponto, 
			   CASE BPE.Trabalhavel WHEN 0 THEN 2 ELSE 3 END AS Ordem
		FROM BAS_PeriodosExcecoes BPE
		WHERE BPE.Modulo = 'BAS' AND BPE.SubModulo = 'CTR' AND BPE.Entidade = @CalendarioTrabalho
			   AND CAST(FLOOR(CAST(BPE.DataInicio AS REAL)) AS DATETIME) <= @Data AND CAST(FLOOR(CAST(BPE.DataFim AS REAL)) AS DATETIME) >= @Data

		UNION ALL

		SELECT CASE BPE.Trabalhavel WHEN 0 THEN 2 ELSE 3 END AS Nivel, 1 AS Tipo,
			   CASE WHEN BPE.DataFim > DATEADD(DAY, 1, @Data) THEN DATEADD(DAY, 1, @Data) ELSE BPE.DataFim END AS Ponto, 
			   CASE BPE.Trabalhavel WHEN 0 THEN -2 ELSE -3 END AS Ordem
		FROM BAS_PeriodosExcecoes BPE
		WHERE BPE.Modulo = 'BAS' AND BPE.SubModulo = 'CTR' AND BPE.Entidade = @CalendarioTrabalho
			   AND CAST(FLOOR(CAST(BPE.DataInicio AS REAL)) AS DATETIME) <= @Data AND CAST(FLOOR(CAST(BPE.DataFim AS REAL)) AS DATETIME) >= @Data

		UNION ALL

		-- PERÍODOS DE EXCEPÇÃO DA ENTIDADE
		SELECT CASE BPE.Trabalhavel WHEN 0 THEN 4 ELSE 5 END AS Nivel, 0 AS Tipo,
			   CASE WHEN BPE.DataInicio < @Data THEN @Data ELSE BPE.DataInicio END AS Ponto, 
			   CASE BPE.Trabalhavel WHEN 0 THEN 4 ELSE 5 END AS Ordem
		FROM BAS_PeriodosExcecoes BPE
		WHERE BPE.Modulo = @Modulo AND BPE.SubModulo = @SubModulo AND BPE.Entidade = @Entidade
			   AND CAST(FLOOR(CAST(BPE.DataInicio AS REAL)) AS DATETIME) <= @Data AND CAST(FLOOR(CAST(BPE.DataFim AS REAL)) AS DATETIME) >= @Data

		UNION ALL

		SELECT CASE BPE.Trabalhavel WHEN 0 THEN 4 ELSE 5 END AS Nivel, 1 AS Tipo,
			   CASE WHEN BPE.DataFim > DATEADD(DAY, 1, @Data) THEN DATEADD(DAY, 1, @Data) ELSE BPE.DataFim END AS Ponto,  
			   CASE BPE.Trabalhavel WHEN 0 THEN -4 ELSE -5 END AS Ordem
		FROM BAS_PeriodosExcecoes BPE
		WHERE BPE.Modulo = @Modulo AND BPE.SubModulo = @SubModulo AND BPE.Entidade = @Entidade
			   AND CAST(FLOOR(CAST(BPE.DataInicio AS REAL)) AS DATETIME) <= @Data AND CAST(FLOOR(CAST(BPE.DataFim AS REAL)) AS DATETIME) >= @Data
							  
		ORDER BY Ponto, Ordem DESC, Tipo
		
		OPEN XCURSOR

		DECLARE @CONTADOR TABLE (NIVEL INT, CONTADOR INT)
		
		INSERT INTO @CONTADOR  
		SELECT 0,0 UNION ALL SELECT 1,0 UNION ALL SELECT 2,0 UNION ALL SELECT 3,0 UNION ALL SELECT 4,0 UNION ALL SELECT 5,0 

		FETCH NEXT FROM XCURSOR INTO @Nivel, @Tipo, @Ponto, @Dummyint

		WHILE (@@FETCH_STATUS = 0)
		BEGIN
		
			IF (@Tipo = 0) /* INICIO */
			BEGIN

				UPDATE @CONTADOR SET CONTADOR = CONTADOR + 1 WHERE NIVEL = @Nivel

				IF (@Nivel > @CurrentNivel)
				BEGIN
					
					SET @CurrentNivel = @Nivel

					IF (@Nivel IN (0,3,5)) /*PERIODOS INCLUSIVOS*/
					BEGIN
						
						IF (((SELECT TOP 1 CONTADOR FROM @CONTADOR WHERE NIVEL = @Nivel) = 1) AND (@PeriodoInicio IS NULL))
						BEGIN
							SET @PeriodoInicio = @Ponto
						END

					END
					ELSE BEGIN

						/* TEM PERIODO INICIADO ? */
						IF (@PeriodoInicio IS NOT NULL) 
						BEGIN
							
							INSERT INTO @TabelaDisponibilidade 
							SELECT @PeriodoInicio, @Ponto, DATEDIFF(MI,@PeriodoInicio,@Ponto) WHERE @Ponto > @PeriodoInicio

							SET @PeriodoInicio = NULL
						
						END

					END

				END
			END
			ELSE BEGIN
				
				UPDATE @CONTADOR SET CONTADOR = CONTADOR - 1 WHERE NIVEL = @Nivel

				IF (@Nivel >= @CurrentNivel)
				BEGIN

					SET @CurrentNivel = ISNULL((SELECT TOP 1 NIVEL FROM @CONTADOR WHERE CONTADOR > 0 ORDER BY NIVEL DESC), -1)

					IF (NOT @PeriodoInicio IS NULL)
					BEGIN
						
						/*SE O PERIODO NÃO CONTINUA NO NIVEL ABAIXO ENTÃO INSERIR O PERIODO E REINICIAR*/
						IF (NOT (@CurrentNivel IN (0,3,5)))
						BEGIN
							
							INSERT INTO @TabelaDisponibilidade 
							SELECT @PeriodoInicio, @Ponto, DATEDIFF(MI,@PeriodoInicio,@Ponto) WHERE @Ponto > @PeriodoInicio

							SET @PeriodoInicio = NULL
						END

					END

					IF ((@CurrentNivel IN (0,3,5)) AND (@PeriodoInicio IS NULL))
					BEGIN
						SET @PeriodoInicio = @Ponto
					END
				
				END

			END

			FETCH NEXT FROM XCURSOR INTO @Nivel, @Tipo, @Ponto, @Dummyint
		END

		CLOSE XCURSOR
		DEALLOCATE XCURSOR
	
		SET  @Data =DATEADD(d,1,@Data)
	END
	
	RETURN 

END
GO
ALTER FUNCTION [dbo].[RemoveCaracteresNaoASCII]
(
	@nstring nvarchar(500)
)
RETURNS varchar(500)
AS
BEGIN

	DECLARE @Result varchar(500)
	SET @Result = ''

	DECLARE @nchar nvarchar(1)
	DECLARE @position int

	SET @position = 1
	WHILE @position <= LEN(@nstring)
	BEGIN
		SET @nchar = SUBSTRING(@nstring, @position, 1)
		--Unicode & ASCII are the same from 1 to 255.
		--Only Unicode goes beyond 255
		--0 to 31 are non-printable characters
		IF UNICODE(@nchar) between 32 and 255
			SET @Result = @Result + @nchar
		SET @position = @position + 1
	END

	RETURN @Result

END
GO
ALTER FUNCTION [dbo].[RHP_GetTipoVenc]
(
	@NumProc		INT
)
RETURNS SMALLINT
AS
BEGIN
	DECLARE @Result		SMALLINT
	SELECT @Result = TipoVenc FROM MovimentosFuncionarios WHERE NumProc = @NumProc AND IDLinha = 1 
	RETURN(@Result)
END
GO
