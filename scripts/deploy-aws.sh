#!/usr/bin/env bash

set -euo pipefail

export AWS_PROFILE=platformops-terraform
export AWS_REGION=ap-southeast-2
export AWS_DEFAULT_REGION=ap-southeast-2
export AWS_PAGER=""
export TF_IN_AUTOMATION=true

ACCOUNT=$(aws sts get-caller-identity \
  --query Account --output text)

[[ "$ACCOUNT" == "962465354377" ]] || exit 1

REGISTRY="${ACCOUNT}.dkr.ecr.${AWS_REGION}.amazonaws.com"

SHA=$(git rev-parse --short HEAD)

TAG="ci-${SHA}-${BUILD_NUMBER:-manual}-$(date -u +%Y%m%d%H%M%S)"

TF_DIR="infrastructure/terraform"

terraform -chdir="$TF_DIR" init -input=false

APP_URL=$(terraform -chdir="$TF_DIR" output -raw application_url)

echo "Checking existing application..."

curl -fsS --max-time 20 "$APP_URL/healthz"
curl -fsS --max-time 20 "$APP_URL/actuator/health/readiness"

echo "Authenticating with ECR..."

aws ecr get-login-password |
docker login --username AWS --password-stdin "$REGISTRY"

PLAN=$(mktemp)
trap 'rm -f "$PLAN"; docker logout "$REGISTRY" >/dev/null 2>&1 || true' EXIT

echo "Publishing frontend..."

docker tag \
  "platformops-frontend:${SHA}" \
  "$REGISTRY/platformops-frontend:$TAG"

docker push "$REGISTRY/platformops-frontend:$TAG"

echo "Publishing backend..."

docker tag \
  "platformops-backend:${SHA}" \
  "$REGISTRY/platformops-backend:$TAG"

docker push "$REGISTRY/platformops-backend:$TAG"

echo "Preparing Terraform deployment..."

terraform -chdir="$TF_DIR" plan \
  -input=false \
  -var="deployment_image_tag=$TAG" \
  -out="$PLAN"

echo "Checking deployment safety..."

terraform -chdir="$TF_DIR" show -json "$PLAN" |
python3 -c '
import json, sys

allowed = {
    "aws_ecs_task_definition.frontend",
    "aws_ecs_task_definition.backend",
    "aws_ecs_service.frontend",
    "aws_ecs_service.backend"
}

for resource in json.load(sys.stdin).get("resource_changes", []):
    address = resource["address"]
    actions = resource["change"]["actions"]

    if actions in (["no-op"], ["read"]):
        continue

    if address not in allowed:
        sys.exit("Unexpected infrastructure change: " + address)

    if address.startswith("aws_ecs_service.") and actions != ["update"]:
        sys.exit("Unexpected service action: " + address)

    if address.startswith("aws_ecs_task_definition.") and set(actions) != {"create", "delete"}:
        sys.exit("Unexpected task definition action: " + address)

    print(address, actions)

print("Deployment safety check passed.")
'

terraform -chdir="$TF_DIR" apply \
  -input=false "$PLAN"

echo "Checking deployed services..."

aws ecs wait services-stable \
  --cluster platformops-cluster \
  --services platformops-frontend platformops-backend

for SERVICE in frontend backend
do
  TASK_DEF=$(aws ecs describe-services \
    --cluster platformops-cluster \
    --services "platformops-$SERVICE" \
    --query 'services[0].taskDefinition' \
    --output text)

  IMAGE=$(aws ecs describe-task-definition \
    --task-definition "$TASK_DEF" \
    --query 'taskDefinition.containerDefinitions[0].image' \
    --output text)

  [[ "$IMAGE" == "$REGISTRY/platformops-$SERVICE:$TAG" ]] ||
    exit 1
done

curl -fsS --retry 5 --retry-delay 5 \
  --max-time 20 "$APP_URL/healthz"

curl -fsS --retry 5 --retry-delay 5 \
  --max-time 20 "$APP_URL/actuator/health/readiness" |
python3 -c 'import json,sys; assert json.load(sys.stdin)["status"] == "UP"'

printf '%s\n' "$TAG" > "$HOME/.platformops-image-tag"

echo "================================="
echo "AWS DEPLOYMENT SUCCESSFUL"
echo "Image tag: $TAG"
echo "Website: $APP_URL"
echo "================================="
