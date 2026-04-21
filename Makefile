# Override at invoke time, e.g. `make build IMAGE=my-registry/gateway:0.2.0`.

IMAGE_NAME := cardio-trace-graphql
IMAGE_TAG := $(or $(IMAGE_TAG),dev)

COMPOSE_FILE ?= docker-compose.dev.yml
AWS_ACCOUNT_ID := 719030484884
AWS_REGION := eu-north-1
.DEFAULT_GOAL := help

.PHONY: help build compose-up compose-down compose-logs login build-image tag-image push-image metadata-export install-hasura-cli

help: ## Show available targets
	@echo "Targets:"
	@grep -E '^[a-zA-Z0-9_.-]+:.*##' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*## "}; {printf "  %-22s %s\n", $$1, $$2}'
	@echo ""
	@echo "Variables: IMAGE=$(IMAGE) COMPOSE_FILE=$(COMPOSE_FILE)"

login: ## Login to ECR for Docker image push/pull
	@echo "Initiating ECR login..."
	aws ecr get-login-password --region $(AWS_REGION) \
		| docker login --username AWS --password-stdin $(AWS_ACCOUNT_ID).dkr.ecr.$(AWS_REGION).amazonaws.com

compose-up: ## Run Docker Compose (default file: docker-compose.yml; override with COMPOSE_FILE=)
	docker compose -f $(COMPOSE_FILE) up

compose-down: ## Stop and remove Docker Compose containers
	docker compose -f $(COMPOSE_FILE) down

compose-logs: ## Follow Docker Compose service logs
	docker compose -f $(COMPOSE_FILE) logs -f

metadata-export: ## Export Hasura metadata to metadata/ (Hasura CLI; set HASURA_GRAPHQL_ADMIN_SECRET)
	hasura metadata export

install-hasura-cli: ## Install Hasura CLI via official script (default: /usr/local/bin; optional HASURA_CLI_VERSION=v2.46.0)
	curl -L https://github.com/hasura/graphql-engine/raw/stable/cli/get.sh | \
		$(if $(HASURA_CLI_VERSION),VERSION=$(HASURA_CLI_VERSION) ,)bash

build-image: ## Build gateway Docker image
	docker build -t $(IMAGE_NAME):$(IMAGE_TAG) .

tag-image: ## Tag gateway Docker image for ECR
	docker tag $(IMAGE_NAME):$(IMAGE_TAG) $(AWS_ACCOUNT_ID).dkr.ecr.$(AWS_REGION).amazonaws.com/$(IMAGE_NAME):$(IMAGE_TAG)

push-image: ## Push gateway Docker image to ECR
	docker push $(AWS_ACCOUNT_ID).dkr.ecr.$(AWS_REGION).amazonaws.com/$(IMAGE_NAME):$(IMAGE_TAG)