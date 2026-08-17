select ano,count(*) as [PRIMED23] from [PRIMED23]..Movimentos group by ano
select ano, count(*) as [PRIMED15_RECUP] from  [PRIMED15_RECUP]..Movimentos  group by ano
select ano,count(*) as [PRIMED23] from  [PRIMED23]..CabecMovCBL group by ano
select ano, count(*) as [PRIMED15_RECUP] from  [PRIMED15_RECUP]..CabecMovCBL group by ano
 
select ano,diario, count(*) AS [PRIMED15_RECUP] from  [PRIMED15_RECUP]..Movimentos group by diario,ano
select diario, count(*) as [PRIMED23] from  [PRIMED23]..Movimentos group by diario
 
select * from [PRIMED15_RECUP]..CabecMovCBL where id='dedd1090-7909-11e7-83cd-002324bf02a9'
select * from [PRIMED23]..CabecMovCBL where id='dedd1090-7909-11e7-83cd-002324bf02a9'
 
select idcabec, NumDiario, Id, Mes,Descricao, valor	 from  [PRIMED15_RECUP]..Movimentos where ano='2022' and Diario='10' 
select NumDiario, Id, Mes,Descricao, valor from [PRIMED23]..Movimentos where IdCabec='d923382e-0207-11ee-9c0b-5065f331f12f'