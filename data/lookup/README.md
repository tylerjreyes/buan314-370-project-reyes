# Lookup tables (made by hand, not downloaded)

`station_lookup.csv` adds two things the raw data lack, one row per station (78), approved by Tyler on 2026-12-02:

- **place_name**: a readable name for the 13 stations whose raw StationName is only a code. Five come from the County of San Diego Beach & Bay "Samples Report" site list (https://cosdapps.sandiegocounty.gov/sdbeachinfo/SamplesReport, accessed 2026-12-02), which lists each site as "Name (Station ID)". The other eight are not on that list and are named from their coordinates; `place_name_source` says which.
- **outlet_nearby**: "yes" when the County names the sampling site after an outlet, river, lagoon, creek, estuary or drain on that same list (14 stations); "no" otherwise. `outlet_basis` gives the County name used.

`station_lookup_TEMPLATE.csv` is the blank list written by scripts/03_clean_data.R; it is kept for reference.
