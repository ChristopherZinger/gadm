#!/bin/bash

# regular token
echo "regular token: expect access denied"
curl -i \
  -H "Authorization: Bearer e2409f32-fef5-42fd-851a-cac5dbc8e078" \
  -H "Content-Type: application/json" \
  -X POST \
  http://localhost:8080/api/v1/create-access-token?email=hello@gmail.com;


echo "--------------------------------"
echo "expired admin token: token is expired"
curl -i \
  -H "Authorization: Bearer dummy_old_token" \
  -H "Content-Type: application/json" \
  -X POST \
  http://localhost:8080/api/v1/create-access-token?email=hello@gmail.com;

echo "--------------------------------"
echo "admin token: expect access token created"
curl -i \
  -H "Authorization: Bearer dummy_token" \
  -H "Content-Type: application/json" \
  -X POST \
  http://localhost:8080/api/v1/create-access-token?email=hello@gmail.com;

echo "--------------------------------"
echo "GET request: expect method not allowed"
curl -i \
  -H "Authorization: Bearer dummy_token" \
  -H "Content-Type: application/json" \
  -X GET \
  http://localhost:8080/api/v1/create-access-token?email=hello@gmail.com;