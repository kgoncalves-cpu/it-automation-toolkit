/* ====================================================================
					COPIAR DADOS DE CONTAS CLIENTES 
					DE 2023 PARA 2023
====================================================================*/
INSERT INTO CnfTabLigCBL (Id, Tabela, Ano, Plano, Entidade, Coluna, Conta)
SELECT 
    NEWID() AS Id,       -- Garante a criação do GUID
    t2023.Tabela,        -- Garante que o valor da Tabela (1) é copiado
    2026 AS Ano,         
    t2023.Plano,
    t2023.Entidade,
    t2023.Coluna,
    t2023.Conta          
FROM CnfTabLigCBL t2023
LEFT JOIN CnfTabLigCBL t2026 
    ON t2023.Plano = t2026.Plano 
    AND t2023.Entidade = t2026.Entidade
    AND t2023.Tabela = t2026.Tabela   -- Adicionado para garantir o cruzamento exato
    AND t2023.Coluna = t2026.Coluna   -- Adicionado para garantir o cruzamento exato
    AND t2026.Ano = 2026
WHERE t2023.Ano = 2023
  AND t2026.Plano IS NULL
  AND t2023.Tabela = 1;
  
/* ====================================================================
					VALIDAR OS DADOS COPIADOS
====================================================================*/

SELECT Ano, COUNT(*) AS TotalRegistos
FROM CnfTabLigCBL
WHERE Ano IN (2023, 2026) AND Tabela = 1
GROUP BY Ano
ORDER BY Ano;

/*
Ano		TotalRegistos
2023	760
2026	513

*/

SELECT 
    t2023.Plano, 
    t2023.Entidade, 
    t2023.Coluna, 
    t2023.Conta AS ContaAInserir
FROM CnfTabLigCBL t2023
LEFT JOIN CnfTabLigCBL t2026 
    ON t2023.Plano = t2026.Plano 
    AND t2023.Entidade = t2026.Entidade
    AND t2023.Tabela = t2026.Tabela
    AND t2023.Coluna = t2026.Coluna
    AND t2026.Ano = 2026
WHERE t2023.Ano = 2023
  AND t2023.Tabela = 1
  AND t2026.Plano IS NULL; -- Filtra apenas os que não existem em 2026


  SELECT 
    t2026.Plano, 
    t2026.Entidade, 
    t2026.Coluna, 
    t2026.Conta
FROM CnfTabLigCBL t2026
LEFT JOIN CnfTabLigCBL t2023 
    ON t2026.Plano = t2023.Plano 
    AND t2026.Entidade = t2023.Entidade
    AND t2026.Tabela = t2023.Tabela
    AND t2026.Coluna = t2023.Coluna
    AND t2023.Ano = 2023
WHERE t2026.Ano = 2026
  AND t2026.Tabela = 1
  AND t2023.Plano IS NULL; -- Aqui procuramos o que está em 2026 mas não em 2023