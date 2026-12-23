# Start here

Some pages on [Ethereum TV](https://ethereumtv.co/) open with one or two
recordings under the heading **Start here**. This is how they are chosen.

- [Podcasts](#podcasts): two episodes, chosen by a score.
- [Speakers](#speakers): one recording, usually their newest solo talk.
- [Events and communities](#events-and-communities): the first recording in the
  list.

## Podcasts

A podcast with hundreds of episodes gives a newcomer no clue where to begin.
The newest episode is often a routine one. The most viewed is often years old:
on 23 December 2026, the most viewed Bankless episode in our archive was from
February 2021.

So we ask a different question. Which recent episodes did much better than
this show's episodes usually did at the time?

For every podcast with at least ten published episodes, we pick two, and pick
again every week. Recorded community calls don't count as episodes. If one of
the two can no longer be played on Ethereum TV, we hide both and choose a new
pair within about a day.

No one picks these episodes by hand. Sponsorships, follower counts and activity
on Ethereum TV play no part.

### Which episodes qualify

An episode has to:

- run between 15 minutes and 3 hours
- be at least a week old
- have a date, a view count and at least one credited speaker
- still be playable on Ethereum TV
- have a title that isn't a market call. Phrases such as "price prediction",
  "bull run" and "buy the dip" rule an episode out. The full list is in the
  [query](podcasts.sql).

If at least two qualifying episodes came out in the two years up to the show's
newest episode, we look only at those two years. We count back from the newest
episode, not from today, so a show that has ended is treated the same way.

### The score

```text
score = popularity × recency × likes
```

**Popularity** is the episode's views divided by the show's typical views at the
time, up to a limit of 8. Typical means the median of 31 episodes in a row: this
one, the 15 before it and the 15 after it. Near the start or end of a show, we
use its first or last 31. A shorter show uses all of its episodes. Episodes that
can't be picked themselves, such as very short ones, still count here.

A show's audience grows and shrinks. Comparing an episode with its neighbors
means a hit from a quiet year can compete with one from a busy year. The limit
of 8 keeps one viral episode from holding its place forever. Typical views never
count as less than 50, because tiny numbers make ordinary episodes look like
hits.

**Recency** halves the score for every year between the episode and the show's
newest one. An episode from a year earlier needs twice the popularity to keep up.

**Likes** nudge the result. We take the episode's likes per view, divide by the
show's median and take the square root. The result stays between 0.5 and 1.25, so
likes can never make a hit on their own. When YouTube shows no likes, they change
nothing. Above 15 likes per 100 views, this part is 0.5, because a rate that high
is rare enough to distrust: 9 of the 10,108 episodes we checked had one.

### The second episode

The highest score comes first. The second episode is there to show another side
of the podcast, so two more rules apply:

1. **A different guest.** It can't share a guest with the first, unless every
   other qualifying episode does. A guest is anyone credited who isn't a host. A
   host is anyone credited on at least a fifth of the episodes, and on no fewer
   than three. An episode with only hosts counts as different.
2. **A different topic, if it is good enough.** We take the best episode left
   whose main [topic](https://github.com/ethereumtv/taxonomy) differs from the
   first one's, as long as it scores at least 60% of the best episode left.
   Otherwise the best episode left wins.

If fewer than two episodes qualify, the page has no Start here.

### A real example

These were the strongest Bankless episodes on 23 December 2026. Numbers are
rounded.

| Episode | Topic | Views | Typical | Popularity | Recency | Likes | Score |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| BitMine Is About to Own 5% of ETH, with Tom Lee | RWA | 103,100 | 8,713 | 8.00 | 0.82 | 0.76 | **4.95** |
| Michael Saylor's Master Plan | RWA | 95,201 | 5,960 | 8.00 | 0.63 | 0.91 | **4.64** |
| AI Is Destroying Every Moat Except Bitcoin, with Jordi Visser | DeFi | 45,516 | 6,015 | 7.57 | 0.65 | 0.91 | **4.47** |

Tom Lee's episode has the highest score, so it comes first. Its popularity would
be 11.8 without the limit.

Michael Saylor's is the best episode left, but it has the same main topic as the
first. Jordi Visser's is about something else and easily clears 60% of 4.64,
which is 2.78. It takes the second place.

### Try it

Run this from the root of the repository against a scratch PostgreSQL database.
The [example](example.sql) builds a made-up podcast in temporary tables, runs the
[query](podcasts.sql), checks the result and rolls everything back.

```bash
psql -X -v ON_ERROR_STOP=1 "$DATABASE_URL" -f start-here/example.sql
```

The query follows the same rules as Ethereum TV. We ran both on the same copy of
our podcast data, and they chose the same 50 episodes for 25 shows.

### Limits

- Views and likes come from YouTube. We can't see people who listen in a podcast
  app.
- Views measure interest, not quality. A strong title or thumbnail helps an
  episode here, as it does on YouTube.
- A new episode is still collecting views while its neighbors have had longer, so
  the newest ones can score too low for a while.
- The title filter is a short list of English phrases. It misses some market
  calls and can rule out a good episode.
- A missing speaker credit or a wrong topic can change the second pick.
- We chose the numbers by hand and checked the results show by show. They are
  opinions, and we expect to adjust them.

## Speakers

A speaker's page opens with their newest solo talk: a recording listed as a talk,
with no one else credited. If there isn't one, it opens with their newest
recording of any kind.

When you choose a topic, we apply the same rule to the recordings with that main
topic or, if there are none, to the ones tagged with it. Searching, sorting or
choosing a year changes the list below, not this recording.

A speaker with only one recording simply shows that one.

An editor can also set the recording by hand. So far we have done that for one
speaker, Vitalik Buterin, whose page opens with a talk on the state of Ethereum
privacy. If you choose a topic that doesn't cover it, the usual rule applies.

## Events and communities

These pages show the first recording in the list below, so it changes with the
filters and the order you choose. There is no score. It appears on the first page
of a list with at least two recordings. Event pages leave it out while they
feature a livestream or an upcoming call.

## Tell us where it's wrong

If a podcast opens on the wrong episode, [open an
issue](https://github.com/ethereumtv/algorithm/issues) with the show, the episode
you would choose and why.
