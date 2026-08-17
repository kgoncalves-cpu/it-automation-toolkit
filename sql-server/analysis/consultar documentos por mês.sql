SELECT 
	DB_NAME() AS [Base de Dados Atual],
    YEAR(Data) AS [Ano],
    MONTH(Data) AS [Mes],
    MIN(NumDoc) AS [Primeiro NumDoc],
    MIN(Data) AS [Data Primeiro],
    MAX(NumDoc) AS [Ultimo NumDoc],
    MAX(Data) AS [Data Ultimo],
	COUNT(Id) AS [Total Faturas]
FROM 
    CabecDoc
WHERE 
    TipoDoc IN ('FT62','FT63','FT66','FT65','FT67','NC62','NC63','NC66','NC65','NC67')
    AND Serie = '2026'
	OR Serie='2025'
GROUP BY 
    YEAR(Data), 
    MONTH(Data)
ORDER BY 
    Ano DESC, 
    Mes DESC;