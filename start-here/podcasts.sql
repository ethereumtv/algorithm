-- Start here for podcasts, v1. Set the psql variable today to a date.
-- Inputs: published shows, their published episodes (no community calls) and
-- the people credited on them. The example supplies all three.
create or replace temporary view start_here_podcasts_v1 as
with
-- Shows with ten or more published episodes.
eligible_show as (
  select show_id from episodes group by show_id having count(*) >= 10
),
-- Every dated episode with a view count, in the order they came out.
ep as (
  select e.*,
         coalesce(e.likes, 0)::float8 / greatest(e.views, 1) as like_rate,
         row_number() over (partition by e.show_id order by e.published_on, e.id) as rn,
         count(*) over (partition by e.show_id) as n,
         (max(e.published_on) over (partition by e.show_id) - e.published_on)
           / 365.25 as age
  from episodes e
  join eligible_show using (show_id)
  where e.published_on is not null and e.views is not null
),
stats as (
  select show_id,
         array_agg(views::float8 order by rn) as views,
         percentile_cont(0.5) within group (order by like_rate)
           filter (where like_rate > 0) as like_median
  from ep
  group by show_id
),
-- Credited on a fifth of the episodes, and on three at least: a host.
hosts as (
  select ep.show_id, c.person_id
  from ep join credits c on c.episode_id = ep.id
  group by ep.show_id, c.person_id, ep.n
  having count(*) >= greatest(3, 0.2 * ep.n)
),
-- Everyone else credited on an episode is a guest.
guests as (
  select ep.id,
         coalesce(array_agg(c.person_id) filter (where h.person_id is null), '{}') as guests
  from ep
  join credits c on c.episode_id = ep.id
  left join hosts h on h.show_id = ep.show_id and h.person_id = c.person_id
  group by ep.id
),
scored as (
  select ep.id, ep.show_id, ep.topic, ep.age, g.guests,
         -- Popularity: views against the 31 episodes around this one.
         least(ep.views / greatest(typical.views, 50), 8)
         -- Recency: half for every year before the show's newest episode.
         * power(0.5::float8, ep.age::float8)
         -- Likes: a small nudge up or down.
         * case
             when ep.like_rate > 0.15 then 0.5
             when ep.like_rate = 0 or s.like_median is null then 1
             else greatest(0.5, least(1.25, sqrt(ep.like_rate / s.like_median)))
           end as score
  from ep
  join stats s using (show_id)
  join guests g on g.id = ep.id
  cross join lateral (
    select greatest(1, least(ep.rn - 15, ep.n - 30))::int as first
  ) w
  cross join lateral (
    select percentile_cont(0.5) within group (order by v) as views
    from unnest(s.views[w.first : w.first + 30]) v
  ) typical
  where ep.duration_seconds between 15 * 60 and 3 * 60 * 60
    and ep.playable
    and ep.published_on <= :'today'::date - 7
    and ep.title !~* '(bull (market|run|thesis)|bear market|alt ?season|price (prediction|target)|to own this|great entry|undervalued|huge catalysts|trade crypto|better investment|\$\d+k|massive upside|buy (now|the dip)|get rich|predictions\M)'
),
-- The last two years of the show, unless that leaves fewer than two.
pool as (
  select *
  from (
    select scored.*,
           count(*) filter (where age <= 2) over (partition by show_id) as recent
    from scored
  ) x
  where recent < 2 or age <= 2
),
first_pick as (
  select distinct on (show_id) * from pool order by show_id, score desc, id
),
-- Another guest whenever there is one.
rest as (
  select *
  from (
    select p.*,
           p.topic is distinct from f.topic as other_topic,
           not p.guests && f.guests as other_guest,
           bool_or(not p.guests && f.guests) over (partition by p.show_id)
             as any_other_guest
    from pool p
    join first_pick f on f.show_id = p.show_id and f.id <> p.id
  ) x
  where other_guest or not any_other_guest
),
-- Another topic when it scores at least 60% of the best episode left.
second_pick as (
  select distinct on (show_id) *
  from (
    select rest.*, max(score) over (partition by show_id) as best from rest
  ) x
  order by show_id, (other_topic and score >= 0.6 * best) desc, score desc, id
)
-- A show with only one suitable episode gets none.
select s.name as show, pick.position, pick.id as episode_id, pick.score
from first_pick f
join second_pick p using (show_id)
join shows s on s.id = f.show_id
cross join lateral (
  values (1, f.id, f.score), (2, p.id, p.score)
) pick(position, id, score);
