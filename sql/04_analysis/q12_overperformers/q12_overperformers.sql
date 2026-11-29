-- Q12: Overperformers: which teams score more than the market implied?
-- Tier 3 (context story)
-- Reads from: dbo.vw_game (one row per game)
--
-- Question: who beats what their team's spread implies?
--
-- Definition of "overperform" (team version):
--   A team overperforms when it scores more points than the market implied.
--   Implied points come from the over/under and the spread together, because
--   a spread alone says who should win and by how much, not how many points
--   either team scores:
--     implied home points    = (over_under - home_spread) / 2
--     implied visitor points = (over_under + home_spread) / 2
--   (home_spread is negative when the home team is favored; the two implied
--    totals always add up to the over/under. These are derived numbers, not
--    quoted team totals.)
--   residual = points scored - implied points (positive = scored more than
--   the market implied).
--
-- Why implied points and not the cover margin:
--   The margin (points scored minus points allowed, against the spread)
--   includes the team's defense. This case study is about offensive
--   production, so implied points scored isolates the offense.
--
-- Notes:
--  * Home and visitor sides are stacked with UNION ALL, so each team has one
--    row per game. The formulas depend on the Vegas favorite, not on where
--    the game was played, so they also hold for relocated and neutral-site
--    games.
--  * Games with no spread are excluded (NULL home_spread or over_under).
--    [Add the number of games excluded. Q8 suggested about 3, which would
--    leave about 817 games and 1,634 team-games.]
--  * Residuals stay unrounded until the final SELECT. AVG(1.0 * pts_scored)
--    avoids integer averaging (the scores are whole-number columns).
--  * se_residual = STDEV(residual) / SQRT(games): the wobble in a team's
--    average residual. luck_zone_flag marks a team 'beyond luck zone' only if
--    its average residual is more than twice that away from zero; otherwise
--    the result can't be separated from chance.
--  * With 96 team-seasons, about 5 would pass that test by luck alone (1 in
--    20), so a few flagged teams are not evidence by themselves.
--  * Each team-season is only about 17 games (more with playoff games), so
--    the SEs are wide. Teams with fewer playoff games have fewer rows; the
--    games column shows it.
--  * residual_vs_league = a team's average residual minus the league-wide
--    average for that season. 2020 games scored about 1.3 points above their
--    totals on average (Q10), so a team at that level in 2020 is simply
--    average. luck_zone_flag uses the raw residual, since the definition is
--    "beats what the market implied".
--  * Ranking is within each season (RANK, highest residual = 1). All 32 teams
--    are shown, so there is no top-10 filter.
--  * Persistence check: prev_season_residual comes from LAG over each team's
--    seasons (NULL for 2019). same_sign_as_prev is 1 if the team was on the
--    same side of zero in both seasons. There are 64 comparisons (32 teams x
--    2 season pairs); a share between about 37% and 63% is inside the luck
--    zone, so only a clearly higher share would point to something persistent.
--    [Add the share of same-sign pairs here.]
--  * Playoff games are included. Whether the Over_Under and spread are
--    opening or closing lines isn't stated in the data, and no odds are
--    included, so nothing here measures betting returns.
--  * Sanity checks: the average residual across all team-games should be
--    about half of Q10's pooled average error (about +0.23), and by season
--    about +0.25 (2019), +0.65 (2020) and -0.17 (2021). Expected row count is
--    96 (32 teams x 3 seasons).

USE NFL_offensive_fantasy_analysis;
GO

WITH team_games AS (
    -- One row per team per game: home side, then visitor side
    SELECT season, game_id, home_team AS team,
           home_score                        AS pts_scored,
           (over_under - home_spread) / 2.0  AS implied_pts
    FROM dbo.vw_game
    WHERE over_under IS NOT NULL AND home_spread IS NOT NULL

    UNION ALL

    SELECT season, game_id, vis_team,
           vis_score,
           (over_under + home_spread) / 2.0
    FROM dbo.vw_game
    WHERE over_under IS NOT NULL AND home_spread IS NOT NULL
),
residuals AS (
    SELECT *, pts_scored - implied_pts AS residual      -- positive = scored more than the market implied
    FROM team_games
),
team_season AS (
    SELECT
        season, team,
        COUNT(*)                                 AS games,
        AVG(1.0 * pts_scored)                    AS avg_pts_scored,
        AVG(implied_pts)                         AS avg_implied_pts,
        AVG(residual)                            AS avg_residual,
        STDEV(residual) / SQRT(COUNT(*))         AS se_residual
    FROM residuals
    GROUP BY season, team
),
ranked AS (
    SELECT *,
        RANK() OVER (PARTITION BY season ORDER BY avg_residual DESC)      AS season_rank,
        LAG(avg_residual) OVER (PARTITION BY team ORDER BY season)        AS prev_season_residual,
        avg_residual - AVG(avg_residual) OVER (PARTITION BY season)       AS residual_vs_league
    FROM team_season
)
SELECT
    season, season_rank, team, games,
    CAST(avg_pts_scored   AS decimal(5,2)) AS avg_pts_scored,
    CAST(avg_implied_pts  AS decimal(5,2)) AS avg_implied_pts,
    CAST(avg_residual     AS decimal(5,2)) AS avg_residual,
    CAST(se_residual      AS decimal(5,2)) AS se_residual,
    CASE WHEN ABS(avg_residual) > 2 * se_residual
         THEN 'beyond luck zone' ELSE 'within luck zone' END AS luck_zone_flag,
    CAST(residual_vs_league AS decimal(5,2)) AS residual_vs_league,
    CAST(prev_season_residual AS decimal(5,2)) AS prev_season_residual,
    CASE WHEN prev_season_residual IS NULL THEN NULL
         WHEN SIGN(avg_residual) = SIGN(prev_season_residual) THEN 1 ELSE 0 END AS same_sign_as_prev
FROM ranked
ORDER BY season, season_rank;