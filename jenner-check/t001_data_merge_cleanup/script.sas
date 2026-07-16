/* ------------------------------------------------------------------------
   Adapted from DA6223_Final_project_V1.sas (Data_Merging + Data Standardization
   nodes, lines 301-385) - Olympic-Trends-Future-Projections-A-Data-Driven-
   Analysis-for-2028-Olympics-using-SAS

   The original script reads work.olympic_results, work.olympic_hosts and
   work.olympic_athletes, tables built upstream in the author's SAS
   Enterprise Guide project from Kaggle's Olympic Games Medals dataset.
   Those tables aren't in the repo, so this bundle seeds small mock
   versions with the same columns via DATALINES, then runs the author's
   join / filter / country-name cleanup / gender-classification /
   medal-scoring logic unmodified.
   ------------------------------------------------------------------------ */

data olympic_results;
    length country_3_letter_code $3 country_name $50 discipline_title $40
           event_title $60 medal_type $10 participant_type $10
           athlete_full_name $40 athlete_url $60 slug_game $20;
    infile datalines dlm='|' dsd missover;
    input country_3_letter_code $ country_name $ discipline_title $
          event_title $ medal_type $ participant_type $
          athlete_full_name $ rank_position slug_game $;
    if athlete_full_name ne '' then
        athlete_url = catt('/athletes/', translate(lowcase(athlete_full_name), '-', ' '));
    else athlete_url = '';
    datalines;
USA|United States|Swimming|100m Freestyle Women|GOLD|Athlete|Kate Miller|1|tokyo-2020
USA|United States|Swimming|100m Freestyle Women|SILVER|Athlete|Amy Bishop|2|tokyo-2020
CHN|China|Table Tennis|Singles Men|GOLD|Athlete|Wei Zhang|1|tokyo-2020
FRA|France|Judo|-73kg Men|BRONZE|Athlete|Luc Bernard|3|tokyo-2020
ROC|ROC|Rhythmic Gymnastics|Group All-Around Women|GOLD|Athlete|Anna Volkova|1|tokyo-2020
GBR|Great Britain|Athletics|4x100m Relay Mixed|SILVER|Team||2|tokyo-2020
GER|German Democratic Republic(Germany)|Cycling|Team Sprint Men||Athlete|Jan Fischer|8|tokyo-2020
USA|United States|Basketball|Team Men|GOLD|Team||1|rio-2016
CHN|China|Diving|10m Platform Women|GOLD|Athlete|Wei Zhang|1|rio-2016
AUS|Australia|Swimming|200m IM Men|BRONZE|Athlete|Tom Reilly|3|rio-2016
;
run;

data olympic_hosts;
    length game_slug $20 game_location $30 game_name $30 game_season $10;
    infile datalines dlm='|';
    input game_slug $ game_location $ game_name $ game_season $ game_year;
    datalines;
tokyo-2020|Tokyo, Japan|2020 Summer Olympics|Summer|2020
rio-2016|Rio de Janeiro, Brazil|2016 Summer Olympics|Summer|2016
;
run;

data olympic_athletes;
    length athlete_url $60;
    infile datalines dlm='|';
    input athlete_url $ games_participations first_game $ athlete_year_birth athlete_medals;
    datalines;
/athletes/kate-miller|2|rio-2016|1996|3
/athletes/amy-bishop|1|tokyo-2020|1998|1
/athletes/wei-zhang|3|rio-2016|1994|5
/athletes/luc-bernard|1|tokyo-2020|1997|1
/athletes/anna-volkova|2|tokyo-2020|1999|2
/athletes/jan-fischer|1|tokyo-2020|1995|0
/athletes/tom-reilly|2|rio-2016|1993|2
;
run;

/* ---- Data_Merging node, lines 301-326 (unmodified logic) ---- */
proc sql;
create table Olympics_results_1 as
select country_3_letter_code, country_name,discipline_title,
event_title,medal_type,participant_type,athlete_full_name, athlete_url, rank_position,slug_game
from work.olympic_results;
quit;

proc sql;
    create table joined_table as
    select r.*,
           h.game_location, h.game_name, h.game_season, h.game_year
    from work.Olympics_results_1 as r
    left join work.olympic_hosts as h
    on strip(r.slug_game) = strip(h.game_slug);
quit;

proc sql;
create table master_joined_table as
select joined_table.*,
olympic_athletes.games_participations,olympic_athletes.first_game,
olympic_athletes.athlete_year_birth,
olympic_athletes.athlete_medals
from work.joined_table as joined_table
left join work.olympic_athletes as olympic_athletes
on joined_table.athlete_url=olympic_athletes.athlete_url;
quit;


data filtered_table;
    set work.master_joined_table;
    if 2000 <= game_year <= 2020 and game_season = 'Summer';
run;

data master_table_updated;
    set work.filtered_table;
    if country_name = 'Democratic Republic of Congo' then country_name = 'Congo';
	if country_name = 'German Democratic Republic(Germany)' then country_name = 'Germany';
	if country_name = 'Federal Republic of Germany' then country_name = 'Germany';
	if country_name = 'ROC' then country_name = 'Russia';
    if country_name = 'Olympic Athletes from Russia' then country_name = 'Russia';
	if country_name = 'Russian Federation' then country_name = 'Russia';
	if country_name = 'People''s Republic of China' then country_name = 'China';
	if country_name = 'Republic of Korea' then country_name = 'Korea';
	if country_name = 'Korea Team' then country_name = 'Korea';
	if country_name = 'Democratic People''s Republic of Korea' then country_name = 'Korea';
run;


proc sql;
    create table updated_master_table as
    select *,
        case
            when lowcase(event_title) like '%women%' or
                 lowcase(event_title) like '%woman%' or
                 lowcase(event_title) like '%ladies%' then 'Female'
            when lowcase(event_title) like '%men%' or
                 lowcase(event_title) like '%man%' then 'Male'
            else 'Mixed Team'
        end as gender
    from master_table_updated;
quit;

proc sql;
    alter table work.updated_master_table
    add medal_count num;

    update work.updated_master_table
    set medal_count = case
                          when medal_type is not null then 1
                          else 0
                      end;
quit;

proc sql;
    alter table work.updated_master_table
    add medal_points num;

    update work.updated_master_table
    set medal_points = case
                          when medal_type = 'GOLD' then 3
                          when medal_type = 'SILVER' then 2
                          when medal_type = 'BRONZE' then 1
                          else 0
                      end;
quit;

title "Updated Master Table (country cleanup + gender + medal scoring)";
proc print data=updated_master_table noobs;
    var country_name discipline_title event_title medal_type gender medal_count medal_points game_year;
run;
