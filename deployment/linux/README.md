# Linux fleet integration

Linux deployment should be performed by the organisation's existing configuration-management system (for example Ansible), not by running this repository's preflight as root across a fleet. Suggested pipeline:

1. Install/pin Suricata from approved package repositories using the organisation's package role.
2. Render per-site config from reviewed templates and secret-free variables.
3. Stage candidate config/rules to a versioned directory.
4. Execute the exact installed binary with config-test mode; fail the deployment if it returns non-zero.
5. Promote only after validation, then apply the organisation-approved service/reload operation and verify EVE, rules, canary, drops, resources, and collector delivery.
6. Roll back to known-good artifacts on any failed gate. Test reload/restart impact on the chosen run mode first.

The repository does not include an Ansible playbook because there is no target distro, service unit, interface topology, rule path, or log transport to safely template. Do not guess those values. Require protected allowlist enforcement before any future inline feature.
