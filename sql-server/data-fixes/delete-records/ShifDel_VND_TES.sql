/*********************************
==================================
ELIMINAR REGISTROS DE VENDAS
==================================
**********************************/
delete from DATABASE..LinhasDocStatusRascunhos

SELECT * FROM LinhasDocStatus 
WHERE IdLinhasDoc IN (
    SELECT Id 
    FROM LinhasDoc 
    WHERE IdCabecDoc IN (
        SELECT Id 
        FROM CabecDoc 
        WHERE NumDoc = '213038'
    )
)

delete from DATABASE..LinhasDoc

delete from DATABASE..LinhasDocRascunhos

delete from DATABASE..Historico

delete from DATABASE..CabecDocStatus

delete from DATABASE..CabecDocExtended

delete from DATABASE..CabecDocTaxFree

delete from DATABASE..CabecDocRascunhos

delete from DATABASE..TDU_BC_ImportadorXml

delete from DATABASE..LigacaoMaquinasFiscais

delete from DATABASE..ResumoIva

delete from DATABASE..CabecDoc

delete from DATABASE..Clientes WHERE Cliente <> 'VD'

UPDATE PRIOPERAMAR..SeriesVendas SET IdSerieMaquinasFiscais=NULL WHERE TipoDoc in ('FTMAR','NCMAR')

DELETE FROM PRIOPERAMAR..SeriesMaquinasFiscais


/************************************************************
======================================================
ELIMINAR REGISTOS DE TESOURARIA E CONTAS CORRENTES
======================================================
************************************************************/

delete from DATABASE..LinhasTesouraria

delete from DATABASE..MovimentosBancos

delete from DATABASE..linhasliq

delete from DATABASE..LinhasPendentes

delete from DATABASE..CabLiqExtended

delete from DATABASE..Historico

delete from DATABASE..CabecTesouraria

delete from DATABASE..CabLiq