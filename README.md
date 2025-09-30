# SedonaDB vs DuckDB vs PostGIS — Spatial Query Benchmark

This repository compares spatial query performance and developer experience across **[SedonaDB](https://sedona.apache.org/sedonadb/latest/)**, **[DuckDB](https://duckdb.org/)**, and **[PostGIS](https://postgis.net/)**.

The goal is to help geospatial engineers and analysts understand trade-offs between these systems when working with medium to large spatial datasets.

---

## 📦 Data

Download the test dataset here:

👉 [Google Drive Folder](https://drive.google.com/drive/folders/1IXDnRnqV8WOo5697Shncu31xHceBbsOf?usp=sharing)

Place the downloaded files in the `data/` directory at the root of this repository.

---

## 🚀 Quick Start

### 1️⃣ SedonaDB & DuckDB (local Python)

1. Install Python dependencies:
   ```bash
   pip install -r requirements.txt
````

2. Launch the benchmark notebook:

   ```bash
   jupyter lab
   ```

   Open the provided notebook and run all cells.

3. The notebook will:

   * Load and prepare the data
   * Run equivalent spatial queries in **SedonaDB** and **DuckDB**
   * Print query timings and results

---

### 2️⃣ PostGIS (Dockerized)

1. Make sure [Docker](https://docs.docker.com/get-docker/) and [docker-compose](https://docs.docker.com/compose/install/) are installed.

2. Start the PostGIS container:

   ```bash
   docker-compose up --build
   ```

   This spins up PostGIS and pgAdmin, based on [kartoza/docker-postgis](https://github.com/kartoza/docker-postgis).

3. Load the data using **GDAL**:

   ```bash
   ogr2ogr -f "PostgreSQL" PG:"host=localhost user=postgres dbname=postgres password=postgres" ./data/your_dataset_file.ext
   ```

4. Connect via:

   * **pgAdmin**: open [http://localhost:5050](http://localhost:5050)
   * **QGIS** (optional): connect to `localhost:5432`

5. For each imported table, prepare geometry columns and indexes:

   ```sql
   ALTER TABLE table_name
     ADD COLUMN geom_4326 geometry,
     ADD COLUMN geom_3857 geometry;

   UPDATE table_name
   SET geom_4326 = ST_Transform(ST_MakeValid(geom), 4326),
       geom_3857 = ST_Transform(ST_MakeValid(geom), 3857);

   CREATE INDEX geom_4326_idx_table_name ON table_name USING GIST (geom_4326);
   CREATE INDEX geom_3857_idx_table_name ON table_name USING GIST (geom_3857);
   ```

6. Run the provided SQL queries to measure performance.

---

## 🧪 What’s Being Compared

* **Query performance** — timing of common spatial operations (joins, filters, aggregates)
* **Developer experience** — setup, data loading, and query ergonomics
* **Feature support** — CRS transforms, indexing, and geometry validity

---

## 🧩 Choose the Right Engine

* **SedonaDB** → Best when you need **single-node, spatial-first analytics** and fast geoprocessing without extensions.
* **DuckDB** → Ideal for **lightweight, file-based analysis** on a single machine, especially when data lives in Parquet/GeoParquet.
* **PostGIS** → Great for **transactional workflows, GIS desktop integration (e.g., QGIS)**, and production database use.

---

## 🙌 Acknowledgments

* PostGIS Docker setup adapted from [kartoza/docker-postgis](https://github.com/kartoza/docker-postgis)
* SedonaDB is part of the [Apache Sedona](https://sedona.apache.org/) ecosystem

---

## 📜 License

This repository is provided under the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0).
