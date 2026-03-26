select * from layoffs;
-- 1.remove duplicates
-- 2.standardize the data
-- 3.null values or blank values
-- 4.remove any colums

-- ACTUALLY THE DATA BASE NAME IS "LAYOFFS".BUT
-- I CREATE A LAAYOFFS_STAGING BEZ I PERFORM NUMBER OF OPERATIONIN IN DATABASE
-- A SMALL MISTAKE CAN MAKE THAT DIRECTLY EFFECT THE REAL  DATA BASE .
-- FOR THE SAFTY PUPOSE I CREATE "LAYOFF_STAGING".


CREATE table  layoffs_staging
like layoffs;

-- insert the layoff data into new created table
insert layoffs_staging
select  * from layoffs;

-- to check the new created table
 select * from layoffs_staging;
  
-- to arrange the data in an alphabet order
select * from layoffs_staging order by 1;

-- FIRST_STEP1(find out the dupication)
-- i wrote  this below query becz in my table there is no specific colume to identify the dupication
-- so,that i use the row_number() bcz it return the unique ranking with the help of this i found the
-- dupication records.

select *,row_number() over(
partition by company,industry ,total_laid_off,percentage_laid_off,'date') 
as row_num 
from layoffs_staging;

-- STEP2(FIND OUT HOW MANY DUPICATION ARE EXITING)
-- here i check how many dupication is exiting in my database.
-- here, i use the concept of"common table expression (CTE) concept.
-- i named it as "duplicate_cte"
-- also i wrote a condition i.e is if row_num is greater than 1
-- it display only the result which occurs less than 1 time in my data base.
with duplicate_cte as
(
 select *,row_number() over(
 partition by company,location ,total_laid_off,percentage_laid_off, date,stage,country,funds_raised_millions) 
 as row_num
 from layoffs_staging
 )
 select * from duplicate_cte 
 where row_num >1;
 
 -- STEP 3:TO CREATE A NEW TABLE.
 -- as i created first_table i.e (layoffs_staging) table it can't delete the duplicate data
 -- bcz cte is a temporary stored data i can't be stored in real data base i.e "layoffs_staging"
 -- so,that i create a one more table i.e is "dupicate_cts" ,now i insert all data that was store in "layoffs_staging"
 -- transfer to new created table -->"dupicate_cts".so,with the help of new table we delete the dupicate recors in our data base.
 create table dupicate_cts as
 select *,row_number() over(
 partition by company,location ,total_laid_off,percentage_laid_off, date,stage,country,funds_raised_millions) 
 as row_num
 from layoffs_staging;
 -- to check the new table so that i wrote this below query
 -- in this table we find the row_num with the help of this we remove dupilcation.
 select * from dupicate_cts;
 
-- to delete the dupication in our data base .
delete from dupicate_cts where row_num>1;
-- to check the data after deletion
select * from dupicate_cts;

-- STANDARDIZING

-- here  i remove the white spaces in company colume 
select company,trim(company) from dupicate_cts;

-- after remOve the white space i update to my actual table i,e dupicate_cts
update dupicate_cts set company=trim(company) ;

-- here i check the industry and i found out the same name differently 
-- like crypto and crypto currency i converted into crypto
select  distinct industry from dupicate_cts order by 1;
update dupicate_cts set industry="crypto" where industry like "Crypto%";

-- here i covert United States .(dot) into united states
update dupicate_cts set country=" united states" where country="United States.";

-- after all updated i check my table onces.
select * from dupicate_cts;

-- find out the NULL values
select * from dupicate_cts where total_laid_off is null
and percentage_laid_off is null ;

-- to delete the null records from my data base
delete from dupicate_cts where total_laid_off is null
 or percentage_laid_off is null 
 or company is null
 or country is null
 or  funds_raised_millions is null
 or stage is null;
 -- to check my table afterdeleting the nul values
 select * from dupicate_cts;
 
 -- here i delete the row_num bez it is used only to identify the dupication reords .
 alter table dupicate_cts drop column row_num;
 
 select * from dupicate_cts;
 
 
 ------------------------------------------------ 	DATA CLEANING PROJECT---------------------------------------------