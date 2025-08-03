DB_CONNECTION="dbname=gadm \
    user=admin \
    password=MM2EHqjtYXSzTNkGhXMd \
    host=172.105.246.57 \
    port=5432" 


ogr2ogr \
        -f PostgreSQL PG:"$DB_CONNECTION" \
        -progress \
        -lco SCHEMA=gadm \
        /Users/simba/projects/gadm-app/source/geopackage_all_layers/gadm_410-levels.gpkg

# ogr2ogr \
#         -f PostgreSQL PG:"$DB_CONNECTION" \
#         -sql "SELECT * FROM adm_0;" \
#         -nln "adm_0" \
#         -progress \
#         -append \
#         -skipfailures \
#         -unsetFid \
#         -lco FID=fid \
#         -lco SCHEMA=gadm \
#         --config PG_USE_COPY NO \
#         --config OGR2OGR_USE_ARROW_API NO \
#         --config GDAL_CACHEMAX 32 \
#         --config OGR_PG_CURSOR_PAGE 25 \
#         /Users/simba/projects/gadm-app/source/geopackage/gadm_410-levels.gpkg


# -sql "SELECT * FROM adm_0 limit 10;" \