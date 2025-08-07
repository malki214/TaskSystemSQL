use TasksSystem
--1
--פונקצייה לזיהוי משתמש
alter function recognitionUser (@userName nvarchar(50),@passWord nvarchar(30)) returns int
as
begin
if @userName not in (select userName from Users) 
	return 0
if @passWord != (select [passWord] from Users where userName=@userName)
	return -1
return (select userId from Users where userName=@userName)
end

print dbo.recognitionUser('Reuven Reuveni','asdu')
print dbo.recognitionUser('ראובן','asdu')
print dbo.recognitionUser('Reuven Reuveni','asd')

--2
--פונקצייה לשליפת עובדים כפופים
go
create function employees (@id int) returns table
as
return
with a
as
	(select userId, userName
	 from Users
	 where userId = @id
	 union all
	 select u.userId, u.userName
	 from Users u join a on u.managerId = a.userId
	 )
select *
from a
where userId != @id

select * from dbo.employees(4)

--3
--פונקציה לשליפת משימה וכל תתי המשימות שלה
go
create function subTasks (@id int) returns table
as
return
with a
as
	(select taskId, taskContent
	 from Tasks
	 where taskId = @id
	 union all
	 select t.taskId, t.taskContent
	 from Tasks t join a on t.parentTaskId = a.taskId
	 )
select *
from a

select *
from dbo.subTasks(1)

--4
--פונקציה לשליפת אבות משימה
alter function parentTask (@id int) returns table
as
return
with a
as
	(select taskId, taskContent,parentTaskId
	 from Tasks
	 where taskId = @id
	 union all
	 select t.taskId, t.taskContent,t.parentTaskId
	 from Tasks t join a on t.taskId = a.parentTaskId
	 )
select taskId,taskContent
from a

select *
from dbo.parentTask(12)

