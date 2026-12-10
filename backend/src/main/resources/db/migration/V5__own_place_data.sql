set local lock_timeout = '5s';

alter table catalog_restaurant
    drop column rating,
    drop column review_count;

alter table catalog_restaurant rename column closed_reason to status_reason;

update catalog_restaurant
set address = null, phone = null, website = null, price_level = null, updated_at = now()
where source is not null;

delete from catalog_opening_hours h
using catalog_restaurant r
where h.restaurant_id = r.id and r.source is not null;

alter table ingestion_place drop column record;

update ingestion_place
set place = place - array ['address', 'phone', 'website', 'price_level', 'rating', 'review_count', 'hours'];
