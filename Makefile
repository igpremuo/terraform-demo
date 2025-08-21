linter:
	terraform fmt -recursive

plan:
	terraform plan -out=./devops.tfplan

deploy: plan
	terraform apply ./devops.tfplan
