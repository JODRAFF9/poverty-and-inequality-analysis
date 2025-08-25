**Mini Memoire** TRAORE SIE RACHID , ELEVE INGENIEUR STATISTICEN ECONOMISTE
******************************PARAMETRAGE***********************
clear all

cap cd data

use"https://raw.githubusercontent.com/JODRAFF9/base_ehcvm18/663df0e559ab12bdd4e634d53754b5193fbed135/ehcvm_individu_sen2018.dta", clear

save ehcvm_individu_sen2018.dta,replace

use "https://raw.githubusercontent.com/JODRAFF9/base_ehcvm18/663df0e559ab12bdd4e634d53754b5193fbed135/ehcvm_welfare_sen2018.dta", clear

save ehcvm_welfare_SEN2018.dta,replace

merge 1:m hhid using ehcvm_individu_sen2018.dta,nogen

* calcul preliminaire: construction des variables de scénarios

gen under2=(age<=2)
gen under5=(age<=5)
gen under18=(age<=18)
gen old=(age>=65)
gen handicap=(handig==1)

keep hhid under2 under5 under18 old handicap

collapse (sum) under2 under5 under18 old handicap, by(hhid)

merge 1:1 hhid using ehcvm_welfare_SEN2018,nogen

save welfare_TP_ISEE2025,replace

* individual hhweight calculus

gen poid=hhweight*hhsize
egen strate = group(region milieu)
svyset grappe [pweight=poid], strata(strate) || menage

*** SPECIFIC GUIDANCE
* *********************************************
*1)

/*
Data Aging : Since the dataset originates from a 2018 survey, adjustments must be made to simulate the conditions of 2025. This process, referred to as data aging, will align the dataset with the economic and demographic context of 2025. The following variables should be used to age the data appropriately: 
*/

*a. Population: Update population figures to reflect projected growth. 

total hhweight
total poid

scalar pop18= r(table)[1,1]
scalar pop24=  18593261

scalar tcpop18_24= (pop24-pop18)/pop18

gen hhweight24=hhweight*(1+tcpop18_24)

*b. GDP and GDP per Capita: Adjust for anticipated changes in overall economic output and income per individual. 

** TRE 2018
scalar gdp18=12614926385483.300
scalar gdp24=16608423041777.600
scalar tcgdp18_24=(gdp24-gdp18)/gdp18

gen dtot24=dtot*(1+tcgdp18_24)

**calcul du pcexp actualisé (2024)
gen pcexp24=dtot24/(hhsize*def_spa*def_temp)

*c. Price Indexes: Incorporate inflationary effects to reflect changes in purchasing power and cost of living over time. 

scalar tc_ipc18_24=(1+1.0/100)*(1+2.5/100)*(1+2.2/100)*(1+9.7/100)*(1+5.9/100)*(1+0.8/100)
gen zref24=zref*tc_ipc18_24

putexcel set "resultats.xlsx", replace sheet("data aging")

putexcel A1 = ("DATA AGING - Résultats clés")
putexcel A2 = ("Indicateur") B2 = ("Valeur")

putexcel A3 = ("Population 2018") B3 = (pop18)
putexcel A4 = ("Population 2024") B4 = (pop24)
putexcel A5 = ("Croissance population (%)") B5 = (tcpop18_24*100)

putexcel A6 = ("PIB 2018") B6 = (gdp18)
putexcel A7 = ("PIB 2024") B7 = (gdp24)
putexcel A8 = ("Croissance PIB (%)") B8 = (tcgdp18_24*100)

putexcel A9 = ("Inflation cumulée (facteur)") B9 = (tc_ipc18_24)

summarize zref
scalar z18 = r(mean)
putexcel A10 = ("Seuil pauvreté actualisé 2018") B10 = (z18)

summarize zref24
scalar z24 = r(mean)
putexcel A11 = ("Seuil pauvreté actualisé 2024") B11 = (z24)


* *********************************************
*2)

**Scenario Analysis:   Provide a comprehensive list of policy scenarios under consideration. For each scenario, include the cost of implementing the policy, presented in absolute monetary terms and the policy's cost share of GDP, indicating its proportional economic cost.

gen stipend=100000

*Scénario 1 : Transfert universel d'argent liquide
*Tous les ménages reçoivent une allocation annuelle de 100 000.

gen scen1=1
gen dtot24_1=dtot24+scen1*stipend

**calcul du pcexp actualisé (2024) avec scen1
gen pcexp24_1=dtot24_1/(hhsize*def_spa*def_temp)

*Scénario 2 : Transfert universel en espèces en milieu rural
*Tous les ménages ruraux reçoivent l'allocation.

gen scen2=(milieu==2)
gen dtot24_2=dtot24+scen2*stipend

**calcul du pcexp actualisé (2024) avec scen2
gen pcexp24_2=dtot24_2/(hhsize*def_spa*def_temp)

*Scénario 3 : Ménages avec enfants de moins de 2 ans
*Seuls les ménages ayant des enfants de moins de 2 ans reçoivent l'allocation.

gen scen3=(under2>=1)
gen dtot24_3=dtot24+scen3*stipend

**calcul du pcexp actualisé (2024) avec scen3
gen pcexp24_3=dtot24_3/(hhsize*def_spa*def_temp)

*Scénario 4 : Ménages avec enfants de moins de 2 ans en zone rurale
*Seuls les ménages ruraux ayant un enfant de moins de 2 ans reçoivent l'allocation.

gen scen4=(milieu==2 & under2>=1)
gen dtot24_4=dtot24+scen4*stipend

**calcul du pcexp actualisé (2024) avec scen4
gen pcexp24_4=dtot24_4/(hhsize*def_spa*def_temp)

*Scénario 5 : Ménages avec enfants de moins de 5 ans
*Seuls les ménages avec des enfants de moins de 5 ans reçoivent l'allocation.

gen scen5=(under5>=1)
gen dtot24_5=dtot24+scen5*stipend

**calcul du pcexp actualisé (2024) avec scen5
gen pcexp24_5=dtot24_5/(hhsize*def_spa*def_temp)

*Scénario 6 : Ménages avec enfants de moins de 18 ans
*Seuls les ménages ayant des enfants âgés de moins de 18 ans reçoivent l'allocation.

gen scen6=(under18>=1)
gen dtot24_6=dtot24+scen6*stipend

**calcul du pcexp actualisé (2024) avec scen6
gen pcexp24_6=dtot24_6/(hhsize*def_spa*def_temp)

*Scénario 7 : Ménages avec personnes âgées
*Seuls les ménages dont l'un des membres est âgé de plus de 65 ans reçoivent l'allocation.

gen scen7=(old>=1)
gen dtot24_7=dtot24+scen7*stipend

**calcul du pcexp actualisé (2024) avec scen7
gen pcexp24_7=dtot24_7/(hhsize*def_spa*def_temp)

*Scénario 8 : Ménages dont l'un des membres est handicapé
*Seuls les ménages comptant au moins un membre handicapé reçoivent l'allocation.
gen scen8=(handicap>=1)
gen dtot24_8=dtot24+scen8*stipend

**calcul du pcexp actualisé (2024) avec scen8
gen pcexp24_8=dtot24_8/(hhsize*def_spa*def_temp)

*Additionally, classify these scenarios visually by presenting a graph that ranks the policies from the most expensive to the least expensive. The graph should clearly illustrate the costs of each scenario to facilitate comparison and analysis.

preserve

* Calculer le coût total de chaque scénario

svy: total pcexp24
estimates store scen0

forvalues s=1/8 {
	svy: total pcexp24_`s'
	estimates store scen`s'
}

* Créer une matrice pour stocker les résultats
matrix costs = J(8, 2, .)
matrix colnames costs = "Scenario" "Cost"

* le total de pcexp sans politiques que l'on doit enlever
estimates restore scen0
scalar cost0=e(b)[1,1]

* Stocker les résultats dans la matrice
forvalues i = 1/8 {
    estimates restore scen`i'
    matrix costs[`i', 1] = `i' 
    matrix costs[`i', 2] = e(b)[1,1] - cost0
}

* Afficher la matrice
matrix list costs

* Convertir la matrice en jeu de données
clear
svmat costs, names(col)

label define scen_lbl 1 "UCT" 2 "Children under 18" 3 "Children under 5" 4 "People with Disability" 5 "Children under 2" 6 "Rural UCT" 7 "Children under 2 rural" 8 "Households with elder"
label values Scenario scen_lbl
gen scen_label = ""
replace scen_label = "UCT" if Scenario == 1
replace scen_label = "Children under 18" if Scenario == 2
replace scen_label = "Children under 5" if Scenario == 3
replace scen_label = "People with Disability" if Scenario == 4
replace scen_label = "Children under 2" if Scenario == 5
replace scen_label = "Rural UCT" if Scenario == 6
replace scen_label = "Children under 2 rural" if Scenario == 7
replace scen_label = "Households with elder" if Scenario == 8

putexcel set "resultats.xlsx", modify sheet("scenario cost analysis")

* Écrire en-têtes
putexcel A1 = ("Scenario") B1 = ("Cost (billions CFA)") C1 = ("Label")

* Écrire les données ligne par ligne (exemple pour 8 lignes)
forvalues i = 1/8 {
    putexcel A`=`i'+1' = costs[`i',1] ///
             B`=`i'+1' = costs[`i',2] ///
             C`=`i'+1' = scen_label[`i']
}


* Trier les scénarios du plus cher au moins cher
gsort -Cost


* Premier graphique : coût en milliard F CFA
gen cost_billion=Cost/1000000000
graph bar (mean) cost_billion, name(g1, replace) ///
    over(scen_label, sort(1) descending label(angle(0))) ///
    bar(1, color(blue)) ///
    ytitle("") ///
    ylabel(, nogrid) ///
    blabel(bar, format(%9.1f)) ///
    title("Cost (billions F CFA)") ///
    legend(off) ///
    horizontal
save g1,replace

* Deuxième graphique : coût en % du PIB
scalar gdp18 = 12614926385483.300
scalar gdp24=16608423041777.600
gen Cost_GDP = 100* Cost / gdp24
graph bar (mean) Cost_GDP, name(g2, replace) ///
    over(scen_label, sort(1) descending label(angle(0))) ///
    bar(1, color(blue)) ///
    ytitle("") ///
    ylabel(, grid) ///
    blabel(bar, format(%9.4f)) ///
    title("Cost (% of GDP)") ///
    legend(off) ///
    horizontal
save g2,replace

* Combiner les deux graphiques avec le même axe Y
graph combine g1 g2, col(2) ycommon title("Difference in terms of cost of each policy")

graph export g1.png, name(g1) replace
graph export g2.png, name(g2) replace

putexcel set "resultats.xlsx", modify sheet("scenario cost analysis")
putexcel F2 = picture("g1.png")
putexcel P2 = picture("g2.png")


restore

* *********************************************
*3

**After aging the data to simulate the 2024 economic and demographic context, recalculate  the FGT and Gini indicators for 2024. 

**Compare the 2018 and 2024 indicators to analyze  how poverty and inequality measures evolve over time, providing insights into the potential impacts of cash transfer policies.

**************************************************
***********************          BASELINE 2018
**************************************************
*** mesure de pauvrété
*** seuil de pauvrété

sum zref

*** dépenses moyennes de consommation et seuil de pauvreté
*National
svy: mean pcexp

*Dakar urbain 
svy: mean pcexp if milieu==1 & region==1

*Autres urbains
svy: mean pcexp if milieu==1 & region!=1

*Rural  
svy: mean pcexp if milieu!=1


*** variable poor

gen poor=(zref>pcexp)

label variable poor "statut de pauvrete selon l'EHCVM"
label define poor_label 0 "non pauvre" 1 "pauvre"
label values poor poor_label
svy: tab poor , percent

* FGT0 : Taux de pauvreté
summarize poor
svy: mean poor
scalar fgt0=r(table)[1,1]*100
display "FGT0 (Incidence) = "  %9.2f fgt0

* FGT1 (α = 1)
gen gap = ((zref - pcexp)/zref) * poor
summarize gap
svy: mean gap
scalar fgt1=r(table)[1,1]
display "FGT1 (Profondeur de la pauvreté) = " %9.4f fgt1

* FGT2 (α = 2)
gen gap2 = ((zref - pcexp)/zref)^2 * poor
svy: mean gap2
scalar fgt2=r(table)[1,1]
display "FGT2 (Sévérité de la pauvreté) = "  %9.4f fgt2

* Désagrégation géographique

* Urbain
summarize poor if milieu==1
svy: mean poor if milieu==1
scalar fgt0_urb = r(table)[1,1]*100
display "FGT0 urbain = "  %9.2f fgt0_urb "%"

summarize gap if milieu==1
svy: mean gap if milieu==1
scalar fgt1_urb = r(table)[1,1]
display "FGT1 urbain  = " %9.4f fgt1_urb

svy: mean gap2 if milieu==1
scalar fgt2_urb = r(table)[1,1]
display "FGT2 urbain = " %9.4f fgt2_urb

* Rural
summarize poor if milieu==2
svy: mean poor if milieu==2
scalar fgt0_rur = r(table)[1,1]*100
display "FGT0 rural= "  %9.2f fgt0_rur "%"

summarize gap if milieu==2
svy: mean gap if milieu==2
scalar fgt1_rur = r(table)[1,1]
display "FGT1 rural = " %9.4f fgt1_rur

svy: mean gap2 if milieu==2
scalar fgt2_rur = r(table)[1,1]
display "FGT2 rural = " %9.4f fgt2_rur


* Calcul du Gini sur la variable pcexp
preserve
* Trier par pcexp croissant
gsort pcexp

* Nombre d'observations
count
local n = r(N)

* Calcul du revenu total
summarize pcexp
local total = r(sum)

* Générer rang et parts cumulées population
gen rank = _n
gen cum_pop = rank / `n'

* Calculer somme cumulée des revenus
gen cum_income = sum(pcexp)

* Calculer parts cumulées des revenus
gen cum_income_prop = cum_income / `total'

* Ajouter le point (0,0) pour la courbe de Lorenz
gen cum_pop0 = cond(_n==1, 0, cum_pop[_n-1])
gen cum_income_prop0 = cond(_n==1, 0, cum_income_prop[_n-1])

* Calculer aire sous la courbe de Lorenz (méthode des trapèzes)
gen trapeze_area = (cum_pop - cum_pop0) * (cum_income_prop + cum_income_prop0) / 2

* Somme des aires
summarize trapeze_area, meanonly
local B = r(sum)

* Calculer indice de Gini
display "Indice de Gini = " 1 - 2 * `B'

scalar gini_2018=1 - 2 * `B'
restore

* Gini urbain
preserve
keep if milieu==1
gsort pcexp

count
local n = r(N)

summarize pcexp
local total = r(sum)

gen rank = _n
gen cum_pop = rank / `n'
gen cum_income = sum(pcexp)
gen cum_income_prop = cum_income / `total'
gen cum_pop0 = cond(_n==1, 0, cum_pop[_n-1])
gen cum_income_prop0 = cond(_n==1, 0, cum_income_prop[_n-1])
gen trapeze_area = (cum_pop - cum_pop0) * (cum_income_prop + cum_income_prop0) / 2
summarize trapeze_area, meanonly
local B_urban = r(sum)
display "Gini urbain = " 1 - 2 * `B_urban'
scalar gini_18_urbain = 1 - 2 * `B_urban'
restore

* Gini rural
preserve
keep if milieu==2
gsort pcexp

count
local n = r(N)

summarize pcexp
local total = r(sum)

gen rank = _n
gen cum_pop = rank / `n'
gen cum_income = sum(pcexp)
gen cum_income_prop = cum_income / `total'
gen cum_pop0 = cond(_n==1, 0, cum_pop[_n-1])
gen cum_income_prop0 = cond(_n==1, 0, cum_income_prop[_n-1])
gen trapeze_area = (cum_pop - cum_pop0) * (cum_income_prop + cum_income_prop0) / 2
summarize trapeze_area, meanonly
local B_rural = r(sum)
display "Gini rural = " 1 - 2 * `B_rural'
scalar gini_18_rural = 1 - 2 * `B_rural'
restore


**************************************************
***********************          BASELINE 2024
**************************************************

gen poid24=hhweight24*hhsize
svyset grappe [pweight=poid24], strata(strate) || menage


*** mesure de pauvrété

*** seuil de pauvrété

sum zref24

*** dépenses moyennes de consommation et seuil de pauvreté
*National
svy: mean pcexp24

*Dakar urbain 
svy: mean pcexp24 if milieu==1 & region==1

*Autres urbains
svy: mean pcexp24 if milieu==1 & region!=1

*Rural  
svy: mean pcexp24 if milieu!=1


*** variable poor

gen poor24=(zref24>pcexp24)

label variable poor24 "statut de pauvrete selon l'EHCVM"
label values poor24 poor_label

svy: tab poor24 , percent

* FGT0 : Taux de pauvreté
summarize poor24
svy: mean poor24
scalar fgt0_24= r(table)[1,1]*100
display "FGT0 (Incidence) = "  %9.2f fgt0_24

* FGT1 (α = 1)
gen gap_24 = ((zref24 - pcexp24)/zref24) * poor24
summarize gap_24
svy: mean gap_24
scalar fgt1_24= r(table)[1,1]

display "FGT1 (Profondeur de la pauvreté) = " %9.4f fgt1_24

* FGT2 (α = 2)
gen gap2_24 = ((zref24 - poor24)/zref24)^2 * poor24
svy: mean gap2_24
scalar fgt2_24=r(table)[1,1]
display "FGT2 (Sévérité de la pauvreté) = " %9.4f fgt2_24


* Désagrégation géographique

* Urbain
summarize poor24 if milieu==1
svy: mean poor24 if milieu==1
scalar fgt0_24_urb = r(table)[1,1]*100
display "FGT0 urbain= "  %9.2f fgt0_24_urb "%"

summarize gap_24 if milieu==1
svy: mean gap_24 if milieu==1
scalar fgt1_24_urb = r(table)[1,1]
display "FGT1 urbain = " %9.4f fgt1_24_urb

svy: mean gap2_24 if milieu==1
scalar fgt2_24_urb = r(table)[1,1]
display "FGT2 urbain = " %9.4f fgt2_24_urb

* Rural
summarize poor24 if milieu==2
svy: mean poor24 if milieu==2
scalar fgt0_24_rur = r(table)[1,1]*100
display "FGT0 rural= "  %9.2f fgt0_24_rur "%"

summarize gap_24 if milieu==2
svy: mean gap_24 if milieu==2
scalar fgt1_24_rur = r(table)[1,1]
display "FGT1 rural = " %9.4f fgt1_24_rur

svy: mean gap2_24 if milieu==2
scalar fgt2_24_rur = r(table)[1,1]
display "FGT2 rural = " %9.4f fgt2_24_rur

* Calcul du Gini sur la variable pcexp
preserve
* Trier par pcexp croissant
gsort pcexp24

* Nombre d'observations
count
local n = r(N)

* Calcul du revenu total
summarize pcexp24
local total = r(sum)

* Générer rang et parts cumulées population
gen rank = _n
gen cum_pop = rank / `n'

* Calculer somme cumulée des revenus
gen cum_income = sum(pcexp24)

* Calculer parts cumulées des revenus
gen cum_income_prop = cum_income / `total'

* Ajouter le point (0,0) pour la courbe de Lorenz
gen cum_pop0 = cond(_n==1, 0, cum_pop[_n-1])
gen cum_income_prop0 = cond(_n==1, 0, cum_income_prop[_n-1])

* Calculer aire sous la courbe de Lorenz (méthode des trapèzes)
gen trapeze_area = (cum_pop - cum_pop0) * (cum_income_prop + cum_income_prop0) / 2

* Somme des aires
summarize trapeze_area, meanonly
local B = r(sum)

* Calculer indice de Gini
display "Indice de Gini = " 1 - 2 * `B'
scalar gini_2024=1 - 2 * `B'
restore

* Gini urbain
preserve
keep if milieu==1
gsort pcexp24

count
local n = r(N)

summarize pcexp24
local total = r(sum)

gen rank = _n
gen cum_pop = rank / `n'
gen cum_income = sum(pcexp24)
gen cum_income_prop = cum_income / `total'
gen cum_pop0 = cond(_n==1, 0, cum_pop[_n-1])
gen cum_income_prop0 = cond(_n==1, 0, cum_income_prop[_n-1])
gen trapeze_area = (cum_pop - cum_pop0) * (cum_income_prop + cum_income_prop0) / 2
summarize trapeze_area, meanonly
local B_urban = r(sum)
display "Gini urbain = " 1 - 2 * `B_urban'
scalar gini_24_urbain = 1 - 2 * `B_urban'
restore

* Gini rural
preserve
keep if milieu==2
gsort pcexp24

count
local n = r(N)

summarize pcexp24
local total = r(sum)

gen rank = _n
gen cum_pop = rank / `n'
gen cum_income = sum(pcexp24)
gen cum_income_prop = cum_income / `total'
gen cum_pop0 = cond(_n==1, 0, cum_pop[_n-1])
gen cum_income_prop0 = cond(_n==1, 0, cum_income_prop[_n-1])
gen trapeze_area = (cum_pop - cum_pop0) * (cum_income_prop + cum_income_prop0) / 2
summarize trapeze_area, meanonly
local B_rural = r(sum)
display "Gini rural = " 1 - 2 * `B_rural'
scalar gini_24_rural = 1 - 2 * `B_rural'
restore

putexcel set "resultats.xlsx", modify sheet("baselines analysis")

matrix baselinepov = J(2,3,.)

matrix baselinepov[1,1] = fgt0
matrix baselinepov[1,2] = fgt1
matrix baselinepov[1,3] = fgt2


matrix baselinepov[2,1] = fgt0_24
matrix baselinepov[2,2] = fgt1_24
matrix baselinepov[2,3] = fgt2_24


matrix colnames baselinepov =  FGT0 FGT1 FGT2
matrix rownames baselinepov =  2018 2024
matrix list baselinepov

putexcel A1 = matrix(baselinepov), names

putexcel A5=2018

matrix baselinepov1 = J(2,3,.)

matrix baselinepov1[1,1] = fgt0_urb
matrix baselinepov1[1,2] = fgt1_urb
matrix baselinepov1[1,3] = fgt2_urb

matrix baselinepov1[2,1] = fgt0_rur
matrix baselinepov1[2,2] = fgt1_rur
matrix baselinepov1[2,3] = fgt2_rur

matrix colnames baselinepov1= FGT0 FGT1 FGT2
matrix rownames baselinepov1 = Urbain Rural
matrix list baselinepov1
putexcel A6 = matrix(baselinepov1), names

putexcel A10=2024
matrix baselinepov2 = J(2,3,.)

matrix baselinepov2[1,1] = fgt0_24_urb
matrix baselinepov2[1,2] = fgt1_24_urb
matrix baselinepov2[1,3] = fgt2_24_urb

matrix baselinepov2[2,1] = fgt0_24_rur
matrix baselinepov2[2,2] = fgt1_24_rur
matrix baselinepov2[2,3] = fgt2_24_rur

matrix colnames baselinepov2 = FGT0 FGT1 FGT2
matrix rownames baselinepov2 = Urbain Rural
matrix list baselinepov2

putexcel A11 = matrix(baselinepov2), names

matrix baselineinequ = J(2,1,.)

matrix baselineinequ[1,1] = gini_2018
matrix baselineinequ[2,1] = gini_2024

matrix colnames baselineinequ =  "Gini index" 
matrix rownames baselineinequ =  2018 2024
matrix list baselineinequ

putexcel A15 = matrix(baselineinequ), names

putexcel A20=2018

matrix baselineinequ1 = J(2,1,.)

matrix baselineinequ1[1,1] = gini_18_urbain
matrix baselineinequ1[2,1] = gini_18_rural

matrix colnames baselineinequ1=  "Gini index" 
matrix rownames baselineinequ1 = Urbain Rural
matrix list baselineinequ1
putexcel A21 = matrix(baselineinequ1), names

putexcel A25=2024
matrix baselineinequ2 = J(2,1,.)

matrix baselineinequ2[1,1] = gini_24_urbain
matrix baselineinequ2[2,1] = gini_24_rural

matrix colnames baselineinequ2 = "Gini index" 
matrix rownames baselineinequ2 = Urbain Rural
matrix list baselineinequ2

putexcel A26 = matrix(baselineinequ2), names

putexcel set "resultats.xlsx", modify sheet("baselines analysis")

**************************************************
***********************                   ENDLINE
**************************************************

forvalues s = 1/8 {
	di "**************************************************"
	di "********** Scénario `s' **********"
	di "**************************************************"
    * Calcul des dépenses moyennes de consommation 
    svy: mean pcexp24_`s'

    * Génération de la variable pauvre
    gen poor24_`s' = (zref24 > pcexp24_`s')
    label variable poor24_`s' "statut de pauvreté selon l'EHCVM"
    label values poor24_`s' poor_label

    svy: tab poor24_`s', percent

    * FGT0 : Taux de pauvreté
    summarize poor24_`s'
    svy: mean poor24_`s'
    scalar fgt0_24_`s' = r(table)[1,1]*100
    display "FGT0 (Incidence) scénario `s' = "  %9.2f fgt0_24_`s' "%"

    * FGT1 (α = 1)
    gen gap_24_`s' = ((zref24 - pcexp24_`s') / zref24) * poor24_`s'
    summarize gap_24_`s'
    svy: mean gap_24_`s'
    scalar fgt1_24_`s' = r(table)[1,1]
    display "FGT1 (Profondeur de la pauvreté) scénario `s' = " %9.4f fgt1_24_`s'

    * FGT2 (α = 2)
    gen gap2_24_`s' = ((zref24 - pcexp24_`s') / zref24)^2 * poor24_`s'
    svy: mean gap2_24_`s'
    scalar fgt2_24_`s' = r(table)[1,1]
    display "FGT2 (Sévérité de la pauvreté) scénario `s' = " %9.4f fgt2_24_`s'

    * Calcul de l'efficacité du scénario
    estimates restore scen0
    scalar cost0 = e(b)[1,1]

    estimates restore scen`s'
    scalar cost_s = e(b)[1,1]

    scalar efficiency_`s' = (fgt1_24 - fgt1_24_`s') * 1000000000 / (cost_s - cost0)
    display "Efficacité scénario `s' = "  %9.8f efficiency_`s' " par milliard de Francs CFA mobilisé"

    * Contribution à la réduction des indicateurs FGT
    display "Réduction FGT0 scénario `s' = " fgt0_24 - fgt0_24_`s'
    display "Réduction FGT1 scénario `s' = " fgt1_24 - fgt1_24_`s'
    display "Réduction FGT2 scénario `s' = " fgt2_24 - fgt2_24_`s'

    * Désagrégation géographique

    * Urbain
    summarize poor24_`s' if milieu==1
    svy: mean poor24_`s' if milieu==1
    scalar fgt0_24_`s'_urb = r(table)[1,1]*100
    display "FGT0 urbain scénario `s' = "  %9.2f fgt0_24_`s'_urb "%"

    summarize gap_24_`s' if milieu==1
    svy: mean gap_24_`s' if milieu==1
    scalar fgt1_24_`s'_urb = r(table)[1,1]
    display "FGT1 urbain scénario `s' = " %9.4f fgt1_24_`s'_urb

    svy: mean gap2_24_`s' if milieu==1
    scalar fgt2_24_`s'_urb = r(table)[1,1]
    display "FGT2 urbain scénario `s' = " %9.4f fgt2_24_`s'_urb

    * Rural
    summarize poor24_`s' if milieu==2
    svy: mean poor24_`s' if milieu==2
    scalar fgt0_24_`s'_rur = r(table)[1,1]*100
    display "FGT0 rural scénario `s' = "  %9.2f fgt0_24_`s'_rur "%"

    summarize gap_24_`s' if milieu==2
    svy: mean gap_24_`s' if milieu==2
    scalar fgt1_24_`s'_rur = r(table)[1,1]
    display "FGT1 rural scénario `s' = " %9.4f fgt1_24_`s'_rur

    svy: mean gap2_24_`s' if milieu==2
    scalar fgt2_24_`s'_rur = r(table)[1,1]
    display "FGT2 rural scénario `s' = " %9.4f fgt2_24_`s'_rur

    * Calcul de l'indice de Gini
    preserve
    gsort pcexp24_`s'
    count
    local n = r(N)
    summarize pcexp24_`s'
    local total = r(sum)
    gen rank = _n
    gen cum_pop = rank / `n'
    gen cum_income = sum(pcexp24_`s')
    gen cum_income_prop = cum_income / `total'
    gen cum_pop0 = cond(_n==1, 0, cum_pop[_n-1])
    gen cum_income_prop0 = cond(_n==1, 0, cum_income_prop[_n-1])
    gen trapeze_area = (cum_pop - cum_pop0) * (cum_income_prop + cum_income_prop0) / 2
    summarize trapeze_area, meanonly
    local B = r(sum)
    display "Indice de Gini scénario `s' = " 1 - 2 * `B'
	scalar gini_`s' = 1 - 2 * `B'
    restore

    di "********** Fin scénario `s' **********"
}

*******************************************************
***********************    ANALYSE GLOBALE DES SCENARIOS 
*******************************************************

matrix results = J(10,11,.)

matrix results[1,1] = 2018
matrix results[1,2] = fgt0
matrix results[1,3] = fgt1
matrix results[1,4] = fgt2
matrix results[1,5] = .
matrix results[1,6] = fgt0_rur
matrix results[1,7] = fgt0_urb
matrix results[1,8] = fgt1_rur
matrix results[1,9] = fgt1_urb
matrix results[1,10] = fgt1_rur
matrix results[1,11] = fgt1_urb

matrix results[2,1] = 2024
matrix results[2,2] = fgt0_24
matrix results[2,3] = fgt1_24
matrix results[2,4] = fgt2_24
matrix results[2,5] = .
matrix results[2,6] = fgt0_24_rur
matrix results[2,7] = fgt0_24_urb
matrix results[2,8] = fgt1_24_rur
matrix results[2,9] = fgt1_24_urb
matrix results[2,10] = fgt1_24_rur
matrix results[2,11] = fgt1_24_urb
local i = 3
forvalues s = 1/8 {
    matrix results[`i',1] = `s'
    matrix results[`i',2] = fgt0_24_`s'
    matrix results[`i',3] = fgt1_24_`s'
    matrix results[`i',4] = fgt2_24_`s'
    matrix results[`i',5] = efficiency_`s'
    matrix results[`i',6] = fgt0_24_`s'_rur
    matrix results[`i',7] = fgt0_24_`s'_urb
	matrix results[`i',8] = fgt1_24_`s'_rur
    matrix results[`i',9] = fgt1_24_`s'_urb
	matrix results[`i',10] = fgt2_24_`s'_rur
    matrix results[`i',11] = fgt2_24_`s'_urb
    local ++i
}

matrix colnames results = Scénario FGT0 FGT1 FGT2 Efficacité FGT0_Rural FGT0_Urbain FGT1_Rural FGT1_Urbain FGT2_Rural FGT2_Urbain
matrix rownames results = "Année" "Année" "UCT" "Children under 18" "Children under 5" "People with Disability" "Children under 2" "Rural UCT" "Children under 2 rural" "Households with elder"
matrix list results

putexcel set "resultats.xlsx", modify sheet("summary")
putexcel A1 = matrix(results), names


display "Scenario    Gini Index"
forvalues s = 1/8 {
    display "`s'           " %9.6f gini_`s'
}

matrix GiniIndex = J(8,1,.)
forvalues s = 1/8 {
    matrix GiniIndex[`s',1] = gini_`s'
}
matrix colnames GiniIndex = Gini
matrix rownames GiniIndex = "UCT" "Children under 18" "Children under 5" "People with Disability" "Children under 2" "Rural UCT" "Children under 2 rural" "Households with elder"

putexcel set "resultats.xlsx", modify sheet("Gini Analysis")
putexcel A1 = matrix(GiniIndex), names