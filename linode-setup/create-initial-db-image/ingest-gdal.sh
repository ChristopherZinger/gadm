ogr2ogr \
    -f PostgreSQL PG:"dbname=gadm user=admin password=secret host=127.0.0.1 port=5432" \
    -lco SCHEMA=gadm \
    -progress \
   ./gadm_410-levels.gpkg  