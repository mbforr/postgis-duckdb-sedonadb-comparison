-- Correct each geometry
-- Add 4326 and 3857
-- Add index for each

alter table TABLE_NAME
add column geom_4326 geometry, 
add column geom_3857 geometry;

update TABLE_NAME
set geom_4326 = st_transform(st_makevalid(geom), 4326),
geom_3857 = st_transform(st_makevalid(geom), 3857);

create index geom_3857_idx_TABLE_NAME on
TABLE_NAME using gist(geom_3857);

create index geom_4326_idx_TABLE_NAME on
TABLE_NAME using gist(geom_4326);

--Join

select 
count(a.bin) as building_count,
b.neighborhood  
from nyc_neighborhoods b
join nyc_building_footprints a
on st_intersects(st_makevalid(a.geom), st_makevalid(b.geom))
group by b.neighborhood   

--DWithin

select 
count(a.bin) as building_count,
b.unitid  
from nyc_fire_hydrants b
join nyc_building_footprints a
on st_dwithin(
    a.geom_3857,
    b.geom_3857,
    200)
group by b.unitid  

--Area Weighted Interpolation

select
b.bin,                            
sum(
    a.population * (
        st_area(
            st_intersection(st_buffer(st_transform(b.geom, 3857), 800), st_transform(a.geom, 3857))
        ) / st_area(st_transform(a.geom, 3857))
    )
) as pop 
from nys_2021_census_block_groups a
join nyc_building_footprints b
on st_intersects(a.geom, b.geom)   
group by b.bin 

--KNN

select 
a.bin as building_id,
b.unitid as hydrant_id,
b.distance
from nyc_building_footprints a
cross join lateral (
	select
		unitid,
		st_distance(a.geom_3857, geom_3857) as distance,
		row_number() over() as ranking
	from
		nyc_fire_hydrants
	order by
	a.geom <-> geom
	limit 5
) b
