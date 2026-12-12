/* =============================================================================
   PROJECT   : Olist E-Commerce Analytics
   FILE      : olist_initial_setup.sql
   PURPOSE   : Very first step of the project. Creates the database and turns
               on the setting needed to import CSV files with LOAD DATA LOCAL
               INFILE.
   RUN ORDER : Run this file first, then run olist_database_setup.sql
               (which creates the tables and imports all the data).
   ============================================================================= */


/* -----------------------------------------------------------------------------
   1. CREATE THE DATABASE
   IF NOT EXISTS means the script will not fail if the database is already there.
   ----------------------------------------------------------------------------- */

CREATE DATABASE IF NOT EXISTS olist_analytics;

-- Select the database so all following commands run inside it
USE olist_analytics;

-- Confirm that the correct database is active
SELECT DATABASE() AS active_database;


/* -----------------------------------------------------------------------------
   2. ENABLE CSV IMPORT (LOCAL INFILE)
   Without this, LOAD DATA LOCAL INFILE gives an error. Needs admin privileges.
   If the import still fails in MySQL Workbench, also add OPT_LOCAL_INFILE=1
   in: Edit Connection > Advanced > Others.
   ----------------------------------------------------------------------------- */

-- Check the current value (0 or OFF means disabled)
SHOW GLOBAL VARIABLES LIKE 'local_infile';

-- Turn it on
SET GLOBAL local_infile = 1;

-- Confirm that it is now ON
SHOW GLOBAL VARIABLES LIKE 'local_infile';