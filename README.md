# NFL-fantasy-analysis-using-SQL
What Really Drives NFL Offensive Production?

A SQL Server (T-SQL) analysis of three NFL seasons (2019-2021) for a fantasy-football media site. The editor's question was not "who scored the most" but why players and teams over- or under-perform, and how much Vegas lines, weather and venue really matter.

Data: a Kaggle dataset of about 20,000 player-game rows (820 games, 1,020 players, 32 teams, 69 columns) covering box scores, advanced stats, fantasy points, and game context (score, roof, surface, weather, spread, over/under). Playoff games are included.

What's here: a cleaned star-schema model, 12 analysis queries with their results, and a short write-up per question. The five findings below are the strongest ones.

How to read the numbers

Every comparison in this project was checked against the noise in the data. A gap is treated as real only if it is bigger than about twice its standard error (SE), roughly the size a difference would reach by luck 1 time in 20. Where a result falls inside that "luck zone", the write-ups say so and don't claim a finding. This is a rule of thumb, not proof, and several results below are labeled "suggestive" for that reason.

Five findings
**1. Underdogs pass more because favorites run more, not because underdogs throw more**

Question: how does the pass/run mix change for 7+ point favorites vs 7+ point underdogs? (Q8)

Pass rate rose from 54.5% for favorites to 59.0% for underdogs, a 4.4-point gap against a threshold of about 1.8. But pass attempts per game were flat (34.6 vs 34.5), while rush attempts fell from 28.7 to 24.0.

So what: team rushing volume depends on the spread. A running back on a heavy favorite plays for an offense that runs about 4.7 more times per game than one on a heavy underdog. The data does not support "underdogs throw more" as a volume claim.

Query | Results | Full write-up

**2. The wind penalty on passing starts at 10 mph, not 15**
Question: does yards per pass attempt fall once the wind passes about 15 mph? (Q9)

Across 567 outdoor games, yards per attempt was flat from calm to 5-9 mph (7.14 and 7.25), then fell to 6.79 at 10-14 mph, a gap beyond the noise. The 15+ mph bucket (6.72) was no worse than 10-14. Completion percentage also fell by about 2 points from 10 mph.

So what: the common 15 mph rule of thumb sets the line too high. The effect is modest (about 0.4 to 0.5 yards per attempt) and is an association across venues, not a proven cause.

Query | Results | Full write-up

**3. Outdoor games score least, and roofed games run above their totals**

Questions: how does fantasy scoring vary by roof type (Q3), and does the over/under hold up (Q10)?

Outdoor games had the lowest average fantasy points (DraftKings, offense only) in all four position groups. That gap is beyond the noise for WRs and for QBs against closed-roof retractable games, but not for RBs or TEs. QBs averaged about 1.4 more points indoors than in open air. In Q10, dome and closed-roof retractable games finished above their over/under (+1.90 and +3.12 points on average), while outdoor games finished slightly below (-0.34).

So what: roofed games help passers most, and the betting market looks to have under-priced roofed scoring. Treat the Q10 part as suggestive: it is one of 13 groups tested, and the over rate (53.6% roofed vs 46.7% outdoor) fell just short of the luck-zone threshold.

Q3 write-up | Q10 write-up

**4. No team reliably beats what the market implies**

Question: who beats what their team's spread implies? (Q12)

Implied points per team come from the over/under and the spread together. Only 3 of 96 team-seasons scored far enough above or below their implied points to clear the luck-zone test, against about 5 expected by luck alone. Only 30 of 64 teams stayed on the same side of zero from one season to the next (46.9%).

So what: claims that a given offense "always outscores its number" aren't supported. A team's implied total is a reasonable baseline for its offense, as long as it is compared with that season's league-wide scoring level.

Query | Results | Full write-up

**5. The "most volatile" WRs are mostly low-floor receivers**

Question: which WRs have the biggest boom/bust swings? (Q11)

Among the 30 most volatile WR-seasons (50+ targets, 8+ games), 52% of games were busts (under 5 DraftKings points) and only 8% were booms (20 or more). Four of the 30 averaged more than 10 points per game. Marquez Valdes-Scantling is the one name in the top 10 in all three seasons.

So what: read the volatility index together with average points, because on its own it flags receivers who rarely scored much. The order within each list is mostly noise, so the groups matter more than the exact ranks.

Query | Results | Full write-up

All 12 analysis questions
#	Question	Technique
Q1	Top 10 QBs per season by passing yards and TDs	RANK() with PARTITION BY season
Q2	Home vs away fantasy production	Conditional aggregation
Q3	Fantasy production by roof type	Grouping, standard error
Q4	Top RBs per season by fantasy points per game	CTEs, RANK(), minimum-games filter
Q5	4-game rolling average of fantasy points	AVG() OVER with a ROWS BETWEEN frame
Q6	Target share per player per game	SUM() OVER (PARTITION BY game_id, team)
Q7	Receiver efficiency and QB yards per attempt leaders	Rate stats from season totals
Q8	Game script: pass/run mix by spread	Two-stage aggregation, CASE buckets
Q9	Wind and passing efficiency	Game-level aggregation, buckets
Q10	Does the over/under hold up?	CROSS APPLY (VALUES ...) for several splits
Q11	Boom/bust index for WRs	Standard deviation, coefficient of variation
Q12	Overperformers vs the spread	UNION ALL, LAG, implied totals
Repository structure
sql/
├── 01_load/            import of nfl_offensive_stats.csv into a staging table
├── 02_clean/           view_cleaning.sql (cleaning view: trimmed text, position groups, dates, spreads)
├── 03_model/           star schema and the two analysis views
│   ├── 01_dim_team.sql
│   ├── 02_dim_game.sql
│   ├── 03_dim_player.sql
│   ├── 04_fact_player_game.sql
│   ├── 05_vw_player_game.sql
│   ├── 06_vw_game.sql
│   └── erd_star_schema.md
└── 04_analysis/        one folder per question (q01 to q12): query, results CSV, write-up

Run order:

01_load: load the CSV into dbo.nfl_offensive_stats_master.
02_clean: create the cleaning view dbo.vw_player_game.
03_model, scripts 01 to 04, in order. These build and populate the dimension and fact tables from the cleaning view.
03_model/05_vw_player_game.sql and 06_vw_game.sql. Script 05 redefines vw_player_game on top of the star schema, so it must run after the tables are populated. Script 06 creates vw_game.
04_analysis: the queries can be run in any order. Each starts with USE NFL_offensive_fantasy_analysis;.

The schema is documented in erd_star_schema.md.

Key data-cleaning decisions
Text and positions: trailing spaces were trimmed (for example grass and grass  were two surfaces), and messy position labels were collapsed into QB, RB, WR, TE, FB and Other.
Dates and seasons: game_date was converted from text, and January and February games were assigned to the previous season.
Spreads: the Vegas line is never positive in the source, so it was converted into each team's own signed spread (negative means favored). Games with no usable line have a NULL spread.
Weather: temperature, humidity and wind are set to NULL unless the roof is outdoors, because the source fills in a default (72 degrees for more than half the rows) when the roof is closed. This means open-roof retractable games also have no wind reading.
Fantasy scoring: DraftKings points are used throughout, and the offense-only off_dkp (not total_dkp) to leave out return-touchdown points.
Limitations
Three seasons only, with playoff games included, so team and player samples are small (about 17 games per season).
The data doesn't say whether the Vegas lines are opening or closing lines and it has no odds, so nothing here measures betting returns.
Results are associations across stadiums, teams and games, not proven causes, and many groups were tested, so a few "significant" results would be expected by luck alone.
Where a result falls inside the luck zone, the write-ups say so instead of claiming a finding.
.




   
