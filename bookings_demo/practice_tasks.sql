-- 1. Empty seats per flight
with cabin_size as (
	select ap.airplane_code, count(*) as size
	from airplanes ap
	join seats s on ap.airplane_code = s.airplane_code
	group by ap.airplane_code
), places_occ as (
	select f.flight_id, count(*) as occ
	from boarding_passes bp
	join flights f on f.flight_id = bp.flight_id
	group by f.flight_id
), flight_airplane as (
	select f.flight_id, r.airplane_code
	from flights f
	join routes r on r.route_no = f.route_no
		and r.validity @> f.scheduled_departure
)
select fap.flight_id, po.occ::decimal / cs.size::decimal
from flight_airplane fap
join places_occ po on po.flight_id = fap.flight_id
join cabin_size cs on cs.airplane_code = fap.airplane_code
order by po.occ::decimal / cs.size::decimal
limit 10;
	
