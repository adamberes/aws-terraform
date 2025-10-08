#!/bin/bash

set -euo pipefail  # Strict error handling

# Define your variables in ONE place
OLD_VPC="my-first-vpc2"
NEW_VPC="my-first-vpc"
REGION="eu-central-1"
AZ="${REGION}a"

# Configuration
declare -A replacements=(
  ["default = \"${REGION}\""]="default = \"${REGION}\""
  ["default = \"${REGION}a\""]="default = \"${AZ}\""
  ["resource \"aws_vpc\" \"${OLD_VPC}\""]="resource \"aws_vpc\" \"${NEW_VPC}\""
  ["vpc_id = aws_vpc.${OLD_VPC}"]="vpc_id = aws_vpc.${NEW_VPC}"
  ["default_route_table_id = aws_vpc.${OLD_VPC}.default_route_table_id"]="default_route_table_id = aws_vpc.${NEW_VPC}.default_route_table_id"
  ["value       = aws_vpc.${OLD_VPC}.id"]="value       = aws_vpc.${NEW_VPC}.id"
  ["value       = aws_vpc.${OLD_VPC}"]="value       = aws_vpc.${NEW_VPC}"
  ["vpc_name    = \"${OLD_VPC}\""]="vpc_name    = \"${NEW_VPC}\""
  )
files=("vpc.tf" "variables.tf" "output.tf" "../ec2-4-onlyVpc/resources.tf")

# Main execution
for file in "${files[@]}"; do
  if [[ ! -f "$file" ]]; then
    echo "Warning: $file not found, skipping" >&2
    continue
  fi
  
  for search in "${!replacements[@]}"; do
    replace="${replacements[$search]}"
    if grep -q "$search" "$file"; then
      sed -i "s/$search/$replace/" "$file"
      printf "Replaced '%s' with '%s' in %s\n" "$search" "$replace" "$file"
    fi
  done
done