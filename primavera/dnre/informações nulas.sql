-- ATUALIZAR INFORMAÇÕES DE CLIENTES DEFINIDAS COMO NULAS

UPDATE Clientes SET Fac_Mor='MORADA' WHERE Fac_Mor is null
UPDATE Clientes SET Fac_Local='LOCALIDADE' WHERE Fac_Local is null
UPDATE Clientes SET Fac_Tel='0000000' WHERE Fac_tel is null
UPDATE Clientes SET Pais='CV' WHERE Pais IS NULL
UPDATE Clientes SET Fac_Mor=RTRIM(fac_mor)
UPDATE Clientes SET Fac_Mor=LTRIM(fac_mor)
UPDATE Clientes SET Fac_Local=RTRIM(Fac_Local)
UPDATE Clientes SET Fac_Local=LTRIM(Fac_Local)
UPDATE Clientes SET Nome=RTRIM(Nome)
UPDATE Clientes SET Nome=LTRIM(Nome)
UPDATE Clientes SET NomeFiscal=RTRIM(NomeFiscal)
UPDATE Clientes SET NomeFiscal=LTRIM(NomeFiscal)
UPDATE Clientes SET Nome=REPLACE(Nome,'  ',' ')
UPDATE Clientes SET NomeFiscal=REPLACE(NomeFiscal,'  ',' ')
UPDATE Clientes SET Fac_Tel=REPLACE(Fac_Tel,'+','00')