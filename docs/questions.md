# Questions

How this works: write your answer under each **Answer:** line, in your own words, without looking things up first. Then try again with notes if you got stuck, and mark it. At the end of the session we review together and correct mistakes.

Mark each answer yourself: `[ ]` not answered, `[~]` unsure, `[x]` confident.

---

## Day 1: Linux and IAM

### D1-Q1 [ ]
A directory has `r` but no `x` for you. Which of these work: `ls dir`, `cat dir/file.txt`, `cd dir`? Explain why each works or fails.

**Answer:**


### D1-Q2 [ ]
A file is read-only (`-r--r--r--`) but its parent directory is writable. Can you delete the file? Why? What would change if the directory were read-only instead?

**Answer:**


### D1-Q3 [ ]
With `umask 027`, what permissions do a new file and a new directory get? Show the calculation.

**Answer:**


### D1-Q4 [ ]
What does `chmod 2770 /srv/project` do, and what problem does the `2` (setgid) solve for a team sharing a folder?

**Answer:**


### D1-Q5 [ ]
What is the difference between `usermod -G devops alice` and `usermod -aG devops alice`? What goes wrong with the first one?

**Answer:**


### D1-Q6 [ ]
An IAM user has an identity policy that allows `s3:*`, but a permission boundary that allows only `s3:GetObject`. What can the user actually do? Can the boundary grant permissions by itself?

**Answer:**


### D1-Q7 [ ]
A policy has an explicit `Deny` for an action, and another policy has an `Allow` for the same action. What happens, and why?

**Answer:**


---

## Day 2: Scenario 1 (EC2 cannot reach the internet)

### S1-Q1 [ ]
What makes a subnet "public"? Which single resource or rule decides it?

**Answer:**


### S1-Q2 [ ]
In your own words: what is the difference between a route table, a security group and a network ACL? Give one question each one answers.

**Answer:**


### S1-Q3 [ ]
What does `0.0.0.0/0` mean? How is it different from `10.0.0.0/16`?

**Answer:**


### S1-Q4 [ ]
Explain `count = var.inject_fault ? 0 : 1`. What happens to the resource when `inject_fault` is `true`, and why does Terraform then plan "1 to destroy"?

**Answer:**


### S1-Q5 [ ]
Why does the subnet need `map_public_ip_on_launch = true` as well as the route to the internet gateway?

**Answer:**


### S1-Q6 [ ]
Why did the Session Manager session freeze when the route was removed, even though the instance was still running and its status checks passed?

**Answer:**


### S1-Q7 [ ]
Fleet Manager showed the instance as "Online" right after the fault. Why can a status page show a stale value, and what does that teach about diagnosis?

**Answer:**


### S1-Q8 [ ]
In the IAM role's trust policy, why is the principal `ec2.amazonaws.com`? What would happen if it were your own user instead?

**Answer:**


### S1-Q9 [ ]
Your terminal (the one running Terraform) uses the `Sai-Admin` user. The instance uses a role. What does each identity do, and why are they separate?

**Answer:**


### S1-Q10 [ ]
What do `terraform init`, `terraform plan` and `terraform apply` each do? Which of them changes real AWS resources?

**Answer:**


### S1-Q11 [ ]
`validate.sh` can print `FAIL: curl exit code 28`, `6` or `0` with HTTP code `404`. What does each case mean about where the problem is?

**Answer:**


### S1-Q12 [ ]
After you fixed the route, the SSM session still would not connect for a few minutes. What should you verify after any fix, and why isn't "the fix was applied" enough?

**Answer:**


---

## Day 2: Linux processes and systemd (heartbeat service)

### SD-Q1 [ ]
The unit file has three sections: `[Unit]`, `[Service]` and `[Install]`. What is each one for? Name one setting from each.

**Answer:**


### SD-Q2 [ ]
You killed the main process with `kill -9` and systemd brought it back. Why did that count as a failure for `Restart=on-failure`? Would the service restart if the script ended cleanly with `exit 0`? What would you change to make it restart in that case too?

**Answer:**


### SD-Q3 [ ]
The old process had PID 12364 and the new one had PID 13146. What does the changed PID prove?

**Answer:**


### SD-Q4 [ ]
What is the difference between `systemctl start` and `systemctl enable`? What do `is-active` and `is-enabled` each answer?

**Answer:**


### SD-Q5 [ ]
Why did you have to run `systemctl daemon-reload` after copying the unit file? When else would you need it?

**Answer:**


### SD-Q6 [ ]
The service wrote its output in two places: `/tmp/heartbeat.log` and the journal. How do you read each one? Why might `journalctl -u <service>` be the better first stop when a service fails?

**Answer:**


### SD-Q7 [ ]
We copied the script to `/usr/local/bin` with `install -m 755` instead of running it from the repo folder under `/mnt/c`. Why?

**Answer:**


---

## Review notes (filled in at the end of the session)

Nothing here yet.
