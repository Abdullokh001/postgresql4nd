-- --  TABLES 

-- create table if not exists students (
--     id serial primary key,
--     full_name varchar(100),
--     birth_date date
-- );

-- create table if not exists courses (
--     id serial primary key,
--     course_name varchar(100)
-- );

-- create table if not exists grades (
--     id serial primary key,
--     student_id int references students(id),
--     course_id int references courses(id),
--     grade int
-- );

-- create table if not exists enrollments (
--     id serial primary key,
--     student_id int references students(id),
--     course_id int references courses(id),
--     enrolled_at timestamp default now()
-- );

-- create table if not exists notifications (
--     id serial primary key,
--     student_id int,
--     message text,
--     created_at timestamp default now()
-- );


-- --  1. FUNCTION: talaba yoshini hisoblash 

-- create or replace function get_student_age(p_student_id int)
-- returns int
-- language plpgsql
-- as $$
-- declare
--     age int;
-- begin
--     select extract(year from age(current_date, birth_date))
--     into age
--     from students
--     where id = p_student_id;

--     return age;
-- end;
-- $$;


-- --  2. PROCEDURE: talabalarni kursga qo‘shish 

-- create or replace procedure add_students_to_course(
--     p_course_id int,
--     p_student_ids int[]
-- )
-- language plpgsql
-- as $$
-- declare
--     sid int;
-- begin
--     foreach sid in array p_student_ids loop
--         insert into enrollments(student_id, course_id)
--         values (sid, p_course_id);
--     end loop;
-- end;
-- $$;


-- --  3. TRIGGER: baho pasaysa xabar yuborish 

-- create or replace function notify_if_grade_decreased()
-- returns trigger
-- language plpgsql
-- as $$
-- begin
--     if new.grade < old.grade then
--         insert into notifications(student_id, message)
--         values (new.student_id, 'sizning baho pastlashdi');
--     end if;

--     return new;
-- end;
-- $$;

-- create trigger trg_grade_decrease
-- after update on grades
-- for each row
-- execute function notify_if_grade_decreased();


-- --  4. FUNCTION: talabaning kurs bo‘yicha o‘rtacha bahosi 

-- create or replace function get_student_avg_grade(
--     p_student_id int,
--     p_course_id int
-- )
-- returns numeric
-- language plpgsql
-- as $$
-- declare
--     avg_grade numeric;
-- begin
--     select avg(grade)
--     into avg_grade
--     from grades
--     where student_id = p_student_id
--       and course_id = p_course_id;

--     return avg_grade;
-- end;
-- $$;


-- --  5. TRIGGER: bir kursga ikki marta yozilishning oldini olish 

-- create or replace function prevent_duplicate_enrollment()
-- returns trigger
-- language plpgsql
-- as $$
-- begin
--     if exists (
--         select 1
--         from enrollments
--         where student_id = new.student_id
--           and course_id = new.course_id
--     ) then
--         raise exception 'talaba bu kursga allaqachon yozilgan';
--     end if;

--     return new;
-- end;
-- $$;

-- create trigger trg_prevent_duplicate
-- before insert on enrollments
-- for each row
-- execute function prevent_duplicate_enrollment();


-- --  6. FUNCTION: kursdagi eng yaxshi talabani topish 

-- create or replace function get_best_student_in_course(p_course_id int)
-- returns table (
--     student_name varchar,
--     grade int,
--     enrolled_at timestamp
-- )
-- language plpgsql
-- as $$
-- begin
--     return query
--     select s.full_name, g.grade, e.enrolled_at
--     from grades g
--     join students s on s.id = g.student_id
--     join enrollments e on e.student_id = s.id
--     where g.course_id = p_course_id
--     order by g.grade desc
--     limit 1;
-- end;
-- $$;


-- --7. PROCEDURE: kursdan o‘tgan talabalar soni

-- create or replace procedure count_passed_students(
--     p_course_id int,
--     out passed_count int
-- )
-- language plpgsql
-- as $$
-- begin
--     select count(*)
--     into passed_count
--     from grades
--     where course_id = p_course_id
--       and grade >= 60;
-- end;
-- $$;


-- -- 8. TRIGGER: ro‘yxatga qo‘shilganda xabar yuborish 

-- create or replace function notify_on_enrollment()
-- returns trigger
-- language plpgsql
-- as $$
-- begin
--     insert into notifications(student_id, message)
--     values (
--         new.student_id,
--         'sizning ro‘yxatdan o‘tishingiz muvaffaqiyatli amalga oshdi'
--     );

--     return new;
-- end;
-- $$;

-- create trigger trg_enrollment_notify
-- after insert on enrollments
-- for each row
-- execute function notify_on_enrollment();

