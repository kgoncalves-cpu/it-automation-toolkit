
/*=====================================================================================================
       ATUALIZAR CAMPOS DE CODIGO ERP VAZIOS      
=====================================================================================================*/
update ptm..POSPET_DOCS5LNH 
set CodeERPInt=codigo
--  SELECT CodeERPInt,codigo FROM POSPET_DOCS5LNH 
where idTerminal='t16' 
    and CodeERPInt='' 
    and codigo<>'>'

SELECT DISTINCT codigo
FROM ptm..POSPET_DOCS5LNH 
where idTerminal='t16' 
    and CodeERPInt='' 
    and codigo<>'>'

/*=====================================================================================================
INSERIR ARTIGOS QUE NÃO ESTÃO NO PRIMAVERA POR TERMINAL
=====================================================================================================*/
-- 1 . Tabela Artigo
insert into PRIDNHPS..Artigo
            (Artigo
            ,Descricao
            ,TipoArtigo
            ,IVA
            ,MovStock
            ,PermiteDevolucao
            ,UnidadeBase
            ,UnidadeVenda
            ,Familia
            ,SubFamilia)
    select distinct codigo
                    ,MAX(designacao) -- Pega apenas numa das designações
                    ,3
                    ,'15'
                    ,'S'
                    ,1
                    ,'UN'
                    ,'UN'
                    ,'999'
                    ,'16'  -- MUDAR SUBFAMILIA QUANDO MUDAR DE TERMINAL
    from POSPET_DOCS5LNH 
    where idTerminal='t16' 
    -- and CodeERPInt='' 
    and codigo<>'>'
    AND codigo NOT IN ( SELECT Artigo FROM PRIDNHPS..Artigo)
    GROUP BY codigo; -- GARANTIR A SELEÇÃO DE APENAS 1 EM CASO DE DUPLICAÇÃO


-- 2. Tabela ArtigoMoeda
INSERT INTO PRIDNHPS..ArtigoMoeda (Artigo, Moeda, Unidade, PVP1)
SELECT 
    codigo,
    'CVE',
    'UN',
    MAX(preco_unit) AS preco_unit 
-- SELECT CODIGO
FROM ptm..pospet_docs5lnh 
WHERE idTerminal = 't06' 
  AND CodeERPInt = '' 
  AND codigo <> '>' 
  AND codigo IN (SELECT artigo FROM PRIDNHPS..artigo)
  AND codigo NOT IN (SELECT artigo FROM PRIDNHPS..ArtigoMoeda WHERE Moeda = 'CVE')
GROUP BY codigo;


/*====================================================================================================================================
        INSERIR ARTIGOS PET QUE NÃO CONSTAM NO MAPA DO IMPORTADOR MAS ESTÃO PRESENTES NAS LINHAS DOS DOCUMENTOS
======================================================================================================================================*/
insert into PTM..Artigos (emppri,lojcod,ArtigoPeT,ArtigoPRI,Versao,UltimaVersao,Terminal)
select distinct 'DNHPS','002',codigo,codigo,0,0,'T06' from POSPET_DOCS5LNH 
where idTerminal='t06' and CodeERPInt='' and codigo<>'>' and codigo not in (select artigopet from Artigos where terminal='t06')


/*=====================================================================================================
       VALIDAÇÕES     
=====================================================================================================*/
-- 1. VALIDAR CODIGOS DE ARTIGOS NAS LINHAS
SELECT DISTINCT CodeERPInt,codigo FROM PTM..POSPET_DOCS5LNH
WHERE codigo <> CodeERPInt
    AND idTerminal='T06'

-- 2 VALIDAR ARTIGOS PRESENTES EM LINHAS MAS NÃO ESTÃO NO PRIMAVERA
SELECT L.codigo,L.CodeERPInt,L.designacao, A.Artigo, A.Descricao
FROM PTM..POSPET_DOCS5LNH L
LEFT JOIN PRIDNHPS..Artigo A
        ON L.CodeERPInt = A.Artigo
WHERE L.idTerminal = 'T06'
    --AND L.CodeERPInt = ''
    AND L.codigo <> '>'
    AND A.Artigo IS NULL
    AND L.CodeERPInt NOT IN (SELECT Artigo FROM PRIDNHPS..Artigo)


-- 3 VERIFICAR QUANTIDADE DE DOCUMENTOS A SINCRONIZAR NO TERMINAL
SELECT D.idLoja, D.idTerminal, T.Terminalnome,D.TPDOC,COUNT(no_doc) AS DOC_RESTANTES
FROM POSPET_DOCS5 D
INNER JOIN Terminais T
        ON D.idTerminal=T.TerminalID
LEFT JOIN PriMovim1 M
        ON D.idLoja=M.mvloj
        AND D.idTerminal=M.TerminalID
        AND D.no_doc=M.mvnum
WHERE M.mvnum IS NULL
    --AND serie='2026'

GROUP BY
    D.idLoja
    , D.idTerminal
    , T.Terminalnome
    , D.TPDOC
-- 4. VERIFICAR QUANTIDADES DE DOCUMENTOS DO TIPO 0 (DOCUMENTOS NAO IDENTIFICADOS)
SELECT idLoja,idTerminal, COUNT(no_doc) AS QUANTIDADE
FROM POSPET_DOCS5
WHERE TPDOC = 0
--AND idTerminal = 't16'
GROUP BY 
    idLoja,
    idTerminal 

ORDER BY d__doc_ DESC