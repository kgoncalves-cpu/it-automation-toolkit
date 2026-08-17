
IF EXISTS(SELECT id FROM sysobjects WHERE OBJECT_NAME(id) = 'FindAndReplace' AND xtype = 'P')

DROP PROCEDURE [dbo].[FindAndReplace]   

GO  

CREATE PROCEDURE [dbo].[FindAndReplace] (    

      @find       VARCHAR(500),     -- keyword to be found   

      @replace    VARCHAR(500)      -- replacement word  

)    

AS         

      SET NOCOUNT ON  

      DECLARE @cmdDrop    NVARCHAR(MAX)  

      DECLARE @cmdCreate  NVARCHAR(MAX)   

      DECLARE @error      INT       

      DECLARE @changes  INT     

      DECLARE @object_id  INT   

      DECLARE @name       SYSNAME  

      DECLARE @definition NVARCHAR(MAX)   

      DECLARE @type       CHAR(2)   

      DECLARE @checksum0 INT  

      DECLARE @checksum1 INT   

      SET     @error      = 0  

      SET     @changes    = 0  

      -- cursor over types found (procedures, triggers, functions, views, ...)  

      DECLARE mycur CURSOR STATIC FORWARD_ONLY FOR   

            SELECT m.[object_id], o.[name], m.[definition], o.[type]   

            FROM sys.objects o 

            INNER JOIN sys.sql_modules m     

            ON m.[object_id] = o.[object_id] AND o.[type] IN ('P', 'TF', 'TR','V','FN') 

            WHERE o.[name] <> 'FindAndReplace'   

            AND m.[definition] LIKE '%' + @find + '%' 

            AND m.[definition] NOT LIKE '%@NomePriempre%'

            AND (select count(*) from sys.databases where name = @replace) = 1 

      OPEN mycur         

      FETCH NEXT FROM mycur INTO @object_id, @name, @definition, @type  

      -- begin trans  

      BEGIN TRAN    

      -- begin cursor    

      WHILE @@fetch_status = 0 BEGIN  

            --SET @cmdCreate = CAST(REPLACE(CAST(@definition AS NVARCHAR(MAX)),@find,@replace) AS NTEXT) 

            SET @cmdCreate = REPLACE(@definition,@find,@replace) 

            SET @checksum0 = CHECKSUM(@definition)  

            SET @checksum1 = CHECKSUM(@cmdCreate)  

            IF @checksum0 <> @checksum1 BEGIN 

                  SET @changes = @changes + 1  

                  PRINT '(' + @type + ') ' + @name   

                  SET @cmdDrop = CASE @type  

                        WHEN 'P'    THEN N'DROP PROCEDURE [dbo].[' + @name + N']'   

                        WHEN 'TF'   THEN N'DROP FUNCTION [dbo].[' + @name + N']' 

                        WHEN 'TR'   THEN N'DROP TRIGGER [dbo].[' + @name + N']'  

                        WHEN 'V'    THEN N'DROP VIEW [dbo].[' + @name + N']'    

                        WHEN 'FN'   THEN N'DROP FUNCTION [dbo].[' + @name + N']'   

                  END        

                  --PRINT @cmdDrop    

                  EXEC sp_executesql @cmdDrop    

                  IF @@ERROR <> 0 SET @error = @@ERROR  

                  --PRINT @cmdCreate        

                  EXEC sp_executesql @cmdCreate   

                  IF @@ERROR <> 0 SET @error = @@ERROR  

            END ELSE BEGIN        

                  PRINT 'No match found: ' + @name  

            END                         

            FETCH NEXT FROM mycur INTO @object_id, @name, @definition, @type  

      END    

      CLOSE mycur   

      DEALLOCATE mycur    

      -- valida collation

      IF ( (select collation_name from sys.databases where name = db_name()) = (select collation_name from sys.databases where name = 'master'))

       BEGIN PRINT 'COLLATION CERTA'    END

         ELSE BEGIN PRINT '############ COLLATION ERRADA ############'  END 

      --indica se bd @replace existe

      IF((select count(*) from sys.databases where name = @replace) <> 1 ) BEGIN PRINT '############ ' + @replace + '  NÃO EXISTE ############ ' END

      -- commit trans    

      IF @error = 0     

      BEGIN       

             COMMIT TRAN   

            PRINT CAST(@changes AS VARCHAR(MAX)) + ' changes commited.'  

      END   

      ELSE      

      BEGIN        

            ROLLBACK TRAN      

            PRINT CAST(@changes AS VARCHAR(MAX)) + ' changes rolled back because of errors found.' 

      END      

GO         

exec FindAndReplace 'PRIEMPRE_Imobilizado', 'PRIEMPRE'