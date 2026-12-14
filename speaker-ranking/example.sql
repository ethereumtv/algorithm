-- Self-contained PostgreSQL example for speaker ranking v1.
\set ON_ERROR_STOP on
begin;
create temporary table topics (
  id int primary key, slug text unique, parent_id int references topics
);
create temporary table items (
  id int primary key, published boolean, primary_topic_id int references topics
);
create temporary table contributors (
  id int primary key, name text, slug text unique
);
create temporary table item_topics (
  item_id int references items, topic_id int references topics,
  primary key (item_id, topic_id)
);
create temporary table item_contributors (
  item_id int references items, contributor_id int references contributors,
  primary key (item_id, contributor_id)
);

insert into topics values
  (1, 'privacy', null), (2, 'payments', 1), (3, 'transfers', 2),
  (4, 'protocol', null);
insert into items values
  (1, true, 1), (2, true, 3), (3, true, 1), (4, true, 4),
  (5, true, null), (6, true, 4), (7, false, 1),
  (8, true, 4), (9, true, 4);
insert into items select n, true, 4 from generate_series(10, 29) n;
-- Several qualifying tags add nothing to a primary match, and earn at most
-- one point on a tag-only recording. Item 7 is an unpublished match.
insert into item_topics values
  (1, 1), (1, 2), (4, 2), (4, 3), (5, 3), (7, 1), (8, 1), (9, 2);
insert into contributors values
  (1, 'Mira', 'mira'), (2, 'Zara', 'zara'), (3, 'Ada', 'ada'),
  (4, 'Bea', 'bea'), (5, 'Sam', 'sam-b'), (6, 'Sam', 'sam-a'),
  (7, 'Other', 'other'), (8, 'Zed', 'zed'), (9, 'Ali', 'ali');
insert into item_contributors values
  (1, 1), (2, 1), (3, 1), (4, 1), (5, 1), (6, 1), (7, 1),
  (2, 2), (3, 2), (6, 2), (10, 2), (11, 2),
  (4, 3), (5, 3), (6, 3), (8, 3), (9, 3),
  (4, 4), (5, 4), (6, 4), (8, 4), (9, 4),
  (3, 5), (3, 6), (6, 7), (7, 7), (4, 8), (4, 9);
-- Both scores display as 0.18. Zed ranks above Ali before rounding.
insert into item_contributors select n, 8 from generate_series(10, 28) n;
insert into item_contributors select n, 9 from generate_series(10, 29) n;

\set topic privacy
\ir ranking.sql
select position, slug, primary_matches, tag_only, matches, total, points,
       round(score, 2) as score
from speaker_ranking_v1
order by position;

do $$
begin
  if (select array_agg(slug order by position) from speaker_ranking_v1)
      is distinct from array['mira','zara','ada','bea','sam-a','sam-b','zed','ali'] then
    raise exception 'Unexpected eligibility, precision or tie order';
  end if;
  if not exists (
    select 1 from speaker_ranking_v1
    where slug = 'mira' and primary_matches = 3 and tag_only = 2
      and matches = 5 and total = 6 and points = 8 and score = 2
  ) then
    raise exception 'Unexpected counts or score for Mira';
  end if;
  if (select count(*) from speaker_ranking_v1
      where slug in ('ada','zara') and total = 5 and points = 4) <> 2 then
    raise exception 'Expected Ada and Zara to tie';
  end if;
end $$;
rollback;
