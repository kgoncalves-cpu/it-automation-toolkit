
SELECT [ID], *
  	FROM [SeriesMaquinasFiscais] WHERE Codigo='2025'

SELECT [IdSerieMaquinasFiscais],*
  	FROM [SeriesVendas] WHERE TipoDoc='NC' and Serie='2025'

UPDATE SeriesVendas SET IdSerieMaquinasFiscais= 'D1D3EFC9-C9BF-11EF-8EAE-545049000031' 
	WHERE TipoDoc = 'NC' AND Serie='2025'