-- this logs 1. surname updates 2. deletion and insertion of employee records

drop table employee_surname_audit;
drop table employees;
drop table employee_audit;

create table employee_surname_audit(
	log_id int generated always as identity primary key,
	employee_id int,
	old_surname varchar(50),
	new_surname varchar(50),
	changed_at timestamptz not null default now()
);

create table employees (
	employee_id int generated always as identity primary key,
	first_name varchar(50),
	surname varchar(50)
);

create table employee_audit (
	log_id int generated always as identity primary key,
	old_employee jsonb,
	new_employee jsonb,
	status varchar(50),
	changed_at timestamptz not null default now()
);


create or replace function log_surname_change ()
returns trigger
as
$$
begin
	if old.surname is distinct from new.surname then
		insert into employee_surname_audit(old_surname, new_surname)
		values (old.surname, new.surname);
	end if;
	return new;
end;
$$
language plpgsql;

create or replace trigger trg_employee_surname_audit
after update on employees
for each row
execute function log_surname_change();

create or replace function log_employee()
returns trigger
as
$$
begin
	if tg_op = 'INSERT' then
		insert into employee_audit(new_employee, status)
		values (to_jsonb(new), 'employee added');
		return new;

	elsif tg_op = 'DELETE' then
		insert into employee_audit(old_employee, status)
		values (to_jsonb(old), 'employee removed');
		return old;
		
	end if;
	return null;
end;
$$
language plpgsql;

create or replace trigger trg_employee_audit
after insert or delete on employees
for each row
execute function log_employee();

insert into employees(surname, first_name)
values ('John', 'Pork');

select * from employee_audit;

update employees set surname = 'Michel'
where employee_id = 2;

select * from employee_surname_audit;
