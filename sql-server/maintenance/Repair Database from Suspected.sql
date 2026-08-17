DBCC CHECKDB ('priblutek') WITH NO_INFOMSGS, ALL_ERRORMSGS

EXEC sp_resetstatus 'priblutek';
ALTER DATABASE priblutek SET EMERGENCY
DBCC checkdb('priblutek')
ALTER DATABASE priblutek SET SINGLE_USER WITH ROLLBACK IMMEDIATE
DBCC CheckDB ('priblutek', REPAIR_ALLOW_DATA_LOSS)
ALTER DATABASE priblutek SET MULTI_USER

select * from master..sysdatabases



USE MASTER
declare
	@isql varchar(2000),
	@dbname varchar(64)
	
	declare c1 cursor for select name from master..sysdatabases where status='33048' --name not in ('master','model','msdb','tempdb')
	open c1
	fetch next from c1 into @dbname
	While @@fetch_status <> -1
		begin
		select @isql =
			'
			EXEC sp_resetstatus ''@dbname'';
			ALTER DATABaSE @dbname SET EMERGENCY;
			DBCC checkdb(''@dbname'')
			ALTER DATABASE @dbname SET SINGLE_USER WITH ROLLBACK IMMEDIATE
			DBCC CheckDB (''@dbname'', REPAIR_ALLOW_DATA_LOSS)
			ALTER DATABASE @dbname SET MULTI_USER
			'

		select @isql = replace(@isql,'@dbname',@dbname)
		print @isql
		exec(@isql)
		--select @isql = 'ALTER DATABASE @dbname SET EMERGENCY'
		--select @isql = replace(@isql,'@dbname',@dbname)
		--print @isql
		--exec(@isql)
		--select @isql='ALTER DATABASE @dbname SET SINGLE_USER WITH ROLLBACK IMMEDIATE'
		--select @isql = replace(@isql,'@dbname',@dbname)
		--print @isql
		--exec(@isql)
		--select @isql='DBCC CheckDB (''@dbname'', REPAIR_ALLOW_DATA_LOSS)'
		--select @isql = replace(@isql,'@dbname',@dbname)
		--print @isql
		--exec(@isql)
		--select @isql='ALTER DATABASE @dbname SET MULTI_USER'
		--select @isql = replace(@isql,'@dbname',@dbname)
		--print @isql
		--exec(@isql)

		fetch next from c1 into @dbname
		end
	close c1
	deallocate c1