# OSRM data preparation
#
# 1. Download a regional OSM extract (example: Monaco for dev):
#    wget https://download.geofabrik.de/europe/monaco-latest.osm.pbf -O region.osm.pbf
#
# 2. Process with OSRM (run once):
#    docker run -t -v $(pwd):/data ghcr.io/project-osrm/osrm-backend osrm-extract -p /opt/car.lua /data/region.osm.pbf
#    docker run -t -v $(pwd):/data ghcr.io/project-osrm/osrm-backend osrm-partition /data/region.osrm
#    docker run -t -v $(pwd):/data ghcr.io/project-osrm/osrm-backend osrm-customize /data/region.osrm
#
# 3. Start with routing profile:
#    docker compose --profile routing up -d
