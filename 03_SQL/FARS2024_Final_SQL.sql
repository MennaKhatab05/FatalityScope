
-- Create Old_Data schema if it does not exist --

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'Old_Data')
BEGIN
    EXEC('CREATE SCHEMA Old_Data');
END;
GO

DECLARE @OldTables TABLE (TableName NVARCHAR(128));

INSERT INTO @OldTables (TableName)
VALUES
('accident_cleaned'), ('cevent_cleaned'), ('crashrf_cleaned'),
('damage_cleaned'), ('distract_cleaned'), ('drimpair_cleaned'),
('driverrf_cleaned'), ('drugs_cleaned'), ('factor_cleaned'),
('maneuver_cleaned'), ('MIACC_cleaned'), ('MIDRVACC_cleaned'),
('MIPER_cleaned'), ('nmcrash_cleaned'), ('nmdistract_cleaned'),
('nmimpair_cleaned'), ('nmprior_cleaned'), ('parkwork_cleaned'),
('pbtype_cleaned'), ('personrf_cleaned'), ('pvehiclesf_cleaned'),
('race_cleaned'), ('safetyeq_cleaned'), ('person_cleaned'),
('vehicle_cleaned'), ('vehiclesf_cleaned'), ('vevent_cleaned'),
('violatn_cleaned'), ('vision_cleaned'), ('vpicdecode_cleaned'),
('vpictrailerdecode_cleaned'), ('vsoe_cleaned'), ('weather_cleaned');

DECLARE @TableName NVARCHAR(128);
DECLARE @SQL NVARCHAR(MAX);

DECLARE OldTablesCursor CURSOR LOCAL FAST_FORWARD FOR
SELECT TableName FROM @OldTables;

OPEN OldTablesCursor;
FETCH NEXT FROM OldTablesCursor INTO @TableName;

WHILE @@FETCH_STATUS = 0
BEGIN
    IF OBJECT_ID(N'dbo.' + QUOTENAME(@TableName), N'U') IS NOT NULL
    BEGIN
        SET @SQL = N'ALTER SCHEMA Old_Data TRANSFER dbo.' + QUOTENAME(@TableName) + N';';
        EXEC sp_executesql @SQL;
        PRINT @TableName + ' moved successfully.';
    END
    ELSE IF OBJECT_ID(N'Old_Data.' + QUOTENAME(@TableName), N'U') IS NOT NULL
    BEGIN
        PRINT @TableName + ' is already in Old_Data.';
    END
    ELSE
    BEGIN
        PRINT @TableName + ' was not found.';
    END;

    FETCH NEXT FROM OldTablesCursor INTO @TableName;
END;

CLOSE OldTablesCursor;
DEALLOCATE OldTablesCursor;
GO
---------------------------------------------------------------------------
-- FARS 2024 : 33 sheets -> 12 tables --

--  DROP OLD PROJECT OBJECTS --

DROP VIEW IF EXISTS [dbo].[Executive_Summary];
DROP VIEW IF EXISTS [dbo].[State_Performance];
DROP VIEW IF EXISTS [dbo].[Person_Injury_Summary];

DROP PROCEDURE IF EXISTS [dbo].[GetStateSummary];
DROP PROCEDURE IF EXISTS [dbo].[GetCrashDetails];

DROP TABLE IF EXISTS [dbo].[NONMOTORIST];
DROP TABLE IF EXISTS [dbo].[PERSON_DRUGS];
DROP TABLE IF EXISTS [dbo].[PERSON_FACTORS];
DROP TABLE IF EXISTS [dbo].[PERSON];
DROP TABLE IF EXISTS [dbo].[VEHICLE_TRAILERS];
DROP TABLE IF EXISTS [dbo].[VEHICLE_EVENTS];
DROP TABLE IF EXISTS [dbo].[VEHICLE_FACTORS];
DROP TABLE IF EXISTS [dbo].[PARKED_VEHICLE];
DROP TABLE IF EXISTS [dbo].[VEHICLE];
DROP TABLE IF EXISTS [dbo].[CRASH_EVENTS];
DROP TABLE IF EXISTS [dbo].[CRASH_FACTORS];
DROP TABLE IF EXISTS [dbo].[ACCIDENT];
GO

-- Create Tables --

-- 1) ACCIDENT  <-  accident, MIACC, MIDRVACC

CREATE TABLE ACCIDENT ( [ST_CASE] int PRIMARY KEY, [STATE] int, [STATENAME] varchar(50), [COUNTY] int,
    [COUNTYNAME] varchar(56), [CITYNAME] varchar(76), [MONTH] int, [MONTHNAME] varchar(50), [DAY] int,
    [DAY_WEEK] int, [DAY_WEEKNAME] varchar(50), [YEAR] int, [HOUR] int, [MINUTE] int,
    [ROUTENAME] varchar(96), [RUR_URBNAME] varchar(66), [FUNC_SYSNAME] varchar(66),
    [LATITUDE] decimal(18,8), [LONGITUD] decimal(18,8), [HARM_EVNAME] varchar(266),
    [MAN_COLLNAME] varchar(154), [TYP_INTNAME] varchar(50), [LGT_CONDNAME] varchar(50),
    [WEATHERNAME] varchar(50), [PEDS] int, [PERNOTMVIT] int, [VE_TOTAL] int, [PERSONS] int,
    [PERMVIT] int, [FATALS] int, [Fatality_Rate] decimal(18,2), [EMS_Response_Duration] decimal(18,2),
    [Crash_Severity_Category] varchar(50), [Time_of_Day_Category] varchar(50), [MIACC_A1] int,
    [MIACC_A2] int, [MIACC_A3] int, [MIACC_A4] int, [MIACC_A5] int, [MIACC_A6] int, [MIACC_A7] int,
    [MIACC_A8] int, [MIACC_A9] int, [MIACC_A10] int, [MIDRV_A1] int, [MIDRV_A2] int, [MIDRV_A3] int,
    [MIDRV_A4] int, [MIDRV_A5] int, [MIDRV_A6] int, [MIDRV_A7] int, [MIDRV_A8] int, [MIDRV_A9] int,
    [MIDRV_A10] int
);

INSERT INTO ACCIDENT ( [ST_CASE], [STATE], [STATENAME], [COUNTY], [COUNTYNAME], [CITYNAME], [MONTH],
    [MONTHNAME], [DAY], [DAY_WEEK], [DAY_WEEKNAME], [YEAR], [HOUR], [MINUTE], [ROUTENAME],
    [RUR_URBNAME], [FUNC_SYSNAME], [LATITUDE], [LONGITUD], [HARM_EVNAME], [MAN_COLLNAME], [TYP_INTNAME],
    [LGT_CONDNAME], [WEATHERNAME], [PEDS], [PERNOTMVIT], [VE_TOTAL], [PERSONS], [PERMVIT], [FATALS],
    [Fatality_Rate], [EMS_Response_Duration], [Crash_Severity_Category], [Time_of_Day_Category],
    [MIACC_A1], [MIACC_A2], [MIACC_A3], [MIACC_A4], [MIACC_A5], [MIACC_A6], [MIACC_A7], [MIACC_A8],
    [MIACC_A9], [MIACC_A10], [MIDRV_A1], [MIDRV_A2], [MIDRV_A3], [MIDRV_A4], [MIDRV_A5], [MIDRV_A6],
    [MIDRV_A7], [MIDRV_A8], [MIDRV_A9], [MIDRV_A10])
SELECT a.[ST_CASE], a.[STATE], a.[STATENAME], a.[COUNTY], a.[COUNTYNAME], a.[CITYNAME], a.[MONTH],
    a.[MONTHNAME], a.[DAY], a.[DAY_WEEK], a.[DAY_WEEKNAME], a.[YEAR], a.[HOUR], a.[MINUTE],
    a.[ROUTENAME], a.[RUR_URBNAME], a.[FUNC_SYSNAME], a.[LATITUDE], a.[LONGITUD], a.[HARM_EVNAME],
    a.[MAN_COLLNAME], a.[TYP_INTNAME], a.[LGT_CONDNAME], a.[WEATHERNAME], a.[PEDS], a.[PERNOTMVIT],
    a.[VE_TOTAL], a.[PERSONS], a.[PERMVIT], a.[FATALS], a.[Fatality Rate], a.[EMS Response Duration],
    a.[Crash Severity Category], a.[Time of Day Category], m.[A1], m.[A2], m.[A3], m.[A4], m.[A5],
    m.[A6], m.[A7], m.[A8], m.[A9], m.[A10], d.[A1], d.[A2], d.[A3], d.[A4], d.[A5], d.[A6], d.[A7],
    d.[A8], d.[A9], d.[A10]
FROM [Old_Data].[accident_cleaned] a
LEFT JOIN [Old_Data].[MIACC_cleaned] m ON a.[ST_CASE] = m.[ST_CASE]
LEFT JOIN [Old_Data].[MIDRVACC_cleaned] d ON a.[ST_CASE] = d.[ST_CASE];
GO


-- 2) CRASH_FACTORS  <-  crashrf, weather

CREATE TABLE CRASH_FACTORS (
    [ST_CASE] int,
    [FACTOR_GROUP] varchar(50),
    [FACTOR_CODE] varchar(100),
    [FACTOR_NAME] varchar(500)
);

INSERT INTO CRASH_FACTORS ([ST_CASE], [FACTOR_GROUP], [FACTOR_CODE], [FACTOR_NAME])
SELECT [ST_CASE], 'Crash Related Factor', [CRASHRF], [CRASHRFNAME]
FROM [Old_Data].[crashrf_cleaned];

INSERT INTO CRASH_FACTORS ([ST_CASE], [FACTOR_GROUP], [FACTOR_CODE], [FACTOR_NAME])
SELECT [ST_CASE], 'Weather', [WEATHER], [WEATHERNAME]
FROM [Old_Data].[weather_cleaned];
GO


-- 3) CRASH_EVENTS  <-  cevent

CREATE TABLE CRASH_EVENTS ( [ST_CASE] int, [EVENTNUM] int, [VNUMBER1] int, [AOI1NAME] varchar(122),
    [SOE] int, [SOENAME] varchar(266), [VNUMBER2] int, [AOI2NAME] varchar(122)
);

INSERT INTO CRASH_EVENTS ( [ST_CASE], [EVENTNUM], [VNUMBER1], [AOI1NAME], [SOE], [SOENAME], [VNUMBER2],
    [AOI2NAME])
SELECT [ST_CASE], [EVENTNUM], [VNUMBER1], [AOI1NAME], [SOE], [SOENAME], [VNUMBER2], [AOI2NAME]
FROM [Old_Data].[cevent_cleaned];
GO

-- 4) VEHICLE  <-  vehicle, vpicdecode

CREATE TABLE VEHICLE ( [ST_CASE] int, [VEH_NO] int, [NUMOCCS] int, [HIT_RUN] int,
    [HIT_RUNNAME] varchar(50), [REG_STATNAME] varchar(80), [MOD_YEAR] int, [MAKENAME] varchar(66),
    [VPICMAKENAME] varchar(124), [VPICMODELNAME] varchar(190), [BODY_TYPNAME] varchar(198),
    [VPICBODYCLASSNAME] varchar(218), [GVWR_FROMNAME] varchar(104), [TOW_VEHNAME] varchar(118),
    [SPEC_USENAME] varchar(94), [TRAV_SP] int, [ROLLOVER] int, [ROLLOVERNAME] varchar(50),
    [IMPACT1NAME] varchar(122), [DEFORMEDNAME] varchar(62), [TOWEDNAME] varchar(50), [FIRE_EXP] int,
    [FIRE_EXPNAME] varchar(50), [DEATHS] int, [DR_DRINK] int, [DR_DRINKNAME] varchar(50),
    [L_STATENAME] varchar(86), [M_HARMNAME] varchar(266), [VPIC_VEHICLETYPE] varchar(72),
    [VPIC_BODYCLASS] varchar(160), [VPIC_DRIVETYPE] varchar(50), [VPIC_FUELTYPEPRIMARY] varchar(80),
    [VPIC_PLANTCOUNTRY] varchar(50)
);

INSERT INTO VEHICLE ( [ST_CASE], [VEH_NO], [NUMOCCS], [HIT_RUN], [HIT_RUNNAME], [REG_STATNAME],
    [MOD_YEAR], [MAKENAME], [VPICMAKENAME], [VPICMODELNAME], [BODY_TYPNAME], [VPICBODYCLASSNAME],
    [GVWR_FROMNAME], [TOW_VEHNAME], [SPEC_USENAME], [TRAV_SP], [ROLLOVER], [ROLLOVERNAME],
    [IMPACT1NAME], [DEFORMEDNAME], [TOWEDNAME], [FIRE_EXP], [FIRE_EXPNAME], [DEATHS], [DR_DRINK],
    [DR_DRINKNAME], [L_STATENAME], [M_HARMNAME], [VPIC_VEHICLETYPE], [VPIC_BODYCLASS], [VPIC_DRIVETYPE],
    [VPIC_FUELTYPEPRIMARY], [VPIC_PLANTCOUNTRY])
SELECT v.[ST_CASE], v.[VEH_NO], v.[NUMOCCS], v.[HIT_RUN], v.[HIT_RUNNAME], v.[REG_STATNAME],
    v.[MOD_YEAR], v.[MAKENAME], v.[VPICMAKENAME], v.[VPICMODELNAME], v.[BODY_TYPNAME],
    v.[VPICBODYCLASSNAME], v.[GVWR_FROMNAME], v.[TOW_VEHNAME], v.[SPEC_USENAME], v.[TRAV_SP],
    v.[ROLLOVER], v.[ROLLOVERNAME], v.[IMPACT1NAME], v.[DEFORMEDNAME], v.[TOWEDNAME], v.[FIRE_EXP],
    v.[FIRE_EXPNAME], v.[DEATHS], v.[DR_DRINK], v.[DR_DRINKNAME], v.[L_STATENAME], v.[M_HARMNAME],
    d.[VEHICLETYPE], d.[BODYCLASS], d.[DRIVETYPE], d.[FUELTYPEPRIMARY], d.[PLANTCOUNTRY]
FROM [Old_Data].[vehicle_cleaned] v
LEFT JOIN [Old_Data].[vpicdecode_cleaned] d ON v.[ST_CASE] = d.[ST_CASE] AND v.[VEH_NO] = d.[VEH_NO];
GO

-- 5) PARKED_VEHICLE  <-  parkwork

CREATE TABLE PARKED_VEHICLE ( [ST_CASE] int, [VEH_NO] int, [PMONTH] int, [PDAY] int, [PHOUR] int,
    [PHARM_EVNAME] varchar(120), [PTYPENAME] varchar(142), [PNUMOCCS] int, [PMODYEAR] int,
    [PMAKENAME] varchar(66), [PBODYTYPNAME] varchar(198), [PIMPACT1NAME] varchar(122),
    [PVEH_SEVNAME] varchar(62), [PTOWEDNAME] varchar(50), [PDEATHS] int
);

INSERT INTO PARKED_VEHICLE ( [ST_CASE], [VEH_NO], [PMONTH], [PDAY], [PHOUR], [PHARM_EVNAME],
    [PTYPENAME], [PNUMOCCS], [PMODYEAR], [PMAKENAME], [PBODYTYPNAME], [PIMPACT1NAME], [PVEH_SEVNAME],
    [PTOWEDNAME], [PDEATHS])
SELECT [ST_CASE], [VEH_NO], [PMONTH], [PDAY], [PHOUR], [PHARM_EVNAME], [PTYPENAME], [PNUMOCCS],
    [PMODYEAR], [PMAKENAME], [PBODYTYPNAME], [PIMPACT1NAME], [PVEH_SEVNAME],
    [PTOWEDNAME], [PDEATHS]
FROM [Old_Data].[parkwork_cleaned];
GO


-- 6) VEHICLE_FACTORS  <-  10 factor sheets

CREATE TABLE VEHICLE_FACTORS (
    [ST_CASE] int,
    [VEH_NO] int,
    [FACTOR_GROUP] varchar(50),
    [FACTOR_CODE] varchar(100),
    [FACTOR_NAME] varchar(500)
);

INSERT INTO VEHICLE_FACTORS ([ST_CASE], [VEH_NO], [FACTOR_GROUP], [FACTOR_CODE], [FACTOR_NAME])
SELECT [ST_CASE], [VEH_NO], 'Damaged Area', [DAMAGE], [DAMAGENAME]
FROM [Old_Data].[damage_cleaned];

INSERT INTO VEHICLE_FACTORS ([ST_CASE], [VEH_NO], [FACTOR_GROUP], [FACTOR_CODE], [FACTOR_NAME])
SELECT [ST_CASE], [VEH_NO], 'Driver Distraction', [DRDISTRACT], [DRDISTRACTNAME]
FROM [Old_Data].[distract_cleaned];

INSERT INTO VEHICLE_FACTORS ([ST_CASE], [VEH_NO], [FACTOR_GROUP], [FACTOR_CODE], [FACTOR_NAME])
SELECT [ST_CASE], [VEH_NO], 'Driver Impairment', [DRIMPAIR], [DRIMPAIRNAME]
FROM [Old_Data].[drimpair_cleaned];

INSERT INTO VEHICLE_FACTORS ([ST_CASE], [VEH_NO], [FACTOR_GROUP], [FACTOR_CODE], [FACTOR_NAME])
SELECT [ST_CASE], [VEH_NO], 'Driver Related Factor', [DRIVERRF], [DRIVERRFNAME]
FROM [Old_Data].[driverrf_cleaned];

INSERT INTO VEHICLE_FACTORS ([ST_CASE], [VEH_NO], [FACTOR_GROUP], [FACTOR_CODE], [FACTOR_NAME])
SELECT [ST_CASE], [VEH_NO], 'Vehicle Contributing Circumstance', [VEHICLECC], [VEHICLECCNAME]
FROM [Old_Data].[factor_cleaned];

INSERT INTO VEHICLE_FACTORS ([ST_CASE], [VEH_NO], [FACTOR_GROUP], [FACTOR_CODE], [FACTOR_NAME])
SELECT [ST_CASE], [VEH_NO], 'Driver Maneuver', [MANEUVER], [MANEUVERNAME]
FROM [Old_Data].[maneuver_cleaned];

INSERT INTO VEHICLE_FACTORS ([ST_CASE], [VEH_NO], [FACTOR_GROUP], [FACTOR_CODE])
SELECT [ST_CASE], [VEH_NO], 'Violation Charged', [VIOLATION]
FROM [Old_Data].[violatn_cleaned];

INSERT INTO VEHICLE_FACTORS ([ST_CASE], [VEH_NO], [FACTOR_GROUP], [FACTOR_CODE], [FACTOR_NAME])
SELECT [ST_CASE], [VEH_NO], 'Vision Obstruction', [VISION], [VISIONNAME]
FROM [Old_Data].[vision_cleaned];

INSERT INTO VEHICLE_FACTORS ([ST_CASE], [VEH_NO], [FACTOR_GROUP], [FACTOR_CODE])
SELECT [ST_CASE], [VEH_NO], 'Vehicle Special Factor', [VEHICLESF]
FROM [Old_Data].[vehiclesf_cleaned];

INSERT INTO VEHICLE_FACTORS ([ST_CASE], [VEH_NO], [FACTOR_GROUP], [FACTOR_CODE])
SELECT [ST_CASE], [VEH_NO], 'Parked Vehicle Special Factor', [PVEHICLESF]
FROM [Old_Data].[pvehiclesf_cleaned];
GO


-- 7) VEHICLE_EVENTS  <-  vevent, vsoe

CREATE TABLE VEHICLE_EVENTS ( [ST_CASE] int, [VEH_NO] int, [EVENTNUM] int, [VEVENTNUM] int, [SOE] int,
    [SOENAME] varchar(266), [AOI] int, [AOINAME] varchar(122)
);

INSERT INTO VEHICLE_EVENTS ([ST_CASE], [VEH_NO], [EVENTNUM], [VEVENTNUM], [SOE], [SOENAME], [AOI], [AOINAME])
SELECT e.[ST_CASE], e.[VEH_NO], e.[EVENTNUM], e.[VEVENTNUM], e.[SOE], s.[SOENAME], s.[AOI], s.[AOINAME]
FROM [Old_Data].[vevent_cleaned] e
LEFT JOIN [Old_Data].[vsoe_cleaned] s
    ON e.[ST_CASE] = s.[ST_CASE] AND e.[VEH_NO] = s.[VEH_NO] AND e.[VEVENTNUM] = s.[VEVENTNUM];
GO


-- 8) VEHICLE_TRAILERS  <-  vpictrailerdecode

CREATE TABLE VEHICLE_TRAILERS ( [ST_CASE] int, [VEH_NO] int, [TRAILER_NO] int,
    [VEHICLETYPE] varchar(50), [MAKE] varchar(88), [MODEL] varchar(276), [MODELYEAR] int,
    [BODYCLASS] varchar(56), [TRAILERBODYTYPE] varchar(78), [TRAILERLENGTHFT] int, [AXLESCOUNT] int
);

INSERT INTO VEHICLE_TRAILERS ( [ST_CASE], [VEH_NO], [TRAILER_NO], [VEHICLETYPE], [MAKE], [MODEL],
    [MODELYEAR], [BODYCLASS], [TRAILERBODYTYPE], [TRAILERLENGTHFT], [AXLESCOUNT])
SELECT [ST_CASE], [VEH_NO], [TRAILER_NO], [VEHICLETYPE], [MAKE], [MODEL], [MODELYEAR], [BODYCLASS],
    [TRAILERBODYTYPE], [TRAILERLENGTHFT], [AXLESCOUNT]
FROM [Old_Data].[vpictrailerdecode_cleaned];
GO


-- 9) PERSON  <-  person, MIPER

CREATE TABLE PERSON ( [ST_CASE] int, [VEH_NO] int, [PER_NO] int, [AGE] int, [SEX] int,
    [SEXNAME] varchar(50), [PER_TYP] int, [PER_TYPNAME] varchar(108), [INJ_SEV] int,
    [INJ_SEVNAME] varchar(56), [SEAT_POSNAME] varchar(150), [REST_USENAME] varchar(78),
    [HELM_USENAME] varchar(100), [AIR_BAGNAME] varchar(76), [EJECTIONNAME] varchar(60), [DRINKING] int,
    [DRINKINGNAME] varchar(50), [ALC_RES] int, [ALC_RESNAME] varchar(74), [DRUGS] int,
    [DRUGSNAME] varchar(50), [HOSPITALNAME] varchar(58), [DOANAME] varchar(50), [LAG_HRS] int,
    [HISPANICNAME] varchar(92), [LOCATIONNAME] varchar(128), [MIPER_P1] int, [MIPER_P2] int,
    [MIPER_P3] int, [MIPER_P4] int, [MIPER_P5] int, [MIPER_P6] int, [MIPER_P7] int, [MIPER_P8] int,
    [MIPER_P9] int, [MIPER_P10] int
);

INSERT INTO PERSON ( [ST_CASE], [VEH_NO], [PER_NO], [AGE], [SEX], [SEXNAME], [PER_TYP], [PER_TYPNAME],
    [INJ_SEV], [INJ_SEVNAME], [SEAT_POSNAME], [REST_USENAME], [HELM_USENAME], [AIR_BAGNAME],
    [EJECTIONNAME], [DRINKING], [DRINKINGNAME], [ALC_RES], [ALC_RESNAME], [DRUGS], [DRUGSNAME],
    [HOSPITALNAME], [DOANAME], [LAG_HRS], [HISPANICNAME], [LOCATIONNAME], [MIPER_P1], [MIPER_P2],
    [MIPER_P3], [MIPER_P4], [MIPER_P5], [MIPER_P6], [MIPER_P7], [MIPER_P8], [MIPER_P9], [MIPER_P10])
SELECT p.[ST_CASE], p.[VEH_NO], p.[PER_NO], p.[AGE], p.[SEX], p.[SEXNAME], p.[PER_TYP], p.[PER_TYPNAME],
    p.[INJ_SEV], p.[INJ_SEVNAME], p.[SEAT_POSNAME], p.[REST_USENAME], p.[HELM_USENAME], p.[AIR_BAGNAME],
    p.[EJECTIONNAME], p.[DRINKING], p.[DRINKINGNAME], p.[ALC_RES], p.[ALC_RESNAME], p.[DRUGS],
    p.[DRUGSNAME], p.[HOSPITALNAME], p.[DOANAME], p.[LAG_HRS], p.[HISPANICNAME], p.[LOCATIONNAME],
    m.[P1], m.[P2], m.[P3], m.[P4], m.[P5], m.[P6], m.[P7], m.[P8], m.[P9], m.[P10]
FROM [Old_Data].[person_cleaned] p
LEFT JOIN [Old_Data].[MIPER_cleaned] m
    ON p.[ST_CASE] = m.[ST_CASE] AND p.[VEH_NO] = m.[VEH_NO] AND p.[PER_NO] = m.[PER_NO];
GO


-- 10) PERSON_FACTORS  <-  personrf, race, nm*

CREATE TABLE PERSON_FACTORS (
    [ST_CASE] int,
    [VEH_NO] int,
    [PER_NO] int,
    [FACTOR_GROUP] varchar(50),
    [FACTOR_CODE] varchar(100),
    [FACTOR_NAME] varchar(500)
);

INSERT INTO PERSON_FACTORS ([ST_CASE], [VEH_NO], [PER_NO], [FACTOR_GROUP], [FACTOR_CODE])
SELECT [ST_CASE], [VEH_NO], [PER_NO], 'Person Related Factor', [PERSONRF]
FROM [Old_Data].[personrf_cleaned];

INSERT INTO PERSON_FACTORS ([ST_CASE], [VEH_NO], [PER_NO], [FACTOR_GROUP], [FACTOR_CODE], [FACTOR_NAME])
SELECT [ST_CASE], [VEH_NO], [PER_NO], 'Race', [RACE], [RACENAME]
FROM [Old_Data].[race_cleaned];

INSERT INTO PERSON_FACTORS ([ST_CASE], [VEH_NO], [PER_NO], [FACTOR_GROUP], [FACTOR_CODE], [FACTOR_NAME])
SELECT [ST_CASE], [VEH_NO], [PER_NO], 'Non-Motorist Contributing Circumstance', [NMCC], [NMCCNAME]
FROM [Old_Data].[nmcrash_cleaned];

INSERT INTO PERSON_FACTORS ([ST_CASE], [VEH_NO], [PER_NO], [FACTOR_GROUP], [FACTOR_CODE])
SELECT [ST_CASE], [VEH_NO], [PER_NO], 'Non-Motorist Distraction', [NMDISTRACT]
FROM [Old_Data].[nmdistract_cleaned];

INSERT INTO PERSON_FACTORS ([ST_CASE], [VEH_NO], [PER_NO], [FACTOR_GROUP], [FACTOR_CODE])
SELECT [ST_CASE], [VEH_NO], [PER_NO], 'Non-Motorist Impairment', [NMIMPAIR]
FROM [Old_Data].[nmimpair_cleaned];

INSERT INTO PERSON_FACTORS ([ST_CASE], [VEH_NO], [PER_NO], [FACTOR_GROUP], [FACTOR_CODE], [FACTOR_NAME])
SELECT [ST_CASE], [VEH_NO], [PER_NO], 'Non-Motorist Prior Action', [NMACTION], [NMACTIONNAME]
FROM [Old_Data].[nmprior_cleaned];
GO


-- 11) PERSON_DRUGS  <-  drugs

CREATE TABLE PERSON_DRUGS ( [ST_CASE] int, [VEH_NO] int, [PER_NO] int, [DRUGSPEC] int,
    [DRUGSPECNAME] varchar(58), [DRUGMETHODNAME] varchar(156), [DRUGRES] int,
    [DRUGRESNAME] varchar(200), [DRUGACTQTY] decimal(18,8), [DRUGUOMNAME] varchar(50)
);

INSERT INTO PERSON_DRUGS ( [ST_CASE], [VEH_NO], [PER_NO], [DRUGSPEC], [DRUGSPECNAME], [DRUGMETHODNAME],
    [DRUGRES], [DRUGRESNAME], [DRUGACTQTY], [DRUGUOMNAME])
SELECT [ST_CASE], [VEH_NO], [PER_NO], [DRUGSPEC], [DRUGSPECNAME], [DRUGMETHODNAME], [DRUGRES],
    [DRUGRESNAME], [DRUGACTQTY], [DRUGUOMNAME]
FROM [Old_Data].[drugs_cleaned];
GO


-- 12) NONMOTORIST  <-  safetyeq, pbtype

CREATE TABLE NONMOTORIST ( [ST_CASE] int, [VEH_NO] int, [PER_NO] int, [NMHELMET] int, [NMPROPAD] int,
    [NMOTHPRO] int, [NMREFCLO] int, [NMLIGHT] int, [NMOTHPRE] int, [PBAGE] int, [PBSEXNAME] varchar(50),
    [PBPTYPENAME] varchar(62), [PBCWALKNAME] varchar(50), [PBSWALKNAME] varchar(50),
    [PBSZONENAME] varchar(50), [PEDCTYPENAME] varchar(120), [PEDLOCNAME] varchar(68),
    [PEDPOSNAME] varchar(88), [PEDDIRNAME] varchar(94), [MOTDIRNAME] varchar(70),
    [MOTMANNAME] varchar(50)
);

INSERT INTO NONMOTORIST ( [ST_CASE], [VEH_NO], [PER_NO], [NMHELMET], [NMPROPAD], [NMOTHPRO], [NMREFCLO],
    [NMLIGHT], [NMOTHPRE], [PBAGE], [PBSEXNAME], [PBPTYPENAME], [PBCWALKNAME], [PBSWALKNAME],
    [PBSZONENAME], [PEDCTYPENAME], [PEDLOCNAME], [PEDPOSNAME], [PEDDIRNAME], [MOTDIRNAME], [MOTMANNAME])
SELECT s.[ST_CASE], s.[VEH_NO], s.[PER_NO], s.[NMHELMET], s.[NMPROPAD], s.[NMOTHPRO], s.[NMREFCLO],
    s.[NMLIGHT], s.[NMOTHPRE], b.[PBAGE], b.[PBSEXNAME], b.[PBPTYPENAME], b.[PBCWALKNAME],
    b.[PBSWALKNAME], b.[PBSZONENAME], b.[PEDCTYPENAME], b.[PEDLOCNAME], b.[PEDPOSNAME], b.[PEDDIRNAME],
    b.[MOTDIRNAME], b.[MOTMANNAME]
FROM [Old_Data].[safetyeq_cleaned] s
LEFT JOIN [Old_Data].[pbtype_cleaned] b
    ON s.[ST_CASE] = b.[ST_CASE] AND s.[VEH_NO] = b.[VEH_NO] AND s.[PER_NO] = b.[PER_NO];
GO


-- FOREIGN KEYS --

ALTER TABLE CRASH_FACTORS ADD CONSTRAINT FK_CRASH_FACTORS_Accident FOREIGN KEY ([ST_CASE]) REFERENCES ACCIDENT([ST_CASE]);
GO

ALTER TABLE CRASH_EVENTS ADD CONSTRAINT FK_CRASH_EVENTS_Accident FOREIGN KEY ([ST_CASE]) REFERENCES ACCIDENT([ST_CASE]);
GO

ALTER TABLE VEHICLE ADD CONSTRAINT FK_VEHICLE_Accident FOREIGN KEY ([ST_CASE]) REFERENCES ACCIDENT([ST_CASE]);
GO

ALTER TABLE PARKED_VEHICLE ADD CONSTRAINT FK_PARKED_VEHICLE_Accident FOREIGN KEY ([ST_CASE]) REFERENCES ACCIDENT([ST_CASE]);
GO

ALTER TABLE VEHICLE_FACTORS ADD CONSTRAINT FK_VEHICLE_FACTORS_Accident FOREIGN KEY ([ST_CASE]) REFERENCES ACCIDENT([ST_CASE]);
GO

ALTER TABLE VEHICLE_EVENTS ADD CONSTRAINT FK_VEHICLE_EVENTS_Accident FOREIGN KEY ([ST_CASE]) REFERENCES ACCIDENT([ST_CASE]);
GO

ALTER TABLE VEHICLE_TRAILERS ADD CONSTRAINT FK_VEHICLE_TRAILERS_Accident FOREIGN KEY ([ST_CASE]) REFERENCES ACCIDENT([ST_CASE]);
GO

ALTER TABLE PERSON ADD CONSTRAINT FK_PERSON_Accident FOREIGN KEY ([ST_CASE]) REFERENCES ACCIDENT([ST_CASE]);
GO

ALTER TABLE PERSON_FACTORS ADD CONSTRAINT FK_PERSON_FACTORS_Accident FOREIGN KEY ([ST_CASE]) REFERENCES ACCIDENT([ST_CASE]);
GO

ALTER TABLE PERSON_DRUGS ADD CONSTRAINT FK_PERSON_DRUGS_Accident FOREIGN KEY ([ST_CASE]) REFERENCES ACCIDENT([ST_CASE]);
GO

ALTER TABLE NONMOTORIST ADD CONSTRAINT FK_NONMOTORIST_Accident FOREIGN KEY ([ST_CASE]) REFERENCES ACCIDENT([ST_CASE]);
GO

-- CHECK ROW COUNTS --

SELECT 'ACCIDENT' AS Table_Name, COUNT(*) AS Total_Rows FROM ACCIDENT;
SELECT 'CRASH_FACTORS' AS Table_Name, COUNT(*) AS Total_Rows FROM CRASH_FACTORS;
SELECT 'CRASH_EVENTS' AS Table_Name, COUNT(*) AS Total_Rows FROM CRASH_EVENTS;
SELECT 'VEHICLE' AS Table_Name, COUNT(*) AS Total_Rows FROM VEHICLE;
SELECT 'PARKED_VEHICLE' AS Table_Name, COUNT(*) AS Total_Rows FROM PARKED_VEHICLE;
SELECT 'VEHICLE_FACTORS' AS Table_Name, COUNT(*) AS Total_Rows FROM VEHICLE_FACTORS;
SELECT 'VEHICLE_EVENTS' AS Table_Name, COUNT(*) AS Total_Rows FROM VEHICLE_EVENTS;
SELECT 'VEHICLE_TRAILERS' AS Table_Name, COUNT(*) AS Total_Rows FROM VEHICLE_TRAILERS;
SELECT 'PERSON' AS Table_Name, COUNT(*) AS Total_Rows FROM PERSON;
SELECT 'PERSON_FACTORS' AS Table_Name, COUNT(*) AS Total_Rows FROM PERSON_FACTORS;
SELECT 'PERSON_DRUGS' AS Table_Name, COUNT(*) AS Total_Rows FROM PERSON_DRUGS;
SELECT 'NONMOTORIST' AS Table_Name, COUNT(*) AS Total_Rows FROM NONMOTORIST;
GO


-- ANALYSIS --

SELECT * FROM [ACCIDENT];
--------------------------------------------------------------------
SELECT * FROM [VEHICLE];
--------------------------------------------------------------------
SELECT * FROM [PERSON];
--------------------------------------------------------------------
SELECT * FROM [CRASH_EVENTS]
--------------------------------------------------------------------
SELECT * FROM [CRASH_FACTORS]
--------------------------------------------------------------------
SELECT * FROM [NONMOTORIST]
--------------------------------------------------------------------
SELECT * FROM [PARKED_VEHICLE]
--------------------------------------------------------------------
SELECT * FROM [PERSON_DRUGS]
--------------------------------------------------------------------
SELECT * FROM [PERSON_FACTORS]
--------------------------------------------------------------------
SELECT * FROM [VEHICLE_EVENTS]
--------------------------------------------------------------------
SELECT * FROM [VEHICLE_FACTORS]
--------------------------------------------------------------------
SELECT * FROM [VEHICLE_TRAILERS]
--------------------------------------------------------------------
SELECT [STATENAME] FROM [ACCIDENT]
GROUP BY [STATENAME];
--------------------------------------------------------------------
SELECT [Crash_Severity_Category] FROM [ACCIDENT]
GROUP BY [Crash_Severity_Category];
--------------------------------------------------------------------
SELECT
    [STATENAME],
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities
FROM [ACCIDENT]
GROUP BY [STATENAME]
ORDER BY Total_Fatalities DESC;
-------------------------------------------------------------------
SELECT
    [MONTH],
    [MONTHNAME],
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities
FROM [ACCIDENT]
GROUP BY [MONTH], [MONTHNAME]
ORDER BY [MONTH];
--------------------------------------------------------------------
SELECT
    [Crash_Severity_Category],
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities,
    AVG([Fatality_Rate]) AS Average_Fatality_Rate
FROM [ACCIDENT]
GROUP BY [Crash_Severity_Category]
ORDER BY Total_Crashes DESC;
--------------------------------------------------------------------
SELECT
    [DAY_WEEKNAME],
    [Time_of_Day_Category],
    COUNT([ST_CASE]) AS Total_Crashes
FROM [ACCIDENT]
GROUP BY [DAY_WEEKNAME], [Time_of_Day_Category]
ORDER BY Total_Crashes DESC;
--------------------------------------------------------------------
SELECT
    a.[STATENAME],
    p.[PER_TYPNAME],
    COUNT(p.[PER_NO]) AS Total_Persons
FROM [ACCIDENT] a
LEFT JOIN [PERSON] p ON a.[ST_CASE] = p.[ST_CASE]
GROUP BY a.[STATENAME], p.[PER_TYPNAME]
ORDER BY a.[STATENAME], Total_Persons DESC;
--------------------------------------------------------------------
SELECT
    [PER_TYPNAME],
    [INJ_SEVNAME],
    COUNT([PER_NO]) AS Total_Persons
FROM [PERSON]
GROUP BY [PER_TYPNAME], [INJ_SEVNAME]
ORDER BY [PER_TYPNAME], Total_Persons DESC;
--------------------------------------------------------------------
SELECT
    [BODY_TYPNAME],
    COUNT([VEH_NO]) AS Total_Vehicles,
    SUM([DEATHS]) AS Total_Deaths
FROM [VEHICLE]
GROUP BY [BODY_TYPNAME]
ORDER BY Total_Vehicles DESC;
--------------------------------------------------------------------
SELECT
    [ROLLOVERNAME],
    COUNT([VEH_NO]) AS Total_Vehicles,
    SUM([DEATHS]) AS Total_Deaths
FROM [VEHICLE]
GROUP BY [ROLLOVERNAME]
ORDER BY Total_Vehicles DESC;
--------------------------------------------------------------------
SELECT
    [HIT_RUNNAME],
    COUNT([VEH_NO]) AS Total_Vehicles
FROM [VEHICLE]
GROUP BY [HIT_RUNNAME]
ORDER BY Total_Vehicles DESC;
--------------------------------------------------------------------
SELECT
    [FACTOR_NAME],
    COUNT([VEH_NO]) AS Total_Vehicles
FROM [VEHICLE_FACTORS]
WHERE [FACTOR_GROUP] = 'Driver Distraction'
GROUP BY [FACTOR_NAME]
ORDER BY Total_Vehicles DESC;
--------------------------------------------------------------------
SELECT
    a.[STATENAME],
    cf.[FACTOR_NAME],
    COUNT(cf.[ST_CASE]) AS Total_Crashes
FROM [CRASH_FACTORS] cf
LEFT JOIN [ACCIDENT] a ON cf.[ST_CASE] = a.[ST_CASE]
WHERE cf.[FACTOR_GROUP] = 'Crash Related Factor'
GROUP BY a.[STATENAME], cf.[FACTOR_NAME]
ORDER BY Total_Crashes DESC;
--------------------------------------------------------------------
SELECT
    p.[PER_TYPNAME],
    dr.[DRUGRESNAME],
    COUNT(dr.[PER_NO]) AS Total_Tests
FROM [PERSON_DRUGS] dr
LEFT JOIN [PERSON] p
    ON dr.[ST_CASE] = p.[ST_CASE] AND dr.[VEH_NO] = p.[VEH_NO] AND dr.[PER_NO] = p.[PER_NO]
GROUP BY p.[PER_TYPNAME], dr.[DRUGRESNAME]
ORDER BY Total_Tests DESC;
--------------------------------------------------------------------
SELECT
    a.[STATENAME],
    v.[BODY_TYPNAME],
    p.[INJ_SEVNAME],
    COUNT(p.[PER_NO]) AS Total_Persons
FROM [ACCIDENT] a
LEFT JOIN [VEHICLE] v ON a.[ST_CASE] = v.[ST_CASE]
LEFT JOIN [PERSON] p ON v.[ST_CASE] = p.[ST_CASE] AND v.[VEH_NO] = p.[VEH_NO]
GROUP BY a.[STATENAME], v.[BODY_TYPNAME], p.[INJ_SEVNAME]
ORDER BY Total_Persons DESC;
--------------------------------------------------------------------
SELECT
    [STATENAME],
    SUM([FATALS]) AS Total_Fatalities
FROM [ACCIDENT]
GROUP BY [STATENAME]
HAVING SUM([FATALS]) > 1000
ORDER BY Total_Fatalities DESC;
--------------------------------------------------------------------
SELECT
    CASE
        WHEN [AGE] < 18 THEN 'Under 18'
        WHEN [AGE] BETWEEN 18 AND 29 THEN '18-29'
        WHEN [AGE] BETWEEN 30 AND 44 THEN '30-44'
        WHEN [AGE] BETWEEN 45 AND 64 THEN '45-64'
        ELSE '65+'
    END AS Age_Group,
    COUNT([PER_NO]) AS Fatal_Persons
FROM [PERSON]
WHERE [INJ_SEV] = 4 AND [AGE] BETWEEN 0 AND 120
GROUP BY
    CASE
        WHEN [AGE] < 18 THEN 'Under 18'
        WHEN [AGE] BETWEEN 18 AND 29 THEN '18-29'
        WHEN [AGE] BETWEEN 30 AND 44 THEN '30-44'
        WHEN [AGE] BETWEEN 45 AND 64 THEN '45-64'
        ELSE '65+'
    END
ORDER BY Fatal_Persons DESC;
--------------------------------------------------------------------
SELECT
    [STATENAME],
    SUM([FATALS]) AS Total_Fatalities,
    CASE
        WHEN SUM([FATALS]) >= 2000 THEN 'High'
        WHEN SUM([FATALS]) >= 500 THEN 'Medium'
        ELSE 'Low'
    END AS Danger_Level
FROM [ACCIDENT]
GROUP BY [STATENAME]
ORDER BY Total_Fatalities DESC;
--------------------------------------------------------------------
SELECT
    [STATENAME],
    Total_Fatalities
FROM (
    SELECT
        [STATENAME],
        SUM([FATALS]) AS Total_Fatalities
    FROM [ACCIDENT]
    GROUP BY [STATENAME]
) AS StateFatalities
WHERE Total_Fatalities > 500;
--------------------------------------------------------------------
WITH StateFatalities AS (
    SELECT
        [STATENAME],
        COUNT([ST_CASE]) AS Total_Crashes,
        SUM([FATALS]) AS Total_Fatalities
    FROM [ACCIDENT]
    GROUP BY [STATENAME]
)
SELECT
    [STATENAME],
    Total_Crashes,
    Total_Fatalities
FROM StateFatalities
WHERE Total_Fatalities > 1000
ORDER BY Total_Fatalities DESC;
--------------------------------------------------------------------
WITH PersonInjury AS (
    SELECT
        [PER_TYPNAME],
        [INJ_SEVNAME],
        COUNT([PER_NO]) AS Total_Persons
    FROM [PERSON]
    GROUP BY [PER_TYPNAME], [INJ_SEVNAME]
)
SELECT
    [PER_TYPNAME],
    [INJ_SEVNAME],
    Total_Persons
FROM PersonInjury
ORDER BY [PER_TYPNAME];
--------------------------------------------------------------------
SELECT
    [RUR_URBNAME],
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities
FROM [ACCIDENT]
GROUP BY [RUR_URBNAME]
ORDER BY Total_Crashes DESC;
--------------------------------------------------------------------
SELECT
    [ROUTENAME],
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities
FROM [ACCIDENT]
GROUP BY [ROUTENAME]
ORDER BY Total_Crashes DESC;
--------------------------------------------------------------------
SELECT
    [LGT_CONDNAME],
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities
FROM [ACCIDENT]
GROUP BY [LGT_CONDNAME]
ORDER BY Total_Crashes DESC;
--------------------------------------------------------------------
SELECT
    [WEATHERNAME],
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities
FROM [ACCIDENT]
GROUP BY [WEATHERNAME]
ORDER BY Total_Crashes DESC;
--------------------------------------------------------------------
SELECT
    [MAN_COLLNAME],
    COUNT([ST_CASE]) AS Total_Crashes
FROM [ACCIDENT]
GROUP BY [MAN_COLLNAME]
ORDER BY Total_Crashes DESC;
--------------------------------------------------------------------
SELECT
    [HARM_EVNAME],
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities
FROM [ACCIDENT]
GROUP BY [HARM_EVNAME]
ORDER BY Total_Crashes DESC;
--------------------------------------------------------------------
SELECT
    [HOUR],
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities
FROM [ACCIDENT]
WHERE [HOUR] BETWEEN 0 AND 23
GROUP BY [HOUR]
ORDER BY [HOUR];
--------------------------------------------------------------------
SELECT
    CASE
        WHEN [HOUR] BETWEEN 0 AND 5 THEN 'Night'
        WHEN [HOUR] BETWEEN 6 AND 11 THEN 'Morning'
        WHEN [HOUR] BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS Day_Period,
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities
FROM [ACCIDENT]
WHERE [HOUR] BETWEEN 0 AND 23
GROUP BY
    CASE
        WHEN [HOUR] BETWEEN 0 AND 5 THEN 'Night'
        WHEN [HOUR] BETWEEN 6 AND 11 THEN 'Morning'
        WHEN [HOUR] BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END
ORDER BY Total_Crashes DESC;
--------------------------------------------------------------------
SELECT
    [STATENAME],
    [COUNTYNAME],
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities
FROM [ACCIDENT]
GROUP BY [STATENAME], [COUNTYNAME]
HAVING SUM([FATALS]) > 50
ORDER BY Total_Fatalities DESC;
--------------------------------------------------------------------
SELECT
    [STATENAME],
    SUM([PEDS]) AS Total_Pedestrians,
    SUM([PERNOTMVIT]) AS Total_Non_Motorists
FROM [ACCIDENT]
GROUP BY [STATENAME]
HAVING SUM([PEDS]) > 100
ORDER BY Total_Pedestrians DESC;
--------------------------------------------------------------------
SELECT
    [SEXNAME],
    [INJ_SEVNAME],
    COUNT([PER_NO]) AS Total_Persons
FROM [PERSON]
GROUP BY [SEXNAME], [INJ_SEVNAME]
ORDER BY [SEXNAME], Total_Persons DESC;
--------------------------------------------------------------------
SELECT
    [REST_USENAME],
    COUNT([PER_NO]) AS Fatal_Persons
FROM [PERSON]
WHERE [INJ_SEV] = 4
GROUP BY [REST_USENAME]
ORDER BY Fatal_Persons DESC;
--------------------------------------------------------------------
SELECT
    [HELM_USENAME],
    COUNT([PER_NO]) AS Total_Persons
FROM [PERSON]
WHERE [INJ_SEV] = 4
GROUP BY [HELM_USENAME]
ORDER BY Total_Persons DESC;
--------------------------------------------------------------------
SELECT
    [EJECTIONNAME],
    COUNT([PER_NO]) AS Total_Persons
FROM [PERSON]
GROUP BY [EJECTIONNAME]
ORDER BY Total_Persons DESC;
--------------------------------------------------------------------
SELECT
    [PER_TYPNAME],
    [DRINKINGNAME],
    COUNT([PER_NO]) AS Total_Persons
FROM [PERSON]
GROUP BY [PER_TYPNAME], [DRINKINGNAME]
ORDER BY [PER_TYPNAME], Total_Persons DESC;
--------------------------------------------------------------------
SELECT
    CASE
        WHEN [ALC_RES] = 0 THEN 'Zero'
        WHEN [ALC_RES] BETWEEN 1 AND 79 THEN 'Under Legal Limit'
        WHEN [ALC_RES] BETWEEN 80 AND 940 THEN 'Over Legal Limit'
        ELSE 'Not Tested / Unknown'
    END AS Alcohol_Level,
    COUNT([PER_NO]) AS Total_Persons
FROM [PERSON]
GROUP BY
    CASE
        WHEN [ALC_RES] = 0 THEN 'Zero'
        WHEN [ALC_RES] BETWEEN 1 AND 79 THEN 'Under Legal Limit'
        WHEN [ALC_RES] BETWEEN 80 AND 940 THEN 'Over Legal Limit'
        ELSE 'Not Tested / Unknown'
    END
ORDER BY Total_Persons DESC;
--------------------------------------------------------------------
SELECT
    CASE
        WHEN [AGE] < 18 THEN 'Under 18'
        WHEN [AGE] BETWEEN 18 AND 29 THEN '18-29'
        WHEN [AGE] BETWEEN 30 AND 44 THEN '30-44'
        WHEN [AGE] BETWEEN 45 AND 64 THEN '45-64'
        ELSE '65+'
    END AS Age_Group,
    [INJ_SEVNAME],
    COUNT([PER_NO]) AS Total_Persons
FROM [PERSON]
WHERE [AGE] BETWEEN 0 AND 120
GROUP BY
    CASE
        WHEN [AGE] < 18 THEN 'Under 18'
        WHEN [AGE] BETWEEN 18 AND 29 THEN '18-29'
        WHEN [AGE] BETWEEN 30 AND 44 THEN '30-44'
        WHEN [AGE] BETWEEN 45 AND 64 THEN '45-64'
        ELSE '65+'
    END,
    [INJ_SEVNAME]
ORDER BY Age_Group, Total_Persons DESC;
--------------------------------------------------------------------
SELECT
    [MAKENAME],
    COUNT([VEH_NO]) AS Total_Vehicles,
    SUM([DEATHS]) AS Total_Deaths
FROM [VEHICLE]
GROUP BY [MAKENAME]
HAVING COUNT([VEH_NO]) > 500
ORDER BY Total_Vehicles DESC;
--------------------------------------------------------------------
SELECT
    CASE
        WHEN [MOD_YEAR] BETWEEN 1900 AND 1999 THEN 'Before 2000'
        WHEN [MOD_YEAR] BETWEEN 2000 AND 2009 THEN '2000-2009'
        WHEN [MOD_YEAR] BETWEEN 2010 AND 2019 THEN '2010-2019'
        WHEN [MOD_YEAR] BETWEEN 2020 AND 2030 THEN '2020 and later'
        ELSE 'Unknown'
    END AS Model_Year_Group,
    COUNT([VEH_NO]) AS Total_Vehicles,
    SUM([DEATHS]) AS Total_Deaths
FROM [VEHICLE]
GROUP BY
    CASE
        WHEN [MOD_YEAR] BETWEEN 1900 AND 1999 THEN 'Before 2000'
        WHEN [MOD_YEAR] BETWEEN 2000 AND 2009 THEN '2000-2009'
        WHEN [MOD_YEAR] BETWEEN 2010 AND 2019 THEN '2010-2019'
        WHEN [MOD_YEAR] BETWEEN 2020 AND 2030 THEN '2020 and later'
        ELSE 'Unknown'
    END
ORDER BY Total_Vehicles DESC;
--------------------------------------------------------------------
SELECT
    CASE
        WHEN [TRAV_SP] BETWEEN 1 AND 30 THEN 'Up to 30'
        WHEN [TRAV_SP] BETWEEN 31 AND 55 THEN '31-55'
        WHEN [TRAV_SP] BETWEEN 56 AND 75 THEN '56-75'
        WHEN [TRAV_SP] BETWEEN 76 AND 151 THEN 'Above 75'
        ELSE 'Stopped / Unknown'
    END AS Speed_Group,
    COUNT([VEH_NO]) AS Total_Vehicles,
    SUM([DEATHS]) AS Total_Deaths
FROM [VEHICLE]
GROUP BY
    CASE
        WHEN [TRAV_SP] BETWEEN 1 AND 30 THEN 'Up to 30'
        WHEN [TRAV_SP] BETWEEN 31 AND 55 THEN '31-55'
        WHEN [TRAV_SP] BETWEEN 56 AND 75 THEN '56-75'
        WHEN [TRAV_SP] BETWEEN 76 AND 151 THEN 'Above 75'
        ELSE 'Stopped / Unknown'
    END
ORDER BY Total_Vehicles DESC;
--------------------------------------------------------------------
SELECT
    a.[STATENAME],
    COUNT(v.[VEH_NO]) AS Rollover_Vehicles
FROM [ACCIDENT] a
LEFT JOIN [VEHICLE] v ON a.[ST_CASE] = v.[ST_CASE]
WHERE v.[ROLLOVER] > 0
GROUP BY a.[STATENAME]
ORDER BY Rollover_Vehicles DESC;
--------------------------------------------------------------------
SELECT
    a.[STATENAME],
    COUNT(v.[VEH_NO]) AS Hit_Run_Vehicles
FROM [ACCIDENT] a
LEFT JOIN [VEHICLE] v ON a.[ST_CASE] = v.[ST_CASE]
WHERE v.[HIT_RUN] = 1
GROUP BY a.[STATENAME]
ORDER BY Hit_Run_Vehicles DESC;
--------------------------------------------------------------------
SELECT
    [FACTOR_NAME],
    COUNT([VEH_NO]) AS Total_Vehicles
FROM [VEHICLE_FACTORS]
WHERE [FACTOR_GROUP] = 'Driver Impairment'
GROUP BY [FACTOR_NAME]
ORDER BY Total_Vehicles DESC;
--------------------------------------------------------------------
SELECT
    [FACTOR_NAME],
    COUNT([VEH_NO]) AS Total_Vehicles
FROM [VEHICLE_FACTORS]
WHERE [FACTOR_GROUP] = 'Driver Maneuver'
GROUP BY [FACTOR_NAME]
ORDER BY Total_Vehicles DESC;
--------------------------------------------------------------------
SELECT
    [FACTOR_GROUP],
    COUNT([VEH_NO]) AS Total_Rows
FROM [VEHICLE_FACTORS]
GROUP BY [FACTOR_GROUP]
ORDER BY Total_Rows DESC;
--------------------------------------------------------------------
SELECT
    [SOENAME],
    COUNT([ST_CASE]) AS Total_Events
FROM [CRASH_EVENTS]
GROUP BY [SOENAME]
HAVING COUNT([ST_CASE]) > 1000
ORDER BY Total_Events DESC;
--------------------------------------------------------------------
SELECT
    [PTYPENAME],
    COUNT([VEH_NO]) AS Total_Parked_Vehicles,
    SUM([PDEATHS]) AS Total_Deaths
FROM [PARKED_VEHICLE]
GROUP BY [PTYPENAME]
ORDER BY Total_Parked_Vehicles DESC;
--------------------------------------------------------------------
SELECT
    [PBPTYPENAME],
    [PEDLOCNAME],
    COUNT([PER_NO]) AS Total_Persons
FROM [NONMOTORIST]
GROUP BY [PBPTYPENAME], [PEDLOCNAME]
ORDER BY Total_Persons DESC;
--------------------------------------------------------------------
SELECT
    a.[STATENAME],
    a.[LGT_CONDNAME],
    COUNT(n.[PER_NO]) AS Total_Non_Motorists
FROM [NONMOTORIST] n
LEFT JOIN [ACCIDENT] a ON n.[ST_CASE] = a.[ST_CASE]
GROUP BY a.[STATENAME], a.[LGT_CONDNAME]
ORDER BY Total_Non_Motorists DESC;
--------------------------------------------------------------------
SELECT
    [DRUGSPECNAME],
    COUNT([PER_NO]) AS Total_Tests
FROM [PERSON_DRUGS]
GROUP BY [DRUGSPECNAME]
HAVING COUNT([PER_NO]) > 500
ORDER BY Total_Tests DESC;
--------------------------------------------------------------------
SELECT
    a.[STATENAME],
    COUNT(p.[PER_NO]) AS Fatal_Persons
FROM [ACCIDENT] a
LEFT JOIN [PERSON] p ON a.[ST_CASE] = p.[ST_CASE]
WHERE p.[INJ_SEV] = 4
GROUP BY a.[STATENAME]
ORDER BY Fatal_Persons DESC;
--------------------------------------------------------------------
SELECT
    [LGT_CONDNAME],
    [WEATHERNAME],
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities
FROM [ACCIDENT]
GROUP BY [LGT_CONDNAME], [WEATHERNAME]
HAVING SUM([FATALS]) > 100
ORDER BY Total_Fatalities DESC;
--------------------------------------------------------------------
SELECT
    [MAKENAME],
    Total_Vehicles
FROM (
    SELECT
        [MAKENAME],
        COUNT([VEH_NO]) AS Total_Vehicles
    FROM [VEHICLE]
    GROUP BY [MAKENAME]
) AS MakeCount
WHERE Total_Vehicles > 1000
ORDER BY Total_Vehicles DESC;
--------------------------------------------------------------------
WITH CountyCrashes AS (
    SELECT
        [STATENAME],
        [COUNTYNAME],
        COUNT([ST_CASE]) AS Total_Crashes,
        SUM([FATALS]) AS Total_Fatalities
    FROM [ACCIDENT]
    GROUP BY [STATENAME], [COUNTYNAME]
)
SELECT
    [STATENAME],
    [COUNTYNAME],
    Total_Crashes,
    Total_Fatalities
FROM CountyCrashes
WHERE Total_Crashes > 100
ORDER BY Total_Crashes DESC;
--------------------------------------------------------------------
WITH BodyTypeSummary AS (
    SELECT
        [BODY_TYPNAME],
        COUNT([VEH_NO]) AS Total_Vehicles,
        SUM([DEATHS]) AS Total_Deaths
    FROM [VEHICLE]
    GROUP BY [BODY_TYPNAME]
)
SELECT
    [BODY_TYPNAME],
    Total_Vehicles,
    Total_Deaths
FROM BodyTypeSummary
WHERE Total_Vehicles > 500
ORDER BY Total_Deaths DESC;
GO
--------------------------------------------------------------------

-- VIEWS -- 

CREATE VIEW Executive_Summary AS
SELECT
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities,
    SUM([VE_TOTAL]) AS Total_Vehicles,
    SUM([PERSONS]) AS Total_Persons
FROM [ACCIDENT];
GO

SELECT * FROM Executive_Summary;
GO
--------------------------------------------------------------------
CREATE VIEW State_Performance AS
SELECT
    [STATENAME],
    COUNT([ST_CASE]) AS Total_Crashes,
    SUM([FATALS]) AS Total_Fatalities,
    SUM([PERSONS]) AS Total_Persons
FROM [ACCIDENT]
GROUP BY [STATENAME];
GO

SELECT * FROM State_Performance;
GO
--------------------------------------------------------------------
CREATE VIEW Person_Injury_Summary AS
SELECT
    [PER_TYPNAME],
    [INJ_SEVNAME],
    COUNT([PER_NO]) AS Total_Persons
FROM [PERSON]
GROUP BY [PER_TYPNAME], [INJ_SEVNAME];
GO

SELECT * FROM Person_Injury_Summary;
GO
--------------------------------------------------------------------

-- PROCEDURES --

CREATE PROCEDURE GetStateSummary
    @StateName VARCHAR(100)
AS
BEGIN
    SELECT
        [STATENAME],
        COUNT([ST_CASE]) AS Total_Crashes,
        SUM([FATALS]) AS Total_Fatalities,
        SUM([VE_TOTAL]) AS Total_Vehicles,
        SUM([PERSONS]) AS Total_Persons
    FROM [ACCIDENT]
    WHERE [STATENAME] = @StateName
    GROUP BY [STATENAME];
END;
GO

EXEC GetStateSummary @StateName = 'Alabama';
EXEC GetStateSummary @StateName = 'Texas';
GO
--------------------------------------------------------------------
CREATE PROCEDURE GetCrashDetails
    @ST_CASE INT
AS
BEGIN
    SELECT
        a.[ST_CASE],
        a.[STATENAME],
        a.[MONTHNAME],
        a.[FATALS],
        p.[VEH_NO],
        p.[PER_NO],
        p.[PER_TYPNAME],
        p.[AGE],
        p.[SEXNAME],
        p.[INJ_SEVNAME]
    FROM [ACCIDENT] a
    LEFT JOIN [PERSON] p ON a.[ST_CASE] = p.[ST_CASE]
    WHERE a.[ST_CASE] = @ST_CASE
    ORDER BY p.[VEH_NO], p.[PER_NO];
END;
GO

EXEC GetCrashDetails @ST_CASE = 10001;
EXEC GetCrashDetails @ST_CASE = 10147;
GO
--------------------------------------------------------------------
