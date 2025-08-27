/* ECON 398 Final Research Project-
 ECON 398- Dr. Pope, Fall 2024- 9/18/2024 */
 cap log close
cd "C:\Users\oliveb\Box\ECON 398"
import delimited "final_table.csv",clear
log using "ECON 398- Final Research Project.log", replace
**cleaning up data 
drop join_count
drop target_fid
**cleaning up missing data
// Replace "NA" with missing values (.) for all variables
// Replace "NA" with missing (.) for string variables
ds, has(type string) // List all string variables
local strvars `r(varlist)' // Save string variables in a macro
** Loop through all string variables
foreach var in `strvars' {
    replace `var' = "" if `var' == "NA" // Replace "NA" with missing
}


replace date = "" if date == "NA"
**converting data on dates to years
gen year_var = cond(real(substr(date, -2, 2)) < 50, 2000 + real(substr(date, -2, 2)), 1900 + real(substr(date, -2, 2)))
drop raw_row_number
rename eqinter20 redline_zone
**creating variable for total population by cencus tract crosswalked zone
**unable to merge data because of the ARCGIS crossover

gen total_pop =0
replace total_pop = 68403 if redline_zone ==1
replace total_pop = 465918 if  redline_zone ==2
replace total_pop = 1865546 if  redline_zone ==3
replace total_pop = 934095 if  redline_zone ==4
**creating black population variable
gen black_pop =0
replace black_pop =8447 if redline_zone==1
replace black_pop =113905 if redline_zone ==2
replace black_pop= 447000 if redline_zone ==3
replace black_pop = 297196 if redline_zone==4
**creating a population variable for white
gen white_pop =0
replace white_pop =46352 if redline_zone==1 
replace white_pop =202942 if redline_zone ==2
replace white_pop= 579196 if redline_zone ==3
replace white_pop = 250471 if redline_zone==4
**hispanic pop
gen hisp_pop =0
replace hisp_pop =7773 if redline_zone==1
replace hisp_pop =90694 if redline_zone ==2
replace hisp_pop= 705314 if redline_zone ==3
replace hisp_pop = 295129 if redline_zone==4
**creating Asian_pop variable
gen asian_pop=0
replace asian_pop =3201 if redline_zone==1
replace asian_pop =40663 if redline_zone ==2
replace asian_pop= 75961 if redline_zone ==3
replace asian_pop = 63372 if redline_zone==4
**other_pop variable
gen other_pop=0
replace other_pop=2630 if redline_zone==1
replace other_pop=17715 if redline_zone ==2
replace other_pop =58074 if redline_zone ==3
replace other_pop =27927 if redline_zone==4
gen percent_black =(black_pop/total_pop) *100
gen percent_white =(white_pop/total_pop) *100
gen percent_hispanic =(hisp_pop/total_pop)*100
tabulate violation 
**recoding categorical variables to quantitive 
gen officer_gender = 0
replace officer_gender=1 if officer_sex=="female"
**converting string to numeric to use as controls
gen sub_race =0 if subject_race =="white"
replace sub_race=1 if subject_race== "black"
replace sub_race=2 if subject_race =="hispanic"
replace sub_race=3 if subject_race =="asian/pacific islander"
**this shows us freq distribution of police stops by race
tab sub_race
**officer race variable
gen police_race =0 if officer_race =="white"
replace police_race=1 if officer_race== "black"
replace police_race=2 if officer_race =="hispanic"
replace police_race=3 if officer_race =="asian/pacific islander"
tab police_race
**search variable
gen police_search =0
replace police_search =1 if search_conducted== "TRUE"
gen zone_pop_sample=0
replace zone_pop_sample =1715 if redline_zone== 1
replace zone_pop_sample =  74512 if redline_zone==2
replace zone_pop_sample =  363705 if redline_zone==3
replace zone_pop_sample = 360830 if redline_zone==4
**Here we're creating a variabke severity to categorize violations by severity 
gen severity = . 
**Note: Make chart  of which violation fits which crime category
replace severity = 5 if strpos(lower(violation), "dui") | strpos(lower(violation), "intoxicated") | strpos(lower(violation), "reckless") | strpos(lower(violation), "homicide") | strpos(lower(violation), "manslaughter") | strpos(lower(violation), "injury") | strpos(lower(violation), "fleeing") | strpos(lower(violation), "eluding") | strpos(lower(violation), "revoked") | strpos(lower(violation), "suspended") | strpos(lower(violation), "unauthorized") | strpos(lower(violation), "drugs") | strpos(lower(violation), "hit and run")
**High-Impact Violations: Endangering others, traffic safety, excessive speeding
replace severity = 4 if strpos(lower(violation), "school") | strpos(lower(violation), "child") | strpos(lower(violation), "speed") | strpos(lower(violation), "excessive") | strpos(lower(violation), "red light") | strpos(lower(violation), "stop sign") | strpos(lower(violation), "failure to yield") | strpos(lower(violation), "phone") | strpos(lower(violation), "device") | strpos(lower(violation), "unsafe lane change") | strpos(lower(violation), "passing on shoulder") | strpos(lower(violation), "road rage")
**Moderate Violations: Minor traffic safety violations, unsafe maneuvers
replace severity = 3 if strpos(lower(violation), "improper") | strpos(lower(violation), "unsafe") | strpos(lower(violation), "illegal turn") | strpos(lower(violation), "failure to signal") | strpos(lower(violation), "tailgating") | strpos(lower(violation), "lane splitting") | strpos(lower(violation), "minor safety") | strpos(lower(violation), "following too closely") | strpos(lower(violation), "failure to maintain control") | strpos(lower(violation), "wrong-way driving")
**Minor Infractions: Administrative or low-risk safety issues
replace severity = 2 if strpos(lower(violation), "expired") | strpos(lower(violation), "registration") | strpos(lower(violation), "plate") | strpos(lower(violation), "equipment") | strpos(lower(violation), "license plate light") | strpos(lower(violation), "insurance") | strpos(lower(violation), "inspection") | strpos(lower(violation), "tinted windows") | strpos(lower(violation), "defective")
**Minimal Impact: Parking and other administrative violations
replace severity = 1 if strpos(lower(violation), "parking") | strpos(lower(violation), "standing") | strpos(lower(violation), "non-moving") | strpos(lower(violation), "meter") | strpos(lower(violation), "administrative") | strpos(lower(violation), "zoning") | strpos(lower(violation), "noise") | strpos(lower(violation), "littering")
tab severity redline_zone
**checking results
tab subject_race severity 
**Creating variable for margianalized 
gen arrest_performed=0
replace arrest_performed =1 if arrest_made=="TRUE"
gen citation =0
replace citation =1 if citation_issued=="TRUE"
gen marginalized = .
replace marginalized = 1 if (sub_race == 1 | sub_race == 2) 
replace marginalized =0 if sub_race==0
tab marginalized
tab redline_zone subject_race

**setting up instrument 
gen redlined=0
replace redlined=1 if redline_zone==4 
sum marginalized redline_zone, detail
**generating per capita variables
**total per capita stops
bysort redline_zone (total_pop): gen stops_per_capita = _N / total_pop
**per capita stops by race
bysort redline_zone sub_race: gen stops_per_capita_race = _N / total_pop
**looking at total stop per zone
gen total_stops_zone = .
bysort redline_zone (redline_zone): replace total_stops_zone = _N
**total arrests by zone
gen total_arrests_zone = .
bysort redline_zone (redline_zone): replace total_arrests_zone = sum(arrest_performed)
**Looking at share of stops by race per zone
gen total_race_stops = .
bysort redline_zone sub_race: replace total_race_stops = _N
gen race_share = total_race_stops / total_stops_zone
**looking at arrests per capita by redline zone
gen arrests_per_capita = total_arrests_zone / total_pop
**checking code
tabulate redline_zone sub_race, summarize(stops_per_capita)
tabulate redline_zone sub_race, summarize(race_share)
bysort severity sub_race: gen arrest_rate = sum(arrest_performed) / _N
graph bar (mean) arrest_performed, over(sub_race) over(severity) asyvars

** Total Arrests by Race, Severity, and Redline Zone
bysort redline_zone severity sub_race: gen total_arrests_race_zone_severity = sum(arrest_performed)
** Calculate Per Capita Arrest Rates
gen per_capita_arrest_rate = total_arrests_race_zone_severity / total_pop

** Normalize by Racial Population Share
gen race_population_share = (black_pop + hisp_pop + asian_pop + other_pop) / total_pop
gen adjusted_arrest_rate = per_capita_arrest_rate / race_population_share

**Create Adjusted Bar Chart
graph bar (mean) adjusted_arrest_rate, over(sub_race) over(severity) stack asyvars by(redline_zone)

gen marginalized_population_share = (black_pop + hisp_pop) / total_pop

** Total Marginalized Stops by Zone
gen total_marginalized_stops = .
bysort redline_zone: replace total_marginalized_stops = sum(marginalized)

***Share of Marginalized Stops
gen share_marginalized_stops = total_marginalized_stops / total_stops_zone
**Weighted Population Marginalization Score
gen marginalization_score = ((black_pop + hisp_pop) / total_pop) * (total_marginalized_stops / total_stops_zone)
gen marg_red=marginalized*redlined
**first stage
ivreg arrest_performed  (marginalized_population_share = redlined)
reg share_marginalized_stops redlined i.officer_gender i.severity i.year_var,robust
predict share_marginalized_stops_hat
**Notes: used to look at estimated residuals
** Second Stage
**statistiacally significant result yay
ivregress 2sls arrest_performed (share_marginalized_stops = redlined) percent_black percent_white  i.severity i.year_var,robust
**robustness checks
**here we're looking at the causal effect of dejure race policy on policing disparity by violation severity. We get a statistically significant result for all but 1?
ivregress 2sls arrest_performed (share_marginalized_stops = redlined)i.year_var percent_black percent_white if severity == 1, robust
ivregress 2sls arrest_performed (share_marginalized_stops = redlined)i.year_var percent_black percent_white if severity == 2, robust
ivregress 2sls arrest_performed (share_marginalized_stops = redlined) i.year_var percent_black percent_white if severity == 3, robust
ivregress 2sls arrest_performed (share_marginalized_stops = redlined) i.year_var percent_black percent_white if severity == 4, robust
ivregress 2sls arrest_performed (share_marginalized_stops = redlined) i.year_var percent_black percent_white if severity == 5, robust

scatter share_marginalized_stops redlined

**This command checks if our treatment variable is truly endogenous
**we reject the null that the treatment is exogenous and say that we do have relevance
estat endogenous
** Robustness Check with Fixed Effects

**using interaction to see how changes in arrests vary by violation type
**This is a really cool result! The larger causal effects of race on disparity occur at lower severity levels of crime
gen marginalized_severity = share_marginalized_stops * severity
ivregress 2sls arrest_performed (share_marginalized_stops = redlined) i.severity marginalized_severity i.year , robust

**Creating figures

/*


collapse (sum) stops_per_capita, by(redline_zone year_var)
twoway (line stops_per_capita year_var if redline_zone == 1, lcolor(black) lwidth(thick) lpattern(solid)) ///
       (line stops_per_capita year_var if redline_zone == 2, lcolor(gs12) lwidth(thick) lpattern(dash)) ///
       (line stops_per_capita year_var if redline_zone == 3, lcolor(gs8) lwidth(thick) lpattern(dot)) ///
       (line stops_per_capita year_var if redline_zone == 4, lcolor(gs4) lwidth(thick) lpattern(longdash)), ///
       title("Stops Per Capita Over Time by Redline Zone") ///
       xtitle("Year") ytitle("Stops Per Capita") ///
       legend(order(1 "Zone 1" 2 "Zone 2" 3 "Zone 3" 4 "Zone 4") row(1)) ///
       scheme(s2manual)

*/

	   
	   
**




**this just shows stops per capita over time by zone
/*
	
collapse (sum) stops_per_capita, by(redline_zone year_var)

twoway (line stops_per_capita year_var if redline_zone == 1, lcolor(black) lwidth(thick) lpattern(solid)) ///
       (line stops_per_capita year_var if redline_zone == 2, lcolor(gs12) lwidth(thick) lpattern(dash)) ///
       (line stops_per_capita year_var if redline_zone == 3, lcolor(gs8) lwidth(thick) lpattern(dot)) ///
       (line stops_per_capita year_var if redline_zone == 4, lcolor(gs4) lwidth(thick) lpattern(longdash)), ///
       title("Stops Per Capita Over Time by Redline Zone") ///
       xtitle("Year") ytitle("Stops Per Capita") ///
       xlabel(2010(1)2020, labsize(small) angle(0)) ///
       ylabel(, labsize(small)) ///
       legend(order(1 "Zone 1 (Solid)" 2 "Zone 2 (Dash)" 3 "Zone 3 (Dot)" 4 "Zone 4 (Longdash)") ///
             col(1) size(small) region(lstyle(none))) ///
       scheme(s2manual)
*/

**summary statistics 


/* Generate Metrics */
/*

bysort redline_zone: gen total_arrests_zone = sum(arrest_performed)

gen black_per_capita = black_pop / total_pop
gen white_per_capita = white_pop / total_pop
gen hispanic_per_capita = hisp_pop / total_pop
gen asian_per_capita = asian_pop / total_pop

bysort redline_zone: gen avg_severity = mean(severity)
*/

/* Create Graphs */
/* Graph: Stops Per Capita Over Time */
/*
**if we want to keep any variables they need to be in the collaps command
collapse (sum) stops_per_capita, by(redline_zone year_var)

twoway (line stops_per_capita year_var if redline_zone == 1, lcolor(black) lwidth(thick) lpattern(solid)) ///
       (line stops_per_capita year_var if redline_zone == 2, lcolor(gs12) lwidth(thick) lpattern(dash)) ///
       (line stops_per_capita year_var if redline_zone == 3, lcolor(gs8) lwidth(thick) lpattern(dot)) ///
       (line stops_per_capita year_var if redline_zone == 4, lcolor(gs4) lwidth(thick) lpattern(longdash)), ///
       title("Stops Per Capita Over Time by Redline Zone") ///
       xtitle("Year") ytitle("Stops Per Capita") ///
       xlabel(2010(1)2020, labsize(small) angle(0)) ///
       ylabel(, labsize(small)) ///
       legend(order(1 "Zone 1" 2 "Zone 2" 3 "Zone 3" 4 "Zone 4") row(1)) ///
       scheme(s2manual)

*/











