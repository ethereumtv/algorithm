-- Self-contained PostgreSQL example for Start here on podcast pages, v1.
\set ON_ERROR_STOP on
begin;
create temporary table shows (id int primary key, name text);
-- Published episodes only.
create temporary table episodes (
  id int primary key, show_id int references shows, title text, topic text,
  published_on date, duration_seconds int, playable boolean,
  views int, likes int
);
create temporary table credits (
  episode_id int references episodes, person_id int,
  primary key (episode_id, person_id)
);

insert into shows values (1, 'Block by Block'), (2, 'Nine Lives');
-- Forty ordinary weekly episodes: 1,000 views, 30 likes, one host (person 1)
-- and a new guest each time.
insert into episodes
  select n, 1, 'Episode ' || n, 'Protocol', date '2026-12-01' - (40 - n) * 7,
         3600, true, 1000, 30
  from generate_series(1, 40) n;
insert into credits select n, 1 from generate_series(1, 40) n;
insert into credits select n, 100 + n from generate_series(1, 40) n;

-- The hit: eight times the usual views.
update episodes set title = 'The hit', views = 8000, likes = 240 where id = 34;
-- Same guest as the hit, so it cannot sit beside it.
update episodes set title = 'The hit, part two', views = 7000, likes = 210 where id = 36;
update credits set person_id = 134 where episode_id = 36 and person_id = 136;
-- The best of the rest, but on the same topic as the hit.
update episodes set title = 'Same topic', views = 5000, likes = 150 where id = 32;
-- Another topic, above 60% of that score.
update episodes set title = 'Another topic', topic = 'Privacy',
  views = 4000, likes = 120 where id = 30;
-- Each of these would win on views, and each is left out.
update episodes set title = 'Our 2027 price prediction', views = 9000, likes = 270 where id = 33;
update episodes set title = 'Trailer', duration_seconds = 90, views = 9000, likes = 270 where id = 35;
update episodes set title = 'Taken down', playable = false, views = 9000, likes = 270 where id = 31;
update episodes set title = 'Out this week', views = 9000, likes = 270 where id = 40;
-- An old favorite: the most views of all, three years back.
insert into episodes values
  (41, 1, 'Old favorite', 'DeFi', '2023-12-01', 3600, true, 90000, 2700);
insert into credits values (41, 1), (41, 141);
-- Nine episodes are not enough for a pair.
insert into episodes
  select 100 + n, 2, 'Life ' || n, 'Protocol', date '2026-12-01' - n * 7,
         3600, true, 1000 * n, 30
  from generate_series(1, 9) n;
insert into credits select 100 + n, 2 from generate_series(1, 9) n;

\set today 2026-12-05
\ir podcasts.sql
select p.show, p.position, e.title, e.topic, round(p.score::numeric, 2) as score
from start_here_podcasts_v1 p
join episodes e on e.id = p.episode_id
order by p.show, p.position;

do $$
begin
  if (select array_agg(episode_id order by position) from start_here_podcasts_v1)
      is distinct from array[34, 30] then
    raise exception 'Expected The hit, then Another topic';
  end if;
  -- Below 60% of the best episode left, another topic no longer comes first.
  update episodes set views = 2000, likes = 60 where id = 30;
  if (select array_agg(episode_id order by position) from start_here_podcasts_v1)
      is distinct from array[34, 32] then
    raise exception 'Expected The hit, then Same topic';
  end if;
end $$;
rollback;
