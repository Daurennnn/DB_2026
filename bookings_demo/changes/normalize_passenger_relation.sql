-- # this code is used to create a new table with passengers and replace textual id of passengers with integer id
create table passengers (
	passenger_id bigint generated always as identity primary key,
	passenger_code varchar(16) not null unique,
	passenger_name text not null
);

-- # migrate passengers from bookings.tickets to bookings.passengers
insert into passengers (passenger_code, passenger_name)
select distinct on (passenger_id) passenger_id, passenger_name
from tickets
order by passenger_id, ticket_no;

select * from passengers
limit 10;

-- # replace tickets table. in new table index is integer

-- READ COMMITTED good for table creation (no copies created - DDL locks with ACCESS EXLUSIVE MODE)
-- ACCESS EXCLUSIVE blocks other transactions from reading, writing
begin; 
-- new tickets can be inserted during copy (updates are not inserted to new table)
-- => source table should be locked from concurrent updates

lock table bookings.tickets in SHARE MODE; -- other session only read table tickets

create table bookings.tickets_new as
select
	t.ticket_no,
	t.book_ref,
	p.passenger_id,
	t.outbound
from tickets t
join passengers p on t.passenger_id = p.passenger_code;

alter table bookings.tickets_new
	alter column ticket_no set not null,
	alter column book_ref set not null,
	alter column passenger_id set not null,
	alter column outbound set not null,
	add primary key (ticket_no),
	add constraint fk_tickets_book_ref
		foreign key (book_ref) references bookings.bookings (book_ref)
			on delete no action,
	add constraint fk_tickets_passenger_id
		foreign key (passenger_id) references bookings.passengers (passenger_id)
			on delete no action;

create index idx_tickets_passenger_id on tickets_new(passenger_id);

savepoint tickets_new_created;


alter table bookings.segments
drop constraint segments_ticket_no_fkey;

drop table bookings.tickets;

savepoint old_table_removed;


alter table bookings.tickets_new
	rename to tickets;

alter table bookings.segments
	add constraint segments_ticket_no_fkey
		foreign key (ticket_no) references tickets (ticket_no)
			on delete set null;

savepoint fkey_restored;

select * from tickets
limit 10;

commit;


