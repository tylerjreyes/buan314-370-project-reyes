# Data audit (raw data, before cleaning)

_Written by scripts/02_audit_raw_data.R on 2026-11-30 15:40 PST. Report only: nothing was fixed, dropped or saved._

- **Bacteria file:** safetoswim_geomeans_2020-present.csv, 631,235 rows x 81 columns.
- **Project scope** (used below where marked): San Diego County (ParentProject contains "San Diego"), enterococcus, ddPCR method, 2022-05-05 to 2025-12-31: 14,643 rows at 78 stations. This is a filter for the audit only; no rows were removed from any file.
- **Rainfall file:** noaa_rainfall_USW00023188_2021-10_2025-12.csv, 1553 rows x 4 columns.

## Column profile: whole bacteria file

| Column | Type | Share missing | Distinct values | Minimum | Median | Mean | Maximum | Most common values (count) |
|---|---|---|---|---|---|---|---|---|
| Program | text | 0.0% | 58 |  |  |  |  | BeachWatch (549,462); National Pollutant Discharge Elimination ( 17,020); Surface Water Ambient Monitoring Program ( 12,824) |
| ParentProject | text | 0.2% | 121 |  |  |  |  | BeachWatch_Orange County (148,079); BeachWatch_Los Angeles County (115,939); BeachWatch_San Diego County ( 94,034) |
| Project | text | 0.2% | 445 |  |  |  |  | BeachWatch_Orange County (148,079); BeachWatch_Los Angeles County (115,939); BeachWatch_San Diego County ( 94,034) |
| StationName | text | 0.0% | 2,633 |  |  |  |  | MDRH-1 (5,839); DHS113-Manhattan Beach, Los Angeles (4,937); DHS115-Hermosa Beach, Los Angeles (4,892) |
| StationCode | text | 0.0% | 2,671 |  |  |  |  | MDRH-1 (5,839); DHS113 (4,937); DHS115 (4,892) |
| SampleDate | date/time | 0.0% | 3,830 | 2020-01-01 |  |  | 2026-10-28 | 2025-05-27 (1,102); 2023-09-05 (1,096); 2022-07-05 (1,066) |
| CollectionTime | date/time | 0.2% | 1,826 | 1899-12-30 00:00:00 |  |  | 1900-01-01 23:59:00 | 1900-01-01 00:00:00 (134,311); 1900-01-01 09:30:00 (  5,640); 1900-01-01 09:00:00 (  5,604) |
| LocationCode | text | 0.2% | 25 |  |  |  |  | SurfZone (552,772); Not Recorded ( 42,367); Bank ( 14,810) |
| CollectionDepth | numeric | 0.2% | 39 | -88 | -88 | -80.9 | 98 |  |
| UnitCollectionDepth | text | 0.2% | 6 |  |  |  |  | NR (549,462); m ( 68,777); M (  5,872) |
| SampleTypeCode | text | 0.2% | 8 |  |  |  |  | Grab (628,945); Integrated (    389); Not Recorded (    370) |
| CollectionReplicate | numeric | 0.0% | 1 | 1 | 1 | 1 | 1 |  |
| ResultsReplicate | numeric | 0.0% | 1 | 1 | 1 | 1 | 1 |  |
| LabBatch | text | 1.4% | 25,168 |  |  |  |  | BT290 (657); ER528 (410); KS202 (396) |
| LabSampleID | text | 5.2% | 26,035 |  |  |  |  | Not Recorded (549,462); TC MLS G01 (    143); CTL(1)-G-01 (    108) |
| MatrixName | text | 0.0% | 2 |  |  |  |  | samplewater (624,209); runoff (  7,026) |
| MethodName | text | 0.2% | 28 |  |  |  |  | Colilert-18 (186,465); SM 9222 B (106,929); Enterolert (106,633) |
| Analyte | text | 0.0% | 4 |  |  |  |  | Enterococcus (207,767); Coliform, Total (200,737); Coliform, Fecal (118,108) |
| Unit | text | 0.0% | 3 |  |  |  |  | MPN/100 mL (389,863); CFU/100 mL (226,683); copies/100 mL ( 14,689) |
| Result | numeric | 0.4% | 10,486 | -1,000 | 17 | 3,665 | 22,040,000 |  |
| Observation | empty | 100.0% | 0 |  |  |  |  |  |
| MDL | numeric | 0.3% | 45 | -88 | 1 | 1.909 | 20,000 |  |
| RL | numeric | 0.3% | 42 | -88 | 10 | 12.01 | 200,000 |  |
| ResultQualCode | text | 0.2% | 7 |  |  |  |  | = (375,682); < (212,256); >= ( 25,529) |
| QACode | text | 0.2% | 71 |  |  |  |  | NR (552,047); None ( 45,300); J ( 16,055) |
| BatchVerification | text | 1.8% | 6 |  |  |  |  | NR (592,907); VAC (  9,659); VAF (  9,408) |
| ComplianceCode | text | 0.3% | 6 |  |  |  |  | NR (601,813); Com ( 25,642); Qual (  1,430) |
| SampleComments | text | 92.2% | 2,448 |  |  |  |  | OPEN (15,495); Estimated ( 6,337); NMSO ( 5,534) |
| CollectionComments | text | 93.2% | 298 |  |  |  |  | OPEN (15,495); Estimated ( 6,337); none ( 5,686) |
| ResultsComments | text | 99.5% | 438 |  |  |  |  | RL for analyte does not meet the SWAMP/  (453); none (442); [1439.5, infinite] (164) |
| BatchComments | text | 97.9% | 560 |  |  |  |  | None (892); QA/DM:Portion of coliforms did not meet  (514); Enterococcus (467) |
| EventCode | text | 0.2% | 4 |  |  |  |  | wq (549,462); WQ ( 74,781); BA (  5,694) |
| ProtocolCode | text | 0.2% | 65 |  |  |  |  | Not Recorded (582,670); QAPP_for_Coastal_Receiving_Waters_Monito (  5,711); MBC_SOP_FIB (  5,686) |
| SampleAgency | text | 0.2% | 143 |  |  |  |  | OCEHD (148,079); DH (115,939); CSDDEH ( 94,034) |
| GroupSamples | empty | 100.0% | 0 |  |  |  |  |  |
| CollectionMethodName | text | 0.2% | 7 |  |  |  |  | Water_Grab (627,093); Not Recorded (  1,540); Not Applicable (    758) |
| TargetLatitude | numeric | 0.0% | 2,529 | -88 | 33.76 | 34.09 | 42.11 |  |
| TargetLongitude | numeric | 0.0% | 2,461 | -124.5 | -118.3 | -118.9 | -88 |  |
| CollectionDeviceDescription | text | 0.2% | 18 |  |  |  |  | Not Recorded (580,490); Individual Collection by hand ( 24,311); Individual Collection by pole sampler (  7,222) |
| CalibrationDate | date/time | 91.1% | 1 | 1950-01-01 |  |  | 1950-01-01 | 1950-01-01 (55,967) |
| PositionWaterColumn | text | 0.3% | 13 |  |  |  |  | Not Recorded (550,916); Surface ( 26,179); Not Applicable ( 22,130) |
| PrepPreservationName | text | 0.2% | 8 |  |  |  |  | Not Recorded (576,993); None ( 31,948); FieldDechlorination ( 12,544) |
| PrepPreservationDate | date/time | 0.2% | 4,036 | 1950-01-01 |  |  | 2026-09-22 12:20:00 | 1950-01-01 (457,009); 1950-01-01 00:00:00 (151,272); 2020-12-28 00:00:00 (     54) |
| DigestExtractMethod | text | 0.2% | 10 |  |  |  |  | Not Recorded (576,079); None ( 53,753); SM 9221 B/E (     50) |
| DigestExtractDate | date/time | 0.2% | 478 | 1950-01-01 |  |  | 2026-06-05 00:00:00 | 1950-01-01 (549,465); 1950-01-01 00:00:00 ( 79,050); 2021-01-29 (     36) |
| AnalysisDate | date/time | 0.2% | 8,629 | 1950-01-01 |  |  | 2026-09-22 12:43:00 | 1950-01-01 (326,625); 1950-01-01 00:00:00 (224,066); 2025-01-27 00:00:00 (    171) |
| DilutionFactor | numeric | 0.2% | 34 | 0 | 1 | 4.048 | 10,000 |  |
| ExpectedValue | numeric | 12.9% | 4 | -88 | 0 | -0.01417 | 10 |  |
| LabAgency | text | 1.4% | 94 |  |  |  |  | OCEHD (96,099); CLAEMD (73,598); CSDDEH (66,651) |
| SubmittingAgency | text | 1.5% | 111 |  |  |  |  | OCEHD (96,099); CLAEMD (73,598); CSDDEH (66,621) |
| SubmissionCode | text | 1.4% | 5 |  |  |  |  | NR (581,484); A ( 38,328); A,MD (  2,045) |
| OccupationMethod | text | 98.5% | 11 |  |  |  |  | Walk In (8,597); From Dock (  484); RV (  353) |
| StartingBank | text | 98.6% | 3 |  |  |  |  | LB (5,759); RB (3,013); NR (  105) |
| DistanceFromBank | numeric | 99.9% | 22 | -88 | 0.1 | 0.4681 | 15 |  |
| UnitDistanceFromBank | text | 99.9% | 1 |  |  |  |  | m (473) |
| StreamWidth | numeric | 91.2% | 105 | -88 | -88 | -87.03 | 42 |  |
| UnitStreamWidth | text | 99.8% | 1 |  |  |  |  | m (1,341) |
| StationWaterDepth | numeric | 99.9% | 63 | -88 | 0.2 | -1.363 | 16 |  |
| UnitStationWaterDepth | text | 99.8% | 1 |  |  |  |  | m (1,340) |
| LocationDetailWQComments | text | 99.9% | 137 |  |  |  |  | No livestock present. (42); no livestock (22); Other hydromodification of Bridge locate (19) |
| ChannelWidth | empty | 100.0% | 0 |  |  |  |  |  |
| UpstreamLength | empty | 100.0% | 0 |  |  |  |  |  |
| DownStreamLength | empty | 100.0% | 0 |  |  |  |  |  |
| TotalReach | empty | 100.0% | 0 |  |  |  |  |  |
| LocationDetailBAComments | empty | 100.0% | 0 |  |  |  |  |  |
| SampleID | text | 3.1% | 17,035 |  |  |  |  | Not Recorded (549,462); SDR-FC1 G01 (    748); SDR-FC2 G01 (    747) |
| DW_AnalyteName | text | 0.2% | 4 |  |  |  |  | Enterococcus (207,767); Coliform, Total (200,737); Coliform, Fecal (118,108) |
| Datum | text | 0.0% | 17 |  |  |  |  | NR (542,294); WGS84 ( 52,322); NAD83 ( 36,186) |
| DataSource | text | 0.0% | 3 |  |  |  |  | BeachWatch (549,462); CEDEN ( 80,478); Central Valley Water Board (  1,295) |
| SampleDateTime | date/time | 0.0% | 143,076 | 2020-01-01 07:32:00 |  |  | 2026-10-28 13:25:00 | 2023-07-05 00:00:00 (335); 2020-02-18 00:00:00 (318); 2021-02-16 00:00:00 (310) |
| RegionNumber | text | 5.2% | 10 |  |  |  |  | 4 (166,267); 9 (165,852); 8 ( 86,033) |
| DataQuality | text | 0.0% | 5 |  |  |  |  | Unknown data quality (594,344); Passed ( 22,099); Some review needed (  8,722) |
| DataQualityIndicator | text | 3.5% | 46 |  |  |  |  | QACode:NR; BatchVerification:NR (551,086); BatchVerification:NR ( 41,821); Datum:NR (  4,283) |
| ResultSub | numeric | 0.0% | 11,130 | 0.0125 | 17 | 3,653 | 22,040,000 |  |
| ResultSubComments | text | 0.0% | 4 |  |  |  |  | No substitution (626,432); Nondetect: result substituted with half  (  4,243); Result substituted with half the MDL (    552) |
| GeoMean_30Day | numeric | 0.0% | 180,743 | 0.013 | 20.7 | 2,223 | 18,800,000 |  |
| Count_30Day | numeric | 0.0% | 48 | 1 | 5 | 6.848 | 48 |  |
| CutoffDate_30Day | date/time | 0.0% | 143,076 | 2019-12-02 07:32:00 |  |  | 2026-09-28 13:25:00 | 2023-06-05 00:00:00 (335); 2020-01-19 00:00:00 (318); 2021-01-17 00:00:00 (310) |
| GeoMean_6Week | numeric | 0.0% | 189,090 | 0.013 | 21.1 | 2,170 | 18,800,000 |  |
| Count_6Week | numeric | 0.0% | 62 | 1 | 7 | 9.112 | 62 |  |
| CutoffDate_6Week | date/time | 0.0% | 143,076 | 2019-11-20 07:32:00 |  |  | 2026-09-16 13:25:00 | 2023-05-24 00:00:00 (335); 2020-01-07 00:00:00 (318); 2021-01-05 00:00:00 (310) |

## Column profile: project scope (columns the project uses)

| Column | Type | Share missing | Distinct values | Minimum | Median | Mean | Maximum | Most common values (count) |
|---|---|---|---|---|---|---|---|---|
| StationCode | text | 0.0% | 78 |  |  |  |  | IB-068 (1,166); IB-079 (1,166); EH-030 (1,162) |
| StationName | text | 0.0% | 78 |  |  |  |  | IB-068 (1,166); IB-079 (1,166); EH-030-Imperial Beach pier area, San Die (1,162) |
| SampleDate | date/time | 0.0% | 1,195 | 2022-05-05 |  |  | 2025-12-31 | 2023-08-01 (22); 2023-05-04 (21); 2023-09-06 (21) |
| CollectionTime | date/time | 0.0% | 244 | 1900-01-01 05:38:00 |  |  | 1900-01-01 15:51:00 | 1900-01-01 06:30:00 (264); 1900-01-01 06:45:00 (243); 1900-01-01 06:40:00 (239) |
| SampleDateTime | date/time | 0.0% | 14,260 | 2022-05-05 06:07:00 |  |  | 2025-12-31 08:32:00 | 2023-05-30 06:20:00 (3); 2023-06-15 06:50:00 (3); 2023-07-12 06:15:00 (3) |
| MethodName | text | 0.0% | 1 |  |  |  |  | ddPCR (14,643) |
| Unit | text | 0.0% | 1 |  |  |  |  | copies/100 mL (14,643) |
| Result | numeric | 0.0% | 8,383 | 0 | 2,165 | 59,580 | 4,000,000 |  |
| ResultQualCode | text | 0.0% | 3 |  |  |  |  | = (12,983); < ( 1,639); > (    21) |
| MDL | numeric | 0.0% | 3 | 0 | 1 | 0.9792 | 2 |  |
| RL | numeric | 0.0% | 3 | 0 | 1 | 0.979 | 2 |  |
| ResultSub | numeric | 0.0% | 8,383 | 0.5 | 2,165 | 59,580 | 4,000,000 |  |
| TargetLatitude | numeric | 0.0% | 78 | 32.53 | 32.67 | 32.72 | 33.39 |  |
| TargetLongitude | numeric | 0.0% | 67 | -117.6 | -117.2 | -117.2 | -117.1 |  |
| DataQuality | text | 0.0% | 1 |  |  |  |  | Unknown data quality (14,643) |
| SampleAgency | text | 0.0% | 1 |  |  |  |  | CSDDEH (14,643) |
| DataSource | text | 0.0% | 1 |  |  |  |  | BeachWatch (14,643) |

## Column profile: rainfall file

| Column | Type | Share missing | Distinct values | Minimum | Median | Mean | Maximum | Most common values (count) |
|---|---|---|---|---|---|---|---|---|
| STATION | text | 0.0% | 1 |  |  |  |  | USW00023188 (1,553) |
| NAME | text | 0.0% | 1 |  |  |  |  | SAN DIEGO INTERNATIONAL AIRPORT, CA US (1,553) |
| DATE | date/time | 0.0% | 1,553 | 2021-10-01 |  |  | 2025-12-31 | 2021-10-01 (1); 2021-10-02 (1); 2021-10-03 (1) |
| PRCP | numeric | 0.0% | 62 | 0 | 0 | 0.0288 | 2.73 |  |

## Problems found

| Problem | Count | Scope |
|---|---|---|
| Duplicated identifiers: same station, sample date-time, bacteria type, method, replicates and sample type (rows involved) |      0 | whole file |
| Duplicated identifiers in project scope: same station and sample date-time (rows involved) |      0 | project scope |
| More than one sample at the same station on the same day (different times) (rows involved) |     85 | project scope |
| Result not a number or blank |      0 | project scope |
| Result below the measurable limit (ResultQualCode "<") |  1,639 | project scope |
| Result above the measurable limit (ResultQualCode ">") |     21 | project scope |
| Result equal to 0 |      1 | project scope |
| Result above 100,000 copies per 100 mL (very high; not impossible) |  1,528 | project scope |
| MDL or RL holds the dictionary's placeholder -88 (unknown) |      0 | project scope |
| Latitude/longitude missing or outside San Diego County's coast (32.5-33.5 N, 116.9-117.7 W) |      0 | project scope |
| Station codes recorded with more than one station name (rows involved) |      0 | project scope |
| Station name is only the code, with no place name (13 stations; rows involved) |  3,297 | project scope |
| Station codes recorded with more than one latitude/longitude (rows involved) |      0 | project scope |
| Spellings of the enterococcus bacteria name in the whole file: Enterococcus |      0 | whole file (count = extra spellings beyond one) |
| Enterococcus methods reported in more than one unit (whole file; outside project scope) |      8 | whole file |
| Sample dates before 2020-01-01 or after the download date (2026-11-30) |      0 | whole file |
| San Diego ddPCR enterococcus samples after 2025-12-31 (the end of the stated period) |      0 | whole file |
| Collection time unknown (recorded as 00:00, the dictionary's default for unknown) |      0 | project scope |
| Result is stored as text in the file (the dictionary says it is kept as text to retain trailing zeros); must be converted to a number | 14,643 | project scope (every row) |
| SampleDate and CollectionTime are stored as date-time text; CollectionTime carries a dummy date of 1900-01-01 | 14,643 | project scope |
| DataQuality is "Unknown data quality" (not reviewed by the project, per the dictionary) | 14,643 | project scope |
| Columns not explained by the data dictionary: none |      0 | whole file |
| Columns documented under a different name in the dictionary: TargetLatitude = Latitude; TargetLongitude = Longitude; LocationDetailWQComments = LocationDetailWQComments; LocationDetailBAComments = LocationDetailBAComments; RegionNumber = RegionNumber; GeoMean_30Day = 30DayGeoMean; Count_30Day = 30DayCount; CutoffDate_30Day = 30DayCutoffDate; GeoMean_6Week = 6WeekGeoMean; Count_6Week = 6WeekCount; CutoffDate_6Week = 6WeekCutoffDate |     11 | whole file |
| Dictionary fields missing from the file: HydroMod, HydroModLoc |      2 | whole file |
| Rainfall: missing, negative or non-numeric daily values |      0 | rainfall file |
| Rainfall: duplicated or missing calendar days |      0 | rainfall file |
| Rainfall: very large daily totals (2 inches or more; plausible in a storm, flagged to check) |      1 | rainfall file |

## Example rows for each problem

### 1. Duplicated identifiers: same station, sample date-time, bacteria type, method, replicates and sample type (rows involved)

Count: 0 (whole file)

_(none)_

### 2. Duplicated identifiers in project scope: same station and sample date-time (rows involved)

Count: 0 (project scope)

_(none)_

### 3. More than one sample at the same station on the same day (different times) (rows involved)

Count: 85 (project scope)

| StationCode | StationName | SampleDateTime | MethodName | Unit | Result | ResultQualCode | MDL | RL | ResultSub |
|---|---|---|---|---|---|---|---|---|---|
| EH-060 | EH-060-Coronado north beach, San Diego | 2025-10-20 15:46:00 | ddPCR | copies/100 mL | 1822.0 | = | 1.0 | 1 | 1822.0 |
| EH-060 | EH-060-Coronado north beach, San Diego | 2025-10-20 15:51:00 | ddPCR | copies/100 mL | 3586.0 | = | 1.0 | 1 | 3586.0 |
| EH-060 | EH-060-Coronado north beach, San Diego | 2025-10-21 08:45:00 | ddPCR | copies/100 mL | 304.0 | = | 1.0 | 1 | 304.0 |

### 4. Result not a number or blank

Count: 0 (project scope)

_(none)_

### 5. Result below the measurable limit (ResultQualCode "<")

Count: 1,639 (project scope)

| StationCode | StationName | SampleDateTime | MethodName | Unit | Result | ResultQualCode | MDL | RL | ResultSub |
|---|---|---|---|---|---|---|---|---|---|
| EH-010 | EH-010-Imperial Beach municipal beach, other, San Diego | 2022-06-21 07:15:00 | ddPCR | copies/100 mL | 375.0 | < | 1.0 | 1 | 375.0 |
| EH-010 | EH-010-Imperial Beach municipal beach, other, San Diego | 2022-09-02 06:36:00 | ddPCR | copies/100 mL | 375.0 | < | 1.0 | 1 | 375.0 |
| EH-010 | EH-010-Imperial Beach municipal beach, other, San Diego | 2022-10-20 06:25:00 | ddPCR | copies/100 mL | 375.0 | < | 1.0 | 1 | 375.0 |

### 6. Result above the measurable limit (ResultQualCode ">")

Count: 21 (project scope)

| StationCode | StationName | SampleDateTime | MethodName | Unit | Result | ResultQualCode | MDL | RL | ResultSub |
|---|---|---|---|---|---|---|---|---|---|
| EH-010 | EH-010-Imperial Beach municipal beach, other, San Diego | 2024-02-28 06:36:00 | ddPCR | copies/100 mL | 3333333.0 | > | 1.0 | 1 | 3333333.0 |
| EH-010 | EH-010-Imperial Beach municipal beach, other, San Diego | 2024-03-30 06:40:00 | ddPCR | copies/100 mL | 3333333.0 | > | 1.0 | 1 | 3333333.0 |
| EH-010 | EH-010-Imperial Beach municipal beach, other, San Diego | 2024-05-23 06:22:00 | ddPCR | copies/100 mL | 3333333.0 | > | 1.0 | 1 | 3333333.0 |

### 7. Result equal to 0

Count: 1 (project scope)

| StationCode | StationName | SampleDateTime | MethodName | Unit | Result | ResultQualCode | MDL | RL | ResultSub |
|---|---|---|---|---|---|---|---|---|---|
| EH-090 | EH-090-San Diego Bay, San Diego | 2025-05-23 08:04:00 | ddPCR | copies/100 mL | 0.0 | = | 1.0 | 1 | 0.5 |

### 8. Result above 100,000 copies per 100 mL (very high; not impossible)

Count: 1,528 (project scope)

| StationCode | StationName | SampleDateTime | MethodName | Unit | Result | ResultQualCode | MDL | RL | ResultSub |
|---|---|---|---|---|---|---|---|---|---|
| IB-030 | IB-030-Tijuana Slough National Wildlife Refuge, San Diego | 2023-05-23 06:40:00 | ddPCR | copies/100 mL | 4000000.0 | > | 1.0 | 1 | 4000000.0 |
| IB-030 | IB-030-Tijuana Slough National Wildlife Refuge, San Diego | 2023-05-24 06:41:00 | ddPCR | copies/100 mL | 4000000.0 | > | 1.0 | 1 | 4000000.0 |
| IB-030 | IB-030-Tijuana Slough National Wildlife Refuge, San Diego | 2023-05-25 06:35:00 | ddPCR | copies/100 mL | 4000000.0 | > | 1.0 | 1 | 4000000.0 |

### 9. MDL or RL holds the dictionary's placeholder -88 (unknown)

Count: 0 (project scope)

_(none)_

### 10. Latitude/longitude missing or outside San Diego County's coast (32.5-33.5 N, 116.9-117.7 W)

Count: 0 (project scope)

_(none)_

### 11. Station codes recorded with more than one station name (rows involved)

Count: 0 (project scope)

_(none)_

### 12. Station name is only the code, with no place name (13 stations; rows involved)

Count: 3,297 (project scope)

| StationCode | StationName | TargetLatitude | TargetLongitude |
|---|---|---|---|
| EH-395 | EH-395 | 32.98210361 | -117.27319855 |
| EH-574 | EH-574 | 32.85056 | -117.26362 |
| EH-575 | EH-575 | 32.628128 | -117.136215 |

### 13. Station codes recorded with more than one latitude/longitude (rows involved)

Count: 0 (project scope)

_(none)_

### 14. Spellings of the enterococcus bacteria name in the whole file: Enterococcus

Count: 0 (whole file (count = extra spellings beyond one))

_(see name)_

### 15. Enterococcus methods reported in more than one unit (whole file; outside project scope)

Count: 8 (whole file)

| MethodName | Unit | n |
|---|---|---|
| EPA 1600 | CFU/100 mL | 55166 |
| EPA 1600 | MPN/100 mL | 44 |
| Enterolert | CFU/100 mL | 10 |
| Enterolert | MPN/100 mL | 106623 |
| SM 9222 B | CFU/100 mL | 4399 |
| SM 9222 B | MPN/100 mL | 7168 |
| SM 9230 C | CFU/100 mL | 11294 |
| SM 9230 C | MPN/100 mL | 40 |

### 16. Sample dates before 2020-01-01 or after the download date (2026-11-30)

Count: 0 (whole file)

_(none)_

### 17. San Diego ddPCR enterococcus samples after 2025-12-31 (the end of the stated period)

Count: 0 (whole file)

_(none)_

### 18. Collection time unknown (recorded as 00:00, the dictionary's default for unknown)

Count: 0 (project scope)

_(none)_

### 19. Result is stored as text in the file (the dictionary says it is kept as text to retain trailing zeros); must be converted to a number

Count: 14,643 (project scope (every row))

| StationCode | Result |
|---|---|
| EH-010 | 4025.0 |
| EH-010 | 3083.0 |
| EH-010 | 6281.0 |

### 20. SampleDate and CollectionTime are stored as date-time text; CollectionTime carries a dummy date of 1900-01-01

Count: 14,643 (project scope)

| SampleDate | CollectionTime | SampleDateTime |
|---|---|---|
| 2022-05-05 | 1900-01-01 06:46:00 | 2022-05-05 06:46:00 |
| 2022-05-06 | 1900-01-01 07:22:00 | 2022-05-06 07:22:00 |
| 2022-05-07 | 1900-01-01 07:10:00 | 2022-05-07 07:10:00 |

### 21. DataQuality is "Unknown data quality" (not reviewed by the project, per the dictionary)

Count: 14,643 (project scope)

| StationCode | DataQuality | DataQualityIndicator |
|---|---|---|
| EH-010 | Unknown data quality | QACode:NR; BatchVerification:NR |
| EH-010 | Unknown data quality | QACode:NR; BatchVerification:NR |
| EH-010 | Unknown data quality | QACode:NR; BatchVerification:NR |

### 22. Columns not explained by the data dictionary: none

Count: 0 (whole file)

_(column names only)_

### 23. Columns documented under a different name in the dictionary: TargetLatitude = Latitude; TargetLongitude = Longitude; LocationDetailWQComments = LocationDetailWQComments; LocationDetailBAComments = LocationDetailBAComments; RegionNumber = RegionNumber; GeoMean_30Day = 30DayGeoMean; Count_30Day = 30DayCount; CutoffDate_30Day = 30DayCutoffDate; GeoMean_6Week = 6WeekGeoMean; Count_6Week = 6WeekCount; CutoffDate_6Week = 6WeekCutoffDate

Count: 11 (whole file)

_(column names only)_

### 24. Dictionary fields missing from the file: HydroMod, HydroModLoc

Count: 2 (whole file)

_(column names only)_

### 25. Rainfall: missing, negative or non-numeric daily values

Count: 0 (rainfall file)

_(none)_

### 26. Rainfall: duplicated or missing calendar days

Count: 0 (rainfall file)

_(none expected)_

### 27. Rainfall: very large daily totals (2 inches or more; plausible in a storm, flagged to check)

Count: 1 (rainfall file)

| STATION | NAME | DATE | PRCP |
|---|---|---|---|
| USW00023188 | SAN DIEGO INTERNATIONAL AIRPORT, CA US | 2024-01-22 | 2.73 |

