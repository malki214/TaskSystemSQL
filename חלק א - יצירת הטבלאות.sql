
create database TasksSystem
use TasksSystem

create table Users(
userId int primary key identity (1,1),
userName nvarchar(30) not null,
[passWord] nvarchar(20) not null,
managerId int foreign key references Users (userId)
)
alter table Users
add constraint passWord_unique unique ([passWord])

create table Statuses(
statusID int primary key identity (1,1),
statusName nvarchar(20) not null
)

create table Tasks(
taskId int primary key identity (1,1),
createDate date not null,
taskContent nvarchar(40) not null,
creatorId int foreign key references Users (userId) not null,
doId int foreign key references Users (userId) not null,
[status] int foreign key references Statuses (statusId) not null,
changeDate date not null,
parentTaskId int foreign key references Tasks (taskId),
)
