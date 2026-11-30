# 30-Day Cloud/DevOps Plan — Progress Notes

Goal: land a Cloud Support Engineer / Junior Cloud Engineer / Junior DevOps role.
Following a 30-day plan (AWS Break-Fix Lab, Azure landing zone, AZ-104, Kubernetes basics).
Starting point: new to Linux, Terraform and AWS. Learning hands-on, day by day.

## Environment

- Windows host, using **WSL2 Ubuntu** (not VirtualBox — a VM kept crashing with disk
  I/O errors and corrupted its root filesystem; moved to WSL2 instead).
- Repo moved to `C:\Users\dell\Documents\GitHub\aws-breakfix-lab` (accessible from
  WSL at `/mnt/c/Users/dell/Documents/GitHub/aws-breakfix-lab`) so it can be worked
  on from Claude Code.
- Note: files under `/mnt/c/...` don't carry real Linux permission bits (WSL shows
  everything as `777` there), since Windows doesn't have a Linux permission model.
  This only matters if a task specifically needs real permission behavior — in that
  case, do that one piece in the Linux home directory (`~`) instead.

## Day 1 — Linux fundamentals, IAM refresh, repo scaffold

**Linux concepts covered:**
- Filesystem layout (`/etc`, `/var/log`, `/home`, `/tmp`, `/usr/bin`, `/opt`, `/proc`, `/dev`)
- Users/groups: `/etc/passwd`, `/etc/shadow`, `/etc/group`; `useradd`, `usermod -aG`
  (learned the `-a` flag is critical — without it, `-G` replaces all existing groups)
- `ls -l` permission string reading, octal notation (755, 644, 600, 700)
- Directory permissions behave differently from file permissions:
  - `r` on a directory = can list filenames
  - `x` on a directory = can enter/traverse it, needed to open any file inside
  - Confirmed hands-on: a directory with `r` but no `x` lets `ls` show filenames but
    `cat` fails with "Permission denied"
  - Deleting a file depends on the **directory's** write permission, not the file's
    own permissions (confirmed: `rm` succeeded on a read-only file because the
    parent directory was writable)
- umask: 022 default → files 644, dirs 755. Tested 002, 007, 077 and confirmed
  resulting permissions each time.
- setgid on a directory (`chmod 2770`): new files inside automatically inherit the
  directory's group. Confirmed hands-on with `/srv/project` (group `devops`):
  files created by a group member came out owned by that group automatically.
- Hands-on drill completed: created `alice`, `bob`, `devops` group; `/srv/project`
  with `2770` + `chgrp devops`; confirmed alice (in devops) could create files,
  bob (not in devops) got "Permission denied".
- `./hello.sh` drill: new script has no execute bit by default (`-rw-r--r--`);
  running it without `chmod u+x` gives `Permission denied`.

**IAM policy evaluation logic (reviewed, not yet hands-on):**
Default deny → explicit deny always wins → SCPs/RCPs must allow → resource-based
policies can grant (same account) → permission boundaries/session policies must also
allow (cap only, never grant) → identity-based policies must allow. Cross-account
access needs both sides to agree (resource policy trusts the account, AND identity
policy allows the call).

**AWS account setup completed:**
- MFA enabled on root account
- $5/month budget with alerts configured (note: budget *alerts* only — AWS has no
  true hard spending cap; a Budget Action can auto-attach a deny policy at a higher
  threshold, which is the closest equivalent, not yet set up)
- Email verification for budget alerts had delivery issues — not yet resolved, but
  not blocking (budget still works, just check console manually for now)

**Repo scaffolded:** `aws-breakfix-lab/` with `modules/base-vpc/`,
`scenarios/01-ec2-no-internet/`, `runbooks/` (with `TEMPLATE.md`), `docs/`,
`.gitignore` (ignoring `.terraform/`, `*.tfstate*`, `*.tfvars`), skeleton `README.md`
with an empty scenario table. Git initialized, branch renamed to `main`.

**Still open from Day 1 (carry forward, low priority):**
- Answer the 5 Day 1 check questions properly (directory permission reasoning, IAM
  boundary/deny interaction, umask/setgid explanation) — partially demonstrated
  hands-on above, but not yet written up formally.
- First mistakes-log entry not yet written (should cover: the VM crash/WSL switch,
  and the `usermod -aG` lesson).

## Bandit wargame progress (OverTheWire, supplementary CLI practice)

Completed through roughly Level 5→6. Key lessons banked:
- Level 0→1: filenames starting with `-` need `./` prefix (e.g. `cat ./-`) since
  the shell/command treats a leading `-` as an option flag.
- Level 2→3: filenames with spaces need quotes, backslash-escaping, or Tab completion.
- Level 2→3 (actual file was `--spaces in this filename--`): combined both lessons —
  needed `./` prefix AND quoting/escaping for the spaces.
- Level 3→4: hidden (dot-prefixed) files don't show with plain `ls`; need `ls -a`.
- Level 5→6: used `find . -type f -size 1033c ! -executable` to filter by size
  (in bytes, `c` suffix), file type, and permission across many subdirectories.

## Day 2 (in progress) — Processes/services/logs, VPC refresher, Scenario 1

**Plan for today:**
1. Carry over Day 1 open items (repo scaffold ✅ done; mistakes log + check
   questions still pending)
2. Processes & services: `ps aux`, `top`, `systemctl status/start/stop`,
   `journalctl -u <service>`, writing a systemd unit by hand (a heartbeat script
   that logs to `/tmp/heartbeat.log` every 5s, run as a systemd service)
3. VPC refresher: VPC/CIDR, subnets tied to an AZ, public vs private subnet
   (determined by route table), Internet Gateway (IGW), NAT Gateway, route tables
4. **Scenario 1 build (main task now):** "EC2 cannot reach the internet"
   - Location: `scenarios/01-ec2-no-internet/`
   - Needed resources: VPC, one public subnet, IGW, route table
     (`0.0.0.0/0 → igw`), security group allowing outbound, one EC2 instance
   - `inject_fault` boolean variable (default `false`) that, when `true`, removes
     the `0.0.0.0/0` route (e.g. via `count = var.inject_fault ? 0 : 1` on the
     `aws_route` resource) — this is the "inject fault" pattern used across all
     12 scenarios in the plan
   - Workflow: `terraform apply` healthy first → confirm `curl -I https://google.com`
     works from the instance → `terraform apply -var="inject_fault=true"` →
     diagnose using `ip route`, `curl -v`, traceroute/mtr, AWS console route table
     — without being told the cause in advance → `terraform destroy` after
   - Deliverables still needed: `validate.sh` (checks connectivity, e.g. curl
     exit code against expected HTTP 200) and a runbook filled from
     `runbooks/TEMPLATE.md` (Symptoms / Diagnostic commands / Root cause / Fix /
     Prevention / Time to diagnose)

## Other repos already on GitHub (for context — not part of this plan, built earlier)

- `aws-iam-security-audit`: Python/boto3 read-only tool auditing IAM/S3/security
  group/CloudTrail misconfigurations, with Lambda+EventBridge automation, SNS
  alerts, S3/Glue/Athena findings history, moto-based tests, GitHub Actions CI.
  Built with heavy AI assistance (Claude) — user supervised but needs to review
  and deeply understand the actual code before claiming it in interviews. Not yet
  walked through line-by-line.
- `dockerized-app-aws-terraform-cicd`: planned project (Flask/Node app, Docker,
  Terraform for VPC/EC2/ECR/IAM, GitHub Actions CI/CD with OIDC, CloudWatch).
  Status/completeness not yet confirmed against this plan's progress.

## How to help going forward

- User is genuinely new to Linux/Terraform/AWS — explain concepts, don't just hand
  over final code. Confirm understanding before moving to the next resource/step.
  (Working style established in prior chat: step-by-step, one command at a time,
  asking for exact terminal output/errors before proceeding.)
- Keep cost-safety habits: `terraform destroy` at the end of every session,
  mind budget alerts.
- Mistakes/errors are logged in `docs/mistakes-log.md` — encourage adding entries
  as things break (this doubles as interview STAR-story material later).
