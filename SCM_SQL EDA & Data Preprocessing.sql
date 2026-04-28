create database SCM; #Create a new database named "SCM"
use SCM; #Switch to the "SCM" database for subsequent operations

show tables; #Check for existing tables in the "SCM" database

create table pallet_full_data(
	date text,
    CustName int,
    City varchar(20),
    Region varchar(20),
    State varchar(50),
    ProductCode text,
    TransactionType varchar(20),
    QTY int,
    WHName int); #Create a table named "pallet_full_data" with specific columns

    
describe pallet_full_data; #Describe the structure of the "pallet_full_data" table
-- drop table pallet_full_data;

show variables like 'secure_file_priv'; #Display the current directory for secure file privileges
show variables like '%local%'; #Show local variables
LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8/Uploads/pallet_Masked_full_data.csv" #Load data from a CSV file into the "pallet_full_data" table
INTO TABLE pallet_full_data
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\n' 
IGNORE 1 ROWS; 

select * from pallet_full_data; #Display all records from the "pallet_full_data" table
select count(*) from pallet_full_data;  #Count the total number of records in the "pallet_full_data" table

################ EXPLORATORY DATA ANALYSIS(BEFORE) #################
################UNIVARIATE ANALYSIS############
### FIRST MOMENT BUSINESS DECISION
###MEAN
select avg(QTY) from pallet_full_data;  #Calculate the mean of the 'QTY' column

###MEDIAN
#QTY median
select QTY as median
from(
	select QTY, row_number() over (order by QTY) as row_num,
		  count(*) over() as total_count
	from pallet_full_data
    )as median
where row_num = (total_count+1)/2 or row_num = (total_count+2)/2; #Calculate the median of the 'QTY' column

###MODE
##CustName mode
(SELECT 'CustName' AS parameter,CustName AS mode, COUNT(CustName) AS frequency
FROM pallet_full_data
GROUP BY CustName 
ORDER BY frequency DESC
LIMIT 1)
UNION
##City 
(SELECT 'City' AS parameter,City AS mode, COUNT(City ) AS frequency
FROM pallet_full_data
GROUP BY City 
ORDER BY frequency DESC
LIMIT 1)
UNION
## Region 
(SELECT 'Region' AS paramter,Region AS mode, COUNT(Region ) AS frequency
FROM pallet_full_data
GROUP BY Region  
ORDER BY frequency DESC
LIMIT 1)
UNION
##State
(SELECT 'State' AS  paramter,State AS mode, COUNT(State ) AS frequency
FROM pallet_full_data
GROUP BY State  
ORDER BY frequency DESC
LIMIT 1)
UNION
##ProductCode 
(SELECT 'ProductCode'  AS paramter,ProductCode as mode, COUNT(ProductCode) AS frequency
FROM pallet_full_data
GROUP BY ProductCode  
ORDER BY frequency DESC
LIMIT 1)
UNION 
##TransactionType 
(SELECT 'TransactionType' AS paramter,TransactionType as mode, COUNT(TransactionType) AS frequency
FROM pallet_full_data
GROUP BY TransactionType  
ORDER BY frequency DESC
LIMIT 1)
UNION
##QTY
(SELECT 'QTY' AS paramter,QTY as mode, COUNT(QTY) AS frequency
FROM pallet_full_data
GROUP BY QTY  
ORDER BY frequency DESC
LIMIT 1)
UNION
##WHName
(SELECT 'WHName' AS paramter, WHName AS mode, COUNT(WHName) AS frequency
FROM pallet_full_data
GROUP BY WHName 
ORDER BY frequency DESC
LIMIT 1); #Calculate the mode for various columns

###SECOND MOMENT BUSINESS DECISION
###VARIANCE
select variance(QTY) AS variance from pallet_full_data; #Calculate the variance of the 'QTY' column

###STANDARD DEVIATION
select stddev(QTY)AS QTY_stddev from pallet_full_data; #Calculate the standard deviation of the 'QTY' column

###RANGE
#QTY range
select min(QTY) from pallet_full_data; #Calculate the min of values in the 'QTY' column
select max(QTY) from pallet_full_data; #Calculate the max of values in the 'QTY' column
select max(QTY)-min(QTY) as range_QTY from pallet_full_data; #Calculate the range of values in the 'QTY' column

###THIRD MOMENT BUSINESS DECISION
###SKEWNESS
#QTY skewness
SELECT
    (SUM(POWER(QTY - (SELECT AVG(QTY) FROM pallet_full_data), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(QTY) FROM pallet_full_data), 3))) AS skewness_value
FROM pallet_full_data; #Calculate the skewness of the 'QTY' column

###FOURTH MOMENT BUSINESS DECISION
###KURTOSIS
#QTY kurtosis
SELECT
    ((SUM(POWER(QTY - (SELECT AVG(QTY) FROM pallet_full_data), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(QTY) FROM pallet_full_data), 4))) - 3) AS kurtosis_value
FROM pallet_full_data; #Calculate the kurtosis of the 'QTY' column


################ DATA PREPROCESSING(BEFORE) #################
#finding whether there is any null values present
###NULL VALUES COUNT    
select count(*) from pallet_full_data where Date is null
UNION
select count(*) from pallet_full_data where CustName is null
UNION
select count(*) from pallet_full_data where City is null
UNION
select count(*) from pallet_full_data where Region is null
UNION
select count(*) from pallet_full_data where State is null
UNION
select count(*) from pallet_full_data where ProductCode is null
UNION
select count(*) from pallet_full_data where TransactionType is null
UNION
select count(*) from pallet_full_data where QTY is null
UNION
select count(*) from pallet_full_data where WHName is null; #Count null values in different columns

###HANDLING DUPLICATES
####DUPLICATE VALUES COUNT
select Date,CustName,City,Region,State,ProductCode,TransactionType,QTY,WHName, count(*) as duplicate_count
from pallet_full_data
group by Date,CustName,City,Region,State,ProductCode,TransactionType,QTY,WHName
having count(*) > 1; #Identify and count duplicate rows based on certain columns

####OUTLIERS COUNT USING Z-SCORE METHOD
#QTY outlier count
SELECT(
    COUNT(CASE WHEN ABS((QTY - (SELECT mean_value FROM (SELECT AVG(QTY) AS mean_value
    FROM pallet_full_data) AS mean_stats)) / (SELECT std_dev FROM (SELECT STDDEV(QTY) AS std_dev FROM pallet_full_data) 
    AS std_dev_stats)) > 3 THEN 1 END)) AS outlier_count
FROM pallet_full_data; #Identify outliers using Z-score method for the 'QTY' column



#-------------------------------------------------------DATA CLEANING PROCESS-----------------------------------------------
################ DATA PREPROCESSING(AFTER) #################
create table pallet_full_data_clean as select * from pallet_full_data;  #Create a copy of the table pallet_full_data
drop table pallet_full_data_clean; #Drop the newly created table
select * from pallet_full_data_clean; # Attempt to select all from the dropped table
select count(*) from pallet_full_data_clean;  #Attempt to count rows in the dropped table

####DROP DUPLICATES
create table temp_pallet_full_data as
select distinct * from pallet_full_data_clean; #Create a temporary table to hold distinct values from pallet_full_data_clean


truncate table pallet_full_data_clean;  #Truncate the original clean table to remove all its data

insert into pallet_full_data_clean
select * from temp_pallet_full_data; #Insert the distinct values back into the cleaned table

drop table temp_pallet_full_data; #Drop the temporary table

################ EXPLORATORY DATA ANALYSIS(AFTER) #################
################UNIVARIATE ANALYSIS############
### FIRST MOMENT BUSINESS DECISION
###MEAN
select avg(QTY) from pallet_full_data_clean;  #Calculate the mean of the 'QTY' column in the clean data

###MEDIAN
#QTY median
select QTY as median
from(
	select QTY, row_number() over (order by QTY) as row_num,
		  count(*) over() as total_count
	from pallet_full_data_clean
    )as median
where row_num = (total_count+1)/2 or row_num = (total_count+2)/2;  #Calculate the median of the 'QTY' column in the clean data

###MODE
##CustName mode
(SELECT 'CustName' AS parameter,CustName AS mode, COUNT(CustName) AS frequency
FROM pallet_full_data_clean
GROUP BY CustName 
ORDER BY frequency DESC
LIMIT 1)
UNION
##City 
(SELECT 'City' AS parameter,City AS mode, COUNT(City ) AS frequency
FROM pallet_full_data_clean
GROUP BY City 
ORDER BY frequency DESC
LIMIT 1)
UNION
## Region 
(SELECT 'Region' AS paramter,Region AS mode, COUNT(Region ) AS frequency
FROM pallet_full_data_clean
GROUP BY Region  
ORDER BY frequency DESC
LIMIT 1)
UNION
##State
(SELECT 'State' AS  paramter,State AS mode, COUNT(State ) AS frequency
FROM pallet_full_data_clean
GROUP BY State  
ORDER BY frequency DESC
LIMIT 1)
UNION
##ProductCode 
(SELECT 'ProductCode'  AS paramter,ProductCode as mode, COUNT(ProductCode) AS frequency
FROM pallet_full_data_clean
GROUP BY ProductCode  
ORDER BY frequency DESC
LIMIT 1)
UNION 
##TransactionType 
(SELECT 'TransactionType' AS paramter,TransactionType as mode, COUNT(TransactionType) AS frequency
FROM pallet_full_data
GROUP BY TransactionType  
ORDER BY frequency DESC
LIMIT 1)
UNION
##QTY
(SELECT 'QTY' AS paramter,QTY as mode, COUNT(QTY) AS frequency
FROM pallet_full_data_clean
GROUP BY QTY  
ORDER BY frequency DESC
LIMIT 1)
UNION
##WHName
(SELECT 'WHName' AS paramter, WHName AS mode, COUNT(WHName) AS frequency
FROM pallet_full_data_clean
GROUP BY WHName 
ORDER BY frequency DESC
LIMIT 1); #Calculate the mode for different columns in the clean data

###SECOND MOMENT BUSINESS DECISION
###VARIANCE
select variance(QTY) AS variance from pallet_full_data_clean; #Calculate the variance of the 'QTY' column in the clean data

###STANDARD DEVIATION
select stddev(QTY)AS QTY_stddev from pallet_full_data_clean; #Calculate the standard deviation of the 'QTY' column in the clean data

###RANGE
#QTY range
select min(QTY) from pallet_full_data_clean; #Calculate the min in the 'QTY' column in the clean data
select max(QTY) from pallet_full_data_clean; #Calculate the max in the 'QTY' column in the clean data
select max(QTY)-min(QTY) as range_QTY from pallet_full_data_clean; #Calculate the range of values in the 'QTY' column in the clean data

###THIRD MOMENT BUSINESS DECISION
###SKEWNESS
#QTY skewness
SELECT
    (SUM(POWER(QTY - (SELECT AVG(QTY) FROM pallet_full_data_clean), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(QTY) FROM pallet_full_data_clean), 3))) AS skewness_value
FROM pallet_full_data_clean; #Calculate the skewness of the 'QTY' column in the clean data

###FOURTH MOMENT BUSINESS DECISION
###KURTOSIS
#QTY kurtosis
SELECT
    ((SUM(POWER(QTY - (SELECT AVG(QTY) FROM pallet_full_data_clean), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(QTY) FROM pallet_full_data_clean), 4))) - 3) AS kurtosis_value
FROM pallet_full_data_clean; #Calculate the kurtosis of the 'QTY' column in the clean data


