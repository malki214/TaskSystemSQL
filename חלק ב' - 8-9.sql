use TasksSystem
--8
--פרוצדורת הוספת משימות כלליות
alter proc addGeneralTasks @managerId int,@content nvarchar(30),@parentTask int
as
begin try
begin tran
	declare @id int
	declare addGeneralTask cursor for
	select userId
	from Users
	where managerId = @managerId
	open addGeneralTask
	fetch next from addGeneralTask into @id
	while @@FETCH_STATUS=0
	begin
		exec addTask @content,@managerId,@id,@parentTask
		fetch next from addGeneralTask into @id
	end
	close addGeneralTask
	deallocate addGeneralTask
commit
end try
begin catch
	rollback
	close addGeneralTask
	deallocate addGeneralTask
	print 'מספר השגיאה ' + cast(error_number() as varchar(20))
	print 'תוכן השגיאה ' + cast(error_message() as varchar(100))
end catch

exec addTask 'לדאוג שהעובדים יגישו דוחות',10,10,null
exec changeaStatus @@IDENTITY,2
exec addGeneralTasks 10,'להגיש דוח שעות עבודה',@@IDENTITY

--9
--טריגר למחיקת משימות ישנות
go
create trigger deleteOldTasks
on tasks
after insert
as
begin
	delete from Tasks
	where taskId 
	in (select taskId 
	    from (select taskId,ROW_NUMBER() over (order by changeDate desc) as num
		      from tasks
		      where doId = (select doId from inserted)
		      and [status] = 3) as idFromDelete
	    where num > 3)
end

exec addTask 'sey hellow',5,5,null
exec addTask 'sey hellow for yosef',5,5,@@IDENTITY
exec changeaStatus @@IDENTITY,3
exec addTask 'call to yosi',4,5,1
