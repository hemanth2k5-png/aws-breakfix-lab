# Runbook: EC2 cannot reach the internet

Scenario code: [`scenarios/01-ec2-no-internet`](../scenarios/01-ec2-no-internet)
Evidence: [`evidence/01-ec2-no-internet`](../evidence/01-ec2-no-internet)

## Symptoms

- `curl https://google.com` from the instance hangs and then times out.
- An SSM Session Manager session to the instance freezes (no input accepted).
- The instance still shows **running** with all **status checks passing**, so it looks healthy from the EC2 console.
- The EC2 system log is clean and shows the SSM agent running.

Healthy baseline for comparison: `curl -I https://google.com` returns `HTTP/2 301` and `ip route` shows a default route via the subnet gateway.

![Healthy curl](../evidence/01-ec2-no-internet/03-healthy-curl-from-instance.png)
![Healthy ip route](../evidence/01-ec2-no-internet/04-healthy-ip-route-and-exit-code.png)
![SSM session frozen](../evidence/01-ec2-no-internet/05-fault-ssm-session-frozen.png)

## Diagnostic commands

Work from "is the machine alive?" outward to "where does the traffic go?".

| Step | Command / console view | What it told me |
|------|------------------------|-----------------|
| 1 | `curl -v --max-time 10 https://google.com` (on the instance) | Fails to connect and times out, so the problem is on the network path, not in the application. |
| 2 | `ip route` (on the instance) | Looks the same as the healthy baseline. The instance's own routing table is not where the fault lives; the VPC route table decides how traffic leaves the subnet. |
| 3 | EC2 console, **Status checks** | 3/3 passed, so the instance and the OS are fine. |
| 4 | EC2 console, **Get system log** | Clean boot, SSM agent running, no errors. Rules out an OS or boot problem. |
| 5 | Systems Manager, **Fleet Manager** ping status | Showed **Online**, which was a stale reading: the heartbeat status lags behind reality, so one signal alone is not trustworthy. |
| 6 | VPC console, route table `breakfix-01-public-rt`, **Routes** tab | Only `10.0.0.0/16 -> local` is present. The `0.0.0.0/0 -> igw` route is missing. **This is the cause.** |
| 7 | VPC console, route table **Subnet associations** tab | The table is still associated with the public subnet, so the association is not the problem. |

![Status checks pass](../evidence/01-ec2-no-internet/06-fault-instance-status-checks-pass.png)
![System log healthy](../evidence/01-ec2-no-internet/07-fault-system-log-healthy.png)
![Fleet Manager stale Online](../evidence/01-ec2-no-internet/08-fault-fleet-manager-online-stale.png)
![Route table missing default route](../evidence/01-ec2-no-internet/09-fault-route-table-missing-default-route.png)

For comparison, the healthy route table and association:

![Healthy route table](../evidence/01-ec2-no-internet/01-healthy-route-table.png)
![Healthy subnet association](../evidence/01-ec2-no-internet/02-healthy-subnet-association.png)

## Root cause

The route table attached to the public subnet lost its default route (`0.0.0.0/0 -> Internet Gateway`). Without it, traffic to any address outside the VPC CIDR has nowhere to go, so the instance cannot reach the internet. Because the SSM agent also needs outbound access to the SSM service, the Session Manager session froze at the same moment.

Routes decide **where** traffic goes. Security groups decide **whether** it is allowed. The security group here allowed all outbound traffic and was not at fault.

In this lab the fault is injected by Terraform: `count = var.inject_fault ? 0 : 1` on the `aws_route` resource removes the route when `inject_fault=true`.

![Inject fault apply](../evidence/01-ec2-no-internet/11-terraform-apply-inject-fault.png)

## Fix

Recreate the default route to the Internet Gateway. With Terraform, run `terraform apply` with `inject_fault` back at its default (`false`). The plan shows `1 to add`.

```bash
terraform apply
```

Then verify the symptom, not just the fix:

1. Open a **new** SSM session. The old frozen session is stale and the agent took several minutes to recover after the route returned.
2. Run `curl -I https://google.com` and expect `HTTP/2 301`.
3. Run `validate.sh` and expect `PASS` and exit code `0`.

![Restore route apply](../evidence/01-ec2-no-internet/12-terraform-apply-restore-route.png)
![Fixed curl](../evidence/01-ec2-no-internet/13-fixed-curl-from-instance.png)
![validate.sh PASS](../evidence/01-ec2-no-internet/10-validate-sh-pass.png)

## Prevention

- Manage routes in Terraform and review changes to route tables in pull requests, so a removed route shows up in a plan before it is applied.
- Alert on route table changes (CloudTrail `DeleteRoute` / `ReplaceRoute` events with an EventBridge rule or a CloudWatch alarm).
- Use AWS Config rules to flag public subnets that lose their internet route.
- Consider VPC endpoints for SSM (`ssm`, `ssmmessages`, `ec2messages`) so that instance management does not depend on the internet path.
- Keep a break-glass way in that does not rely on the broken path.

## Time to diagnose

Not recorded for this scenario (I did not start a timer). From Scenario 2 onward, note the time the fault is applied and the time the root cause is found.

Lessons for next time:
- If SSH and SSM both die while the instance is "running" with passing checks, suspect networking before the OS.
- A status page can lag behind reality; confirm with a second signal.
- After fixing the root cause, verify the original symptom separately. Dependent services (here SSM) can take a few minutes to recover.
