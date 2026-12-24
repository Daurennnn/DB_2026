# Bookings demo

Code used while working with the PostgreSQL
[demo database](https://postgrespro.com/community/demodb), which models airline
bookings, tickets and flights.

| Where | What goes there |
| --- | --- |
| [`changes/`](changes/) | Scripts that change existing tables or data |
| [`functions/`](functions/) | `create function` scripts, including trigger functions (empty for now) |
| [`procedures/`](procedures/) | `create procedure` scripts (empty for now) |
| [`views/`](views/) | `create view` scripts (empty for now) |
| [`practice_tasks/`](practice_tasks/) | Practice queries that only read data |

## Changes

Listed in the order they were applied. Each one is meant to run once.

| # | Script | What it does |
| --- | --- | --- |
| 1 | [`normalize_passenger_relation.sql`](changes/normalize_passenger_relation.sql) | Moves passengers from `tickets` into their own `passengers` table with an integer id, then rebuilds `tickets` to reference it |

Some table names in the scripts have no schema, so run this first in the same session:

```sql
set search_path to bookings, public;
```

**Change 1 drops and replaces `bookings.tickets`.** Make a backup, or be ready to
reload the demo database.

## Practice tasks

| Script | What it does |
| --- | --- |
| [`airplane_occupancy.sql`](practice_tasks/airplane_occupancy.sql) | Share of seats taken on each flight, showing the 10 emptiest flights that have boarding passes |
