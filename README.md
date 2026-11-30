# AWS Break-Fix Lab

A hands-on lab for learning to **diagnose broken AWS environments**. Each scenario builds a working setup with Terraform, deliberately breaks it, and asks you to find the cause using only the symptoms, the way a support engineer or on-call engineer would.

## Goals

- Build real troubleshooting skills for **Cloud Support Engineer** and **Junior Cloud / DevOps Engineer** roles.
- Learn Linux, Terraform and core AWS networking and IAM by doing, not by reading.
- Practise a repeatable method: observe the symptom, form a hypothesis, test it, find the root cause, fix it, then verify the original symptom.
- Produce a portfolio of runbooks and evidence that show how I diagnose problems, not only what I built.

## How a scenario works

1. **Build healthy.** `terraform apply` creates a working environment and a validation check proves it works.
2. **Inject the fault.** A boolean variable, `inject_fault`, breaks one thing on purpose:
   ```bash
   terraform apply -var="inject_fault=true"
   ```
3. **Diagnose blind.** Find the cause with Linux tools (`curl`, `ip route`, logs) and the AWS console, without looking at the Terraform.
4. **Fix and verify.** Restore the setup and re-run the validation.
5. **Write it up.** Fill in a runbook and keep screenshots as evidence.
6. **Clean up.** `terraform destroy` so nothing keeps costing money.

## Repository layout

```
scenarios/    Terraform for each break-fix scenario, with a validate.sh check
runbooks/     One runbook per scenario: symptoms, diagnosis, root cause, fix, prevention
evidence/     Screenshots that back up each runbook
docs/         Study notes and the mistakes log
```

## Scenarios

| # | Scenario | Skills practised |
|---|----------|------------------|
| 01 | [EC2 cannot reach the internet](runbooks/01-ec2-no-internet.md) | VPC routing, internet gateway, route tables, SSM, Linux networking tools |

More scenarios will be added to this table.

## Requirements

- An AWS account with a budget alert set up, and an IAM user (not root) with credentials configured
- Terraform and the AWS CLI
- Linux shell (WSL2 Ubuntu works well on Windows)

## Cost safety

Scenarios use small instances and are meant to be short-lived. Always run `terraform destroy` when you finish a session.
