/*********************************************
SCRIPT HELPER: SELECIONAR TOTAL VALOR STOCK POR ARMAZEM 
**********************************************/
SELECT 
    Armazem, 
    SUM(ValorStock) AS TotalValorStock
FROM 
    LinhasComunicacaoInventario 
WHERE 
	NumExportacaoCabec='7'
GROUP BY 
    Armazem
ORDER BY 
    TotalValorStock DESC;

SELECT * FROM LinhasComunicacaoInventario WHERE Artigo='69913' AND NumExportacaoCabec='7' --AND  Armazem='100'