#!/bin/bash

curl -H "Authorization: Bearer dummy_token" \
 -i http://localhost:8080/foo \
 -X POST \
 -d '{"type": "Feature", "geometry": {"type": "Point", "coordinates": [125.6, 10.1]}}'