# Configuration
LAMBDA_SRC=lambda_src
LAMBDA_ZIP=lambda.zip
LAMBDA_DEPS=$(LAMBDA_SRC)/requirements.txt
ENV_DIR=environment/staging
BUCKET=image-uploads
TABLE=image_metadata
TEST_IMAGE=test_image.png
REGION=us-east-1

.PHONY: all build zip clean tf-init tf-apply upload-image scan-db logs localstack-up localstack-down

## 🛠️ Build Lambda zip (with dependencies if required)
build:
	@echo "📦 Installing Lambda dependencies (if any)..."
	@test -f $(LAMBDA_DEPS) && pip install -r $(LAMBDA_DEPS) -t $(LAMBDA_SRC) || echo "✅ No requirements.txt found."
	@echo "📦 Zipping Lambda source..."
	cd $(LAMBDA_SRC) && zip -r ../$(LAMBDA_ZIP) .

## 🧼 Clean Lambda zip
clean:
	rm -f $(LAMBDA_ZIP)
	rm -rf $(LAMBDA_SRC)/__pycache__

## 🚀 Start LocalStack
run:
	docker compose up

## 🧹 Stop LocalStack
stop:
	docker compose down

setup:
	pip install awscli-local

## 🧱 Terraform init
tf-init:
	cd $(ENV_DIR) && rm -rf .terraform .terraform.hcl && terraform init

## 🏗️ Terraform apply
tf-apply:
	make tf-init
	cd $(ENV_DIR) && terraform apply

## ☁️ Upload test image to S3
upload-image:
	@test -f $(TEST_IMAGE) || curl -o $(TEST_IMAGE) https://via.placeholder.com/150
	awslocal s3 cp $(TEST_IMAGE) s3://$(BUCKET)/ --region $(REGION)

## 🔍 Scan DynamoDB table
scan-db:
	awslocal dynamodb scan --table-name $(TABLE) --region $(REGION)

## 📜 Tail LocalStack logs
logs:
	docker logs -f $$(docker ps -q --filter ancestor=localstack/localstack)

## 🔁 All steps in one (localstack up → build → tf → upload)
all: localstack-up build tf-init tf-apply upload-image scan-db
