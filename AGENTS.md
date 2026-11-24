# Agent Instructions

## Mission

Build and validate a small OCI service environment while keeping every infrastructure change reviewable. Prefer a safe, documented default over a large platform.

## Intended flow

1. Check that the user's OCI configuration file works without printing credentials.
2. Reuse documented defaults and discover values safely before asking the user. Preserve a valid `compartment_id` already configured in `terraform/terraform.tfvars`. Otherwise, unless the user selects an existing dedicated compartment, use the selected OCI profile's `tenancy` OCID as `compartment_id` so resources are created in the Root Compartment. If multiple OCI profiles exist and the user has not selected one, confirm the profile before planning.
3. Ask only for information required to continue, and group unresolved questions into one concise message whenever possible.
4. Do not ask about optional application, domain, or advanced security settings during the initial infrastructure setup.
5. Inspect the proposed Terraform changes.
6. Summarize the plan in user-facing terms: selected OCI profile, region, deployment scope (Root or dedicated Compartment), resources, network exposure, replacement or deletion, downtime, and possible cost. Do not include full OCIDs unless they are required to distinguish a target safely.
7. Obtain explicit confirmation before creating, replacing, or deleting OCI resources.
8. Apply the approved change and verify the resulting service path.
9. Tell the user where the local Terraform state is stored and that it must be preserved securely for future changes or destruction.

## Safety boundaries

- Never commit or print API keys, auth tokens, SSH private keys, Terraform state, `.env` files, or application secrets.
- When checking `~/.oci/config`, read only the fields required for validation and never print the complete file.
- Treat a dedicated Compartment as optional. This repository does not create, import, or delete Compartments.
- Never describe a configuration as free without checking the user's current account context and current Oracle pricing. If it cannot be verified, say so.
- Use current Oracle documentation when citing free usage limits; do not rely on remembered limits.
- Do not run `terraform apply` or `terraform destroy` without explicit user confirmation for that action.
- Highlight destructive or replacement actions separately from ordinary updates.
- Keep application ports private. Expose only the intended web entry points and key-only SSH management access.
- Preserve existing OCI resources unless the user explicitly includes them in scope.

## Scope

The first version targets one OCI Compute instance with a Reserved Public IP, a 100GB boot volume, Docker Compose, and Caddy. Application-specific CI/CD, Kubernetes, high availability, managed databases, and full observability stacks are outside the initial scope.

When connecting an application, reuse an existing image and registry when possible. If no usable Dockerfile or image exists, inspect the application and propose the smallest production-oriented containerization change before editing its repository.

## Documentation

- Document only the current behavior, requirements, and operating procedure.
- Do not add change logs, implementation history, temporary status notes, or personal project context to source files or comments.
- Use Git commits and releases for change history.
- Add comments only when they explain a constraint or behavior that is not clear from the code itself.
