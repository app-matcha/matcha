insert into catalog_tag (kind, slug, label)
values ('dietary', 'vegetarian', 'Vegetarian'),
       ('dietary', 'vegan', 'Vegan'),
       ('dietary', 'gluten-free', 'Gluten-free')
on conflict do nothing;
