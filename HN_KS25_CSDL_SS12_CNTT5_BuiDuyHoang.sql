drop database StudentDB ;
CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');


  -- Phần a 
-- c1
create view ViewStudentBasic as
select s.StudentID ,s.FullName , d.DeptName 
from Student s
join Department d
on s.DeptID = d.DeptID ;
-- c2
create index idxFullName on Student(FullName );
-- c3
drop procedure GetStudentsIT
delimiter //
create procedure GetStudentsIT()
begin 
	select s.*, d.DeptName
    from Student s 
    join Department d 
    on s.DeptID = d.DeptID
    where d.DeptName = 'Information Technology';
end //
delimiter ;
call GetStudentsIT();

  -- khá 
-- c4
-- a
create view ViewStudentCountByDept  as
select d.DeptName , count(s.StudentID) as TotalStudents 
from Department d
join Student s on s.DeptID = d.DeptID
group by  d.DeptID ;
-- b
select *
from ViewStudentCountByDept
where TotalStudents in (select max(TotalStudents) as TotalStudents
						from ViewStudentCountByDept
                        );

-- c5
-- a
delimiter //
create procedure GetTopScoreStudent (in varCourseID  varchar(6))
begin 
	select s.FullName , e.Score 
    from Student s
    join Enrollment e
    on e.StudentID , s.StudentID
    where e.Score in (select max(Score) 
					from Enrollment
                    where varCourseID =CourseID );
end //
delimiter ;

call GetTopScoreStudent('C00001');

  -- phần c
-- c6
-- a
create view ViewITEnrollmentDB as
select e.StudentID, e.CourseID, e.Score
from Enrollment e
join Student s on e.StudentID = s.StudentID
where s.DeptID = 'IT' and e.CourseID = 'C00001'
with check option;

-- b
delimiter //
create procedure UpdateScoreITDB (
	in varStudentID varchar(6), 
    inout inoutNewScore decimal(4,2)
)
begin
	if inoutNewScore > 10 then
		set inoutNewScore = 10;
	end if;
	update ViewITEnrollmentDB
	set Score = inoutNewScore
	where StudentID = varStudentID;
end //
delimiter ;

-- c
set @myScore = 12;
call UpdateScoreITDB('S00001', @myScore);
select @myScore as NewScore;
select * from ViewITEnrollmentDB;