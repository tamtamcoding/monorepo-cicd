# monorepo-cicd

A release pipeline for several services in one repository, deployed to ECS Fargate with blue/green deployments.

## Layout

- `applications/`: one folder per service. `nodejs-app` is implemented; `java-app` and `python-app` are placeholders, skipped until they have a `Dockerfile`.
- `infrastructures/modules/`: Terraform modules for the VPC, load balancer, ECS, ECR, IAM, security groups and CodeDeploy.
- `infrastructures/environments/`: `dev` and `prod`, each with its own state.
- `infrastructures/scripts/`: local helpers, such as `plan.sh dev`. They need `TF_STATE_BUCKET` set.
- `.github/workflows/`: the pipelines.

## Releasing

Push a tag such as `v1.2.0-dev`. The pipeline finds the services changed since the last release and, for each one, checks the SonarQube quality gate, runs tests, builds the image, scans it with Trivy (high and critical findings stop the release), pushes to ECR and waits for CodeDeploy.

There is one ECS service per environment, so adding a second application also needs its own ECS service and ECR repository.

## Infrastructure

Pushes and pull requests only validate the Terraform. To change AWS, run the **Infrastructure** workflow by hand and choose an environment and action. The NAT gateway, load balancer and Fargate tasks cost money while they exist; use `destroy` when finished.

## Setup

- Repository secrets: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `TF_STATE_BUCKET` (an existing S3 bucket)
- Parameter Store: `/monorepo-cicd/SONAR_TOKEN` (SecureString) and `/monorepo-cicd/SONAR_HOST_URL`
