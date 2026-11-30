# Mistakes log

Format: what happened -> why -> what I learned. These double as interview stories.

## 1. VirtualBox VM kept crashing, switched to WSL2
- **What happened:** The Ubuntu VM crashed repeatedly with disk I/O errors and its root filesystem got corrupted.
- **Why:** Unstable virtual disk on the host.
- **Learned:** Do not fight a broken environment. WSL2 Ubuntu gives a stable Linux shell, and the repo lives on the Windows drive so Claude Code can also work on it.

## 2. `usermod -G` without `-a`
- **What happened:** Using `-G` alone replaces all of a user's supplementary groups.
- **Learned:** Always use `usermod -aG group user` to **append**.

## 3. `apt installl` typo
- **What happened:** `Error: Invalid operation installl`.
- **Learned:** Read the error text literally. apt has a fixed set of operations, and anything else is rejected.

## 4. Lowercase `name` tag key on AWS resources
- **What happened:** The VPC, subnet, internet gateway, security group and instance were tagged with `name` instead of `Name`. In the console the Name column was blank for the instance.
- **Why:** AWS tag keys are case-sensitive, and the console only uses the capital-N `Name` tag as the display name.
- **Learned:** Read `terraform plan` output carefully, including tag keys. Terraform accepted the config because it was valid, just wrong. Fixed afterwards: all tags now use `Name`, and the `ecr2` and `a12023` typos were corrected too.

## 5. `https"//google.com` and the `>` prompt
- **What happened:** A double quote instead of a colon left a string open, and the shell showed the `>` continuation prompt.
- **Learned:** A `>` prompt means the shell is waiting for more input. `Ctrl+C` cancels it.

## 6. Writing a file in a directory the SSM user cannot write to
- **What happened:** `cat > validate.sh` failed with `Permission denied` in the SSM session, then `bash validate.sh` said "No such file".
- **Why:** The `ssm-user` session started in a directory it had no write permission on. Also, the file I wrote on my laptop did not exist on the instance, which is a separate machine.
- **Learned:** Directory write permission controls creating files. Move to `/tmp` or `~` first. The EC2 instance and my laptop do not share files.

## 7. Empty `terraform.tfstate` files in the wrong folders
- **What happened:** Empty state files (`"resources": []`) showed up in `docs/` and `scenarios/`, outside the scenario folder.
- **Why:** Terraform commands were run from the wrong working directory.
- **Learned:** Run `pwd` before running Terraform. State files belong with the configuration they describe, and they are gitignored.

## 8. SSM session dead after fixing the route
- **What happened:** After restoring the route, the Session Manager console said "not connected" for several minutes even though the API showed the instance Online.
- **Why:** The agent had been failing to reach AWS during the outage and was backing off. The old session was also stale.
- **Learned:** Verify the original symptom after the fix, not just the fix. Open a new session instead of reviving the old one.
