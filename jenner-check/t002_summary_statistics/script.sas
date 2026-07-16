/* ------------------------------------------------------------------------
   Adapted from DA6223_Final_project_V1.sas ("Summary Statistics" node,
   lines 397-454) - Olympic-Trends-Future-Projections-A-Data-Driven-
   Analysis-for-2028-Olympics-using-SAS

   The original node runs PROC SORT + PROC MEANS on
   WORK.UPDATED_MASTER_TABLE (the joined/cleaned master table built earlier
   in the project) to get athlete birth-year statistics by game_year within
   gender. That table isn't in the repo, so this bundle seeds a small mock
   with the same three columns the node actually touches
   (athlete_year_birth, game_year, gender), then runs the author's
   PROC SORT + PROC MEANS step unmodified.
   ------------------------------------------------------------------------ */

data updated_master_table;
    length gender $10;
    infile datalines dlm='|' dsd;
    input athlete_year_birth game_year gender $;
    datalines;
1996|2016|Female
1998|2020|Female
1994|2016|Male
1994|2020|Male
1997|2020|Male
1999|2020|Female
1995|2020|Male
1993|2016|Male
1992|2012|Female
1990|2012|Male
1989|2008|Male
1991|2008|Female
;
run;

/* -------------------------------------------------------------------
   Sort data set WORK.UPDATED_MASTER_TABLE (verbatim from the node)
   ------------------------------------------------------------------- */
PROC SORT
	DATA=WORK.UPDATED_MASTER_TABLE(KEEP=athlete_year_birth game_year gender)
	OUT=WORK.SORTTempTableSorted
	;
	BY gender;
RUN;
/* -------------------------------------------------------------------
   Run the Means Procedure (verbatim from the node)
   ------------------------------------------------------------------- */
TITLE;
TITLE1 "Summary Statistics";
TITLE2 "Results";
PROC MEANS DATA=WORK.SORTTempTableSorted
	FW=12
	PRINTALLTYPES
	CHARTYPE
	NWAY
	VARDEF=DF
		MEAN
		STD
		MIN
		MAX
		N
		NMISS	;
	VAR athlete_year_birth;
	CLASS game_year /	ORDER=UNFORMATTED ASCENDING;
	BY gender;

RUN;
TITLE; FOOTNOTE;
