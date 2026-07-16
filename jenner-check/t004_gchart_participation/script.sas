/* ------------------------------------------------------------------------
   Adapted from DA6223_Final_project_V1.sas ("Bar Chart" node,
   lines 464-533) - Olympic-Trends-Future-Projections-A-Data-Driven-
   Analysis-for-2028-Olympics-using-SAS

   The node builds a view over WORK.UPDATED_MASTER_TABLE and charts gender
   participation by game_year with PROC GCHART (grouped VBAR). That table
   isn't in the repo, so this bundle seeds a small mock with the two
   columns the node actually reads (gender, game_year), then runs the
   author's PROC SQL VIEW + AXIS + PROC GCHART statements unmodified.
   ------------------------------------------------------------------------ */

data updated_master_table;
    length gender $10;
    infile datalines dlm='|' dsd;
    input gender $ game_year;
    datalines;
Female|2016
Female|2016
Male|2016
Male|2016
Female|2020
Female|2020
Male|2020
Male|2020
Mixed Team|2020
Male|2012
Female|2012
Male|2008
;
run;

/* ---- Bar Chart node, lines 481-533 (unmodified logic) ---- */
PROC SQL;
	CREATE VIEW WORK.SORTTempTableSorted AS
		SELECT T.gender, T.game_year
	FROM WORK.UPDATED_MASTER_TABLE as T
;
QUIT;
Axis1
	STYLE=1
	WIDTH=1
	MINOR=NONE
;
Axis2
	STYLE=1
	WIDTH=1
;
TITLE;
TITLE1 "Male/Female Participation from 2000-2020";
PROC GCHART DATA=WORK.SORTTempTableSorted
;
	VBAR
	 gender
 /
	GROUP=game_year
	CLIPREF
		SPACE=0
FRAME	TYPE=FREQ
	COUTLINE=BLACK
	RAXIS=AXIS1
	MAXIS=AXIS2
PATTERNID=MIDPOINT
;
RUN; QUIT;
TITLE; FOOTNOTE;
