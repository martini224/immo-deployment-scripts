#!/bin/bash

# Set constants
DEPLOY_DIR="deploy"
SERVER_ADDR="martin@192.168.129.214"
REMOTE_PATH="/home/martin"
IMMO_API_PATH="../immo-api/"
IMMO_APP_PATH="../immo-app/"

# Create deploy directory
rm -rf "$DEPLOY_DIR"
mkdir -p "$DEPLOY_DIR"

# Copy backend, EXCLUDING venv and __pycache__
rsync -a --exclude 'venv' --exclude '__pycache__' --exclude '.git' $IMMO_API_PATH "$DEPLOY_DIR/immo-api/"
rm "$DEPLOY_DIR/immo-api/app/.env"
mv "$DEPLOY_DIR/immo-api/app/.env.production" "$DEPLOY_DIR/immo-api/app/.env"

# Copy frontend, EXCLUDING build and node_modules
rsync -a --exclude 'build' --exclude 'node_modules' --exclude '.git' $IMMO_APP_PATH "$DEPLOY_DIR/immo-app/"

# Copy project-level files
cp "docker-compose.yml" "$DEPLOY_DIR/"
mkdir -p "$DEPLOY_DIR/nginx/"
cp "nginx.conf" "$DEPLOY_DIR/nginx/"

# (Optional) copy .env files etc if needed
# cp .env "$DEPLOY_DIR/"

echo "Deployment directory created: $DEPLOY_DIR"

# Deploy artifacts
echo "Deploying artifacts..."
# Rsync or scp to remote
ssh $SERVER_ADDR "rm -rf $REMOTE_PATH/$DEPLOY_DIR"
scp -r "$DEPLOY_DIR" $SERVER_ADDR:$REMOTE_PATH

# Run docker compose remotely in the new deploy directory
ssh $SERVER_ADDR "cd deploy && sudo docker compose down"
ssh $SERVER_ADDR "cd deploy && sudo docker compose up --build -d"
