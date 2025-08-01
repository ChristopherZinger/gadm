#!/bin/bash

# Script to install GDAL and related tools for importing geopackages into PostgreSQL
# Designed for Ubuntu 24.04

set -e  # Exit on any error

sudo apt-get update
sudo apt install -y gdal-bin

ogr2ogr \
    -f PostgreSQL PG:"dbname=gadm user=admin password=D7PSeWtJ3BBBRNY host=127.0.0.1 port=5432" \
    -lco SCHEMA=gadm \
    -progress \
   /tmp/boot_gadm/gadm_410-levels.gpkg  