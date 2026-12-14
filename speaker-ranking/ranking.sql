-- Speaker ranking v1. Set the psql variable topic to one top-level slug.
-- The example supplies the five input relations and the topic value.
create or replace temporary view speaker_ranking_v1 as
with recursive topic_tree(id) as (
  select id from topics where slug = :'topic' and parent_id is null
  union
  select child.id
  from topics child
  join topic_tree parent on child.parent_id = parent.id
),
recordings as (
  select i.id,
         case
           when i.primary_topic_id in (select id from topic_tree) then 2
           when exists (
             select 1
             from item_topics t
             join topic_tree on topic_tree.id = t.topic_id
             where t.item_id = i.id
           ) then 1
           else 0
         end as points
  from items i
  where i.published
),
counts as (
  select c.contributor_id,
         count(*) as total,
         count(*) filter (where r.points = 2) as primary_matches,
         count(*) filter (where r.points = 1) as tag_only,
         count(*) filter (where r.points > 0) as matches,
         sum(r.points) as points
  from item_contributors c
  join recordings r on r.id = c.item_id
  group by c.contributor_id
  having sum(r.points) > 0
)
select row_number() over (
         -- All scores are positive, so their squares have the same order.
         order by points::numeric * points / (total + 10) desc,
                  primary_matches desc, s.name, s.slug
       ) as position,
       s.name, s.slug, primary_matches, tag_only, matches, total, points,
       points / sqrt(total::numeric + 10) as score
from counts c
join contributors s on s.id = c.contributor_id;
