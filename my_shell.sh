#!/usr/bin/env bash

set -e

[ -f .env ] && . .env

APP_NAME=$APP_NAME
ENVIRONMENT="testing"
RANDOM_STUFF=$RANDOM_STUFF

ACR_NAME="acr${APP_NAME}${RANDOM_STUFF}"
IMAGE_NAME=server
IMAGE_TAG="test"

RESOURCE_GROUP="rg-${APP_NAME}-${ENVIRONMENT}-swedencentral"
CONTAINER_APP_NAME="ca-${APP_NAME}-${ENVIRONMENT}"
CONTAINER_NAME=${APP_NAME}-${ENVIRONMENT}-swedencentral

IMAGE="${ACR_NAME}.azurecr.io/${IMAGE_NAME}:${IMAGE_TAG}"


# Build the image
docker build -t "${IMAGE}" . 

# Login to ACR
az acr login --name "${ACR_NAME}"

# Push the image
docker push "${IMAGE}"

echo "Pushed: ${IMAGE}"

# echo "==> Updating Container App"
# az containerapp update \
#   --name "${CONTAINER_APP_NAME}" \
#   --resource-group "${RESOURCE_GROUP}" \
#   --container-name "${CONTAINER_NAME}" \
#   --image "${IMAGE}"

# echo "==> Deployment complete"