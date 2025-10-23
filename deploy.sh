#!/bin/bash
set -e

echo "Starting deployment process..."

# Pull latest images
docker-compose pull

# Stop existing container
docker-compose down  

# Start new containers
docker-compose up -d

# Wait for services to be healthy
echo "Waiting for services to be ready..."
sleep 30

# Check applicaiton health 
if curl -f http://localhost/health; then
	echo "Deployment sucessfull"
	echo "Application is running at http://localhost"

else
	echo "Deploymeent failed - helath check failed"
	exit 1
fi

docker image prune -f 

echo "Deployment completed sucessfully!"
