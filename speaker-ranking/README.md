# Speaker ranking v1

When you select a topic in the [speaker directory](https://ethereumtv.co/speakers),
**Most relevant** favors people with a track record on that subject. A recording
about the topic carries twice the weight of one that includes it as a tag.

## What counts

A speaker qualifies with at least one matching published recording. Count
each recording once per credited speaker, including interviews and panels.
A panel with four speakers gives each person one appearance.

Follow the home parent of each [topic](https://github.com/ethereumtv/taxonomy)
to its top level. A subtopic listed under a second parent still counts toward
its home topic only. For each recording, use the first rule that applies.

| Match with the selected topic | Points |
| --- | ---: |
| Its primary topic matches, with or without matching tags | 2 |
| Only its tags match, even if several match | 1 |
| Neither matches | 0 |

The count on the card is the number of matching recordings. For example, a
primary match and two tag-only matches give **3 recordings** and **4 points**.
Views, followers, portraits, sponsorships and editorial preferences carry no weight.

## How we order speakers

```text
points = 2 × primary matches + tag-only matches
score  = points ÷ √(all published recordings by this speaker + 10)
```

The denominator accounts for how much of a speaker's work covers the topic.
At equal points, the more focused catalog comes first. The square root limits
the penalty for also speaking about other subjects. Adding 10 dampens the
advantage a small catalog can get from a single appearance.

Sort by score from highest to lowest, before rounding. For equal scores, prefer
more primary matches, then sort by display name and finally by profile slug,
both ascending in the database's default collation. A slug is the last part
of the speaker's profile URL.

This rule applies only to **Most relevant** with one topic selected.
**Most talks** uses the total across all topics. **A to Z** uses the display
name. The [related-content model](../README.md#related-content) ranks
recordings separately.

## Worked example

Mira has six published recordings. Three have Privacy as the primary topic,
two others carry Privacy tags, and one is unrelated. Her card shows five
Privacy recordings. She earns eight points and scores **8 ÷ √16 = 2**.

Zara has two primary matches in five recordings. Ada has four tag-only matches
in five. Both earn four points and score **4 ÷ √15**, so Zara comes first on
the primary-match tie-break.

These are fictional speakers. To see the same rule on a larger catalog, here
are three examples from Ethereum TV's public Privacy data on 14 December 2026.
The scores are rounded for display. Counts change as recordings, credits and
tags change.

| Speaker | Primary | Tag only | Matches | All | Points | Score |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Anna Rose | 178 | 53 | 231 | 344 | 409 | 21.74 |
| Kobi Gurkan | 44 | 2 | 46 | 53 | 90 | 11.34 |
| Barry Whitehat | 20 | 6 | 26 | 31 | 46 | 7.18 |

## Try it locally

Run the following command from the repository root against a scratch PostgreSQL
database. The [example](example.sql) creates temporary tables, runs the
[reference query](ranking.sql), prints the results, checks the ordering and
rolls back. It needs no Ethereum TV data or extensions.

```bash
psql -X -v ON_ERROR_STOP=1 "$DATABASE_URL" -f speaker-ranking/example.sql
```

To adapt the query, set the psql variable `topic` to one top-level slug and
supply the five relations defined at the start of the example. The query
creates a session-local view. Read it with `ORDER BY position`.

## Limits

The score reflects the recordings and credits available here. A host and a
guest both get credit for an episode. Missing tags can hide relevant work,
and an unrelated appearance can lower a speaker's score. Use this ranking to
find recordings on a subject. It cannot establish someone's expertise.
