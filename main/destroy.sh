#!/bin/bash

echo "Destroying infrastructure..."
cd infra

terraform destroy -auto-approve
