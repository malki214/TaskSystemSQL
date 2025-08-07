use TasksSystem
--10
--פרוצדורה המציגה סיכום משימות לפי סטטוסים
go
create proc tasksByStatuses
as
declare @stasuses nvarchar(100)=''
select @stasuses+='['+statusName+'],' 
from Statuses
set @stasuses = left(@stasuses,len(@stasuses)-1)

declare @quary nvarchar(max) = 
'select *
from (select statusName,userName
	  from users join Tasks on users.userId = Tasks.doId
	  join Statuses on statuses.statusID = Tasks.[status]) as subQuery
pivot(
	count(statusName)
	for statusName in('+@stasuses+')
)as p'
exec (@quary)

exec tasksByStatuses

--11
--פונקציית שליפת משימות למשתמש
alter function selectTasks(@userName nvarchar(50),@passWord nvarchar(50))
returns @tbl table(taskId int,createDate date,taskContent nvarchar(40),
				   creatorId int,doId int,[status] int,
				   changeDate date,parentTaskId int,mark nvarchar(3))
as
begin
	declare @id int = dbo.recognitionUser(@userName,@passWord)
	if @id=0
		insert into @tbl (taskContent)
		values ('user name not exists')
	else if @id=-1
		insert into @tbl (taskContent)
		values ('error password')
	else
	insert into @tbl
	select *,(case 
				when [status]=3 then 'v'
				when [status]=4 then 'x'
				when DATEDIFF(month, createDate, GETDATE())>3 then '!!!'
				when DATEDIFF(month, createDate, GETDATE())>1 then '!'
				else '-'
			  end) as mark
	from Tasks
	where doId = @id
	return
end

select *
from dbo.selectTasks('Sara Levi','fjsadldf')
select *
from dbo.selectTasks('I','dffdg')
select *
from dbo.selectTasks('Reuven','asdu')
select *
from dbo.selectTasks('Reuven Reuveni','asduj')
