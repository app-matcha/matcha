update lists_list
set badge_slug = case
    when badge_slug like '%asian%' then 'asian'
    when badge_slug like '%sushi%' then 'sushi'
    when badge_slug like '%italian%' then 'italian'
    when badge_slug like '%old-school%' then 'old-school'
    when badge_slug like '%petiscos%' then 'petiscos'
    when badge_slug like '%tasting%' then 'tasting'
    when badge_slug like '%cais%' then 'cais'
    when badge_slug like '%principe%' then 'principe'
    else badge_slug
end
where badge_slug is not null;
