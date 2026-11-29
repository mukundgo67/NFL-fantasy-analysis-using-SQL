# Q12: Overperformers. Which teams score more than the market implied?

**Question:** Who beats what their team's spread implies?

**Short answer:** No team reliably did. Over three seasons, only 3 of 96 team-seasons scored far enough above or below their implied points to clear the luck-zone test, which is fewer than the roughly 5 that luck alone would produce. The differences between teams are about as large as chance would create, and a team's result in one season told us almost nothing about the next (30 of 64 teams stayed on the same side of zero).

**Definition of "overperform" (team version):** A team overperforms when it scores more points than the market implied. A spread alone says who should win and by how much, not how many points either team scores, so implied points combine the spread with the over/under:
- implied home points = (over/under - home spread) / 2
- implied visitor points = (over/under + home spread) / 2

(The home spread is negative when the home team is favored, and the two implied totals always add up to the over/under.) The residual for a team-game is points scored minus implied points, so a positive number means the team scored more than the market implied. I used implied points scored and not the cover margin because the margin includes the team's defense, and this case study is about offensive production.

**Method:** One row per game from `vw_game`, with the home and visitor sides stacked so each team has one row per game. Games with no spread were excluded (3 games, or 6 team-games), which leaves 817 games and 1,634 team-games. Residuals were averaged per team and season, and the standard error (SE) of each average is the standard deviation of the residuals divided by the square root of the games. A team is flagged "beyond luck zone" if its average residual is more than twice its SE away from zero. Seasons 2019-2021 are shown separately, and playoff games are included.

**Files:** [`q12_overperformers.sql`](q12_overperformers.sql) produced [`q12_results.csv`](q12_results.csv) (96 rows, one per team per season).

## Results

**By season (weighted by games, calculated from the results file)**

| Season | Team-games | Avg points scored | Avg implied points | Avg residual | Teams beyond luck zone |
|---|---|---|---|---|---|
| 2019 | 532 | 22.84 | 22.60 | +0.25 | 1 (BAL) |
| 2020 | 532 | 24.79 | 24.12 | +0.67 | 0 |
| 2021 | 570 | 23.03 | 23.20 | -0.17 | 2 (NYG, JAX) |

**The three teams beyond the luck zone**

| Season | Team | Games | Avg residual | SE | Distance from zero in SEs |
|---|---|---|---|---|---|
| 2019 | BAL | 17 | +6.29 | 3.09 | 2.0 |
| 2021 | NYG | 17 | -3.69 | 1.75 | 2.1 |
| 2021 | JAX | 17 | -4.57 | 1.63 | 2.8 |

**Top and bottom three each season (average residual, with SE in brackets)**

| Season | Highest | Lowest |
|---|---|---|
| 2019 | BAL +6.29 (3.09), SFO +5.04 (2.63), TAM +4.80 (2.59) | CHI -3.45 (2.09), PIT -3.11 (1.73), LVR -2.45 (2.24) |
| 2020 | BUF +4.36 (2.72), TAM +4.01 (2.21), GNB +3.83 (2.29) | NYG -2.70 (1.88) and NYJ -2.70 (2.44), NWE -2.00 (2.75) |
| 2021 | NWE +3.26 (2.53), DAL +3.18 (3.02), CIN +2.93 (1.77) | JAX -4.57 (1.63), NYG -3.69 (1.75), ATL -3.10 (2.44) |

## Finding 1: Hardly any team cleared the luck-zone test

Three of the 96 team-seasons were beyond twice their SE (BAL in 2019, NYG and JAX in 2021). With 96 teams tested at that standard, about 5 would clear it by luck alone, so three is not more than chance would produce. BAL and NYG only just make it (2.0 and 2.1 times their SE). JAX in 2021 is the strongest result, at about 2.8 times its SE, but a result that extreme would still show up somewhere among 96 teams by luck roughly 4 times in 10 (a rough estimate).

## Finding 2: Team-to-team differences are about the size of luck

Typical SEs were about 2.2 to 2.3 points per team-season. If every team had exactly the same true ability to beat its number, team averages would still spread out by about that much from luck alone. The actual spread across teams (the standard deviation of the 32 team averages) was 2.35 in 2019, 1.90 in 2020 and 2.01 in 2021. That is not bigger than luck would produce, so the data gives no sign that some teams were systematically better or worse than the market expected.

## Finding 3: A team's result doesn't carry over to the next season

Of 64 team comparisons (32 teams across two season pairs), 30 kept the same sign, or 46.9%: 16 of 32 from 2019 to 2020 and 14 of 32 from 2020 to 2021. A share between about 37% and 63% is inside the luck zone for 64 comparisons. The correlation between a team's residual in one season and the next is about +0.12, against noise of roughly 0.13 for 64 pairs, so it is indistinguishable from zero. New England is a good illustration: it was 30th in 2020 (-2.00) and 1st in 2021 (+3.26).

## Finding 4: Six teams stayed on one side of zero all three seasons

DAL, MIN and TAM were above zero in all three seasons, and CAR, JAX and LAR were below zero in all three. If each season were a coin flip, about 8 of 32 teams would be expected to do this (25% of teams), so six is not unusual. The two with the largest gaps are Jacksonville (-1.64, -1.44, -4.57) and Dallas (+1.19, +1.32, +3.18), but only JAX in 2021 is beyond the luck zone. Tampa Bay's residuals shrank each year (+4.80, +4.01, +1.30).

## Finding 5: The market tracked each season's scoring level

The average residuals of +0.25, +0.67 and -0.17 are half of Q10's average game errors (+0.49, +1.30 and -0.33), as they should be, since a game's two implied totals add up to the over/under. The league-wide +0.67 in 2020 is why the results file has a `residual_vs_league` column: a team at +0.67 that season was simply average. For example, Buffalo's raw +4.36 in 2020 is +3.74 above the league's average that year.

## What this means for the editor

- Using a team's implied total as the baseline for its offense is reasonable. No team showed a reliable edge over it across three seasons.
- Claims that a given offense "always outscores its number" aren't supported. The most extreme single seasons (BAL in 2019, JAX in 2021) are one-year results that barely clear the test, and the next season looked different in most cases.
- Each season has its own scoring environment, so compare a team's residual with that season's league average, as `residual_vs_league` does.
- This file measures teams, not players. It does not show whether individual players beat what their team's spread implies.

## Caveats

- **Implied points are derived.** They are calculated from the over/under and the spread and are not quoted team totals. The data doesn't say whether the lines are opening or closing lines, and it has no odds, so nothing here measures betting returns.
- **Small samples per team.** Each team-season has 15 to 21 games (playoff games add games, and games with no spread were dropped), so each SE is wide.
- **Many comparisons.** With 96 team-seasons, about 1 in 20 would clear the test by luck, so a flagged team is not evidence by itself.
- **Rule of thumb.** "Beyond luck zone" uses twice the SE as a rough guide and is not proof.
- **Derived figures.** The season averages, the spread across teams, the correlation and the three-season sign counts were calculated from the rows of the results file, not from a separate query.
- **Ties.** RANK gives tied teams the same position (NYG and NYJ in 2020).
