# Hapag-Lloyd Shipping Schedule Scraper

Automates retrieval of live ocean freight schedules from Hapag-Lloyd's public route API. Given a list of shipping quotes (Port of Loading → Final Destination), the tool geocodes destinations, maps them to the nearest container yard using Voronoi spatial analysis, queries the schedule API, and outputs a structured CSV for freight quoting workflows.

---

## Overview

Freight forwarders typically look up ocean schedules manually for each port pair — a slow, repetitive process. This script automates that workflow end-to-end: from a simple input CSV with origins and destinations, it produces a ready-to-use schedule report with vessel names, ETDs, ETAs, transit times, and cut-off dates.

---

## Features

- Reads quote requests from CSV (Port of Loading → Final Destination)
- Geocodes US destinations via Nominatim (OpenStreetMap) and caches results
- Voronoi spatial join maps each destination to the nearest Hapag-Lloyd container yard
- Queries the live Hapag-Lloyd schedule API with retry logic and rate limiting
- Archives raw JSON responses for auditability
- Outputs a structured CSV with all relevant schedule details
- Resume-safe: progress is checkpointed to a log CSV so interrupted runs pick up where they left off

---

## Pipeline

```
data/input/quotes.csv
        |
        v
  Geocoding (Nominatim)
        |
        v
  Voronoi Spatial Join  <-- data/reference/hapag_yards_clipped.geojson
        |
        v
  Hapag-Lloyd API calls  <-- data/reference/hapag_cities.json
        |
        v
  output/processing/*.json  (raw API responses)
        |
        v
  output/tables/HPL_YYYY-MM-DD.csv  (final report)
        |
        v
  output/raw/  (archived JSONs)
```

---

## Tech Stack

- **Python 3.11**
- **pandas** — data manipulation
- **geopandas / shapely** — Voronoi spatial join
- **geopy / Nominatim** — geocoding
- **requests** — HTTP API calls
- **Anaconda** — environment management

---

## Project Structure

```
hapag-schedule-scraper/
├── src/
│   ├── main.py               # Orchestration: geocoding, API loop, CSV output
│   └── utils.py              # Helper functions: Voronoi lookup, progress tracking, geocoding
├── data/
│   ├── reference/
│   │   ├── hapag_cities.json             # Port location database (LOCODE codes + coordinates)
│   │   ├── hapag_yards_clipped.geojson   # Voronoi polygons mapping US regions to container yards
│   │   └── oldloc.json                   # Legacy location helper
│   └── input/
│       ├── quotes_sample.csv   # Sample input — copy to quotes.csv and fill in your data
│       └── locations.csv       # Geocoding cache (auto-created and updated)
├── output/                    # Generated at runtime — gitignored
│   ├── logs/                  # Progress CSVs and run logs
│   ├── processing/            # Working JSON files during a run
│   ├── raw/                   # Archived JSON responses
│   └── tables/                # Final output CSVs
├── run.bat                    # Windows one-click runner
├── environment.yml            # Conda environment spec
├── requirements.txt           # pip fallback
└── .gitignore
```

---

## Setup

### Prerequisites
- [Anaconda](https://www.anaconda.com/download) or [Miniconda](https://docs.conda.io/en/latest/miniconda.html)

### Install

```bash
conda env create -f environment.yml
conda activate schedules
```

---

## Usage

1. Copy the sample input file and fill in your data:
   ```
   data/input/quotes_sample.csv  →  data/input/quotes.csv
   ```
   Required columns: `ID`, `Port of Loading`, `Final Destination`

2. Run the scraper:
   - **Windows:** double-click `run.bat`
   - **Any platform:** `python src/main.py` (with the `schedules` environment active)

3. Find your results in `output/tables/HPL_YYYY-MM-DD.csv`

---

## Output Columns

| Column | Description |
|---|---|
| Carrier | Always `HPL` |
| Port of Loading | Origin port (from input) |
| Port of Discharge | Last vessel arrival port |
| Last CY | Nearest container yard (Voronoi-assigned) |
| Final Destination | Destination city (from input) |
| Query Date | Date the API was queried |
| Period | Snapshot period (1st, 15th, or end of month) |
| ETD | Estimated Time of Departure |
| ETA | Estimated Time of Arrival |
| POD ETA | ETA at Port of Discharge |
| Transit Time | Days port-to-port |
| Transport Type | `Direct` or `1 TS`, `2 TS`, etc. |
| TS Port(s) | Transshipment port(s) if applicable |
| Mother Vessel | First vessel name + voyage number |
| TS Vessel(s) | Connecting vessel(s) if transshipment |
| Cut-Off Date | Document cut-off (DOC) date |

---

## Notes

- Uses Hapag-Lloyd's publicly accessible schedule API (no credentials required)
- Requests are rate-limited with 2–6 second random delays to be respectful of the API
- Geocoding is US-focused (appends `, USA` to destination names)
- Schedules cover a 28-day window from today's date
- Container type is hardcoded to `42GP` (40-foot general purpose)

---

## License

MIT
