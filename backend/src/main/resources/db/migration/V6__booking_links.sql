alter table catalog_restaurant
    add column booking_url text check (booking_url like 'https://%');
