use TasksSystem
--5
--פרוצדורת שינוי סטטוס משימה
create proc changeaStatus @taskID int,@statusID int
as
	update Tasks
	set [status] = @statusID,changeDate = getdate()
	where taskId = @taskID

exec changeaStatus 20,4

--6
--טריגר עדכון סטטוס משימה
go
create trigger upStatus
on Tasks
after update 
as
begin
	declare @parentId int = (select parentTaskId from inserted)
	if update([status])
	and (select [status] from inserted) = 3
	and 3 = all (select [status]
				 from Tasks
				 where parentTaskId = @parentId)
	exec changeaStatus @parentId , 3
end

exec changeaStatus 12,3

--7
--פרוצדורת הוספה לטבלת משימות
go
create proc addTask @content nvarchar(30),@creator int,@do int,@parent int
as
	if @creator != @do 
	and @do not in (select userId from dbo.employees(@creator))
		throw 100001,'משתמש יכול ליצור משימה רק לו או לכפופים אליו',1
	insert into Tasks
	values (GETDATE(),@content,@creator,@do,1,GETDATE(),@parent)

exec addTask 'ניסוי',6,4,1
exec addTask 'ניסוי',10,12,null