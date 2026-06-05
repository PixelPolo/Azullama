#!/bin/bash
set -e

#############
### Infra ###
#############

echo "STEP 1: Create infrastructure"

cd infra

terraform init

terraform apply \
  -target=module.rg \
  -target=module.acr \
  -target=module.env \
  -auto-approve

cd ..

###########################################
### Backend image build and push to ACR ###
###########################################

echo "STEP 2: Build and push backend image to ACR"

az acr build \
  --registry acrazullama \
  --image backend:latest \
  ./backend

#########################################
### Deploy backend first (to get URL) ###
#########################################

echo "STEP 3: Deploy backend"

cd infra

terraform apply -target=module.backend -auto-approve

########################################
### Inject backend URL into frontend ###
########################################

echo "STEP 4: Inject backend URL into frontend"

BACKEND_URL=$(terraform output -raw backend_url)
  
echo "Backend URL detected: $BACKEND_URL"

cd ..

cp frontend/index.template.js frontend/index.js

sed -i "s|API_URL_PLACEHOLDER|$BACKEND_URL|g" frontend/index.js

############################################
### Frontend image build and push to ACR ###
############################################

echo "STEP 5: Build and push frontend image to ACR"

az acr build \
  --registry acrazullama \
  --image frontend:latest \
  ./frontend

#######################
### Deploy frontend ###
#######################

echo "STEP 6: Deploy frontend"

cd infra

terraform apply -auto-approve