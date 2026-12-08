#!/bin/bash

set -u

CONTAINER_NAME="devops-cicd-container"
IMAGE="upasanaparmar/devops-cicd-project:$1"
PORT="8081"

echo "===== STARTING DEPLOYMENT ====="

# Save the currently deployed image
PREVIOUS_IMAGE=$(docker inspect \
  --format='{{.Config.Image}}' \
  "$CONTAINER_NAME" 2>/dev/null || true)

echo "Previous image: ${PREVIOUS_IMAGE:-None}"

# Pull new image before removing the old container
echo "===== PULLING NEW IMAGE ====="

if ! docker pull "$IMAGE"; then
    echo "ERROR: Could not pull new image."
    exit 1
fi

# Remove previous container
echo "===== REMOVING OLD CONTAINER ====="

docker rm -f "$CONTAINER_NAME" >/dev/null 2>&1 || true

# Start new container
echo "===== STARTING NEW CONTAINER ====="

if docker run -d \
    --name "$CONTAINER_NAME" \
    -p "$PORT:80" \
    "$IMAGE"; then

    echo "New container started."
else
    echo "New container failed to start."
fi

# Check application health
echo "===== CHECKING APPLICATION HEALTH ====="

HEALTHY=false

for i in {1..10}; do
    if curl -fsS http://localhost:$PORT/ >/dev/null; then
        HEALTHY=true
        break
    fi
    sleep 3
done

# Successful deployment
if [ "$HEALTHY" = true ]; then
    echo "DEPLOYMENT SUCCESSFUL"
    echo "Running image: $IMAGE"
    exit 0
fi

# Failed deployment: rollback
echo "===== DEPLOYMENT FAILED ====="
echo "===== STARTING ROLLBACK ====="

docker rm -f "$CONTAINER_NAME" >/dev/null 2>&1 || true

if [ -z "$PREVIOUS_IMAGE" ]; then
    echo "ERROR: No previous image available for rollback."
    exit 1
fi

echo "Restoring previous image: $PREVIOUS_IMAGE"

if ! docker run -d \
    --name "$CONTAINER_NAME" \
    -p "$PORT:80" \
    "$PREVIOUS_IMAGE"; then

    echo "ROLLBACK FAILED: Previous container could not start."
    exit 1
fi

# Verify restored application
for i in {1..10}; do
    if curl -fsS http://localhost:$PORT/ >/dev/null; then
        echo "ROLLBACK SUCCESSFUL"
        echo "Restored image: $PREVIOUS_IMAGE"
        exit 1
    fi
    sleep 3
done

echo "ROLLBACK FAILED: Previous application is unhealthy."
exit 1
