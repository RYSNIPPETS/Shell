# Security Policy

## Supported Versions

This repository contains standalone shell scripts and does not use numbered
releases. Security fixes are applied only to the latest version on the
`main` branch.

| Version | Supported |
| ------- | --------- |
| Latest `main` branch | Yes |
| Older commits and forks | No |

## Reporting a Vulnerability

Please do not report security vulnerabilities through public GitHub issues.

Instead, use GitHub's private vulnerability reporting feature:

https://github.com/ryroeu/shell/security/advisories/new

When submitting a report, please include:

- The affected script and commit, if known
- The operating system and shell used
- Steps to reproduce the issue
- The potential security impact
- Any suggested mitigation
- Whether the issue has been publicly disclosed

Do not include passwords, access tokens, private keys, or other secrets in
your report.

You should receive an acknowledgment within 7 days. Updates will be provided
as the issue is investigated. Please allow time for a fix before publicly
disclosing the vulnerability.

## Scope

Relevant security issues may include:

- Command or argument injection
- Unsafe handling of passwords or credentials
- Unintended file deletion or modification
- Insecure software downloads or repository configuration
- Incorrect privilege escalation or `sudo` usage
- Bypassing security checks
- Execution of untrusted code

Vulnerabilities in software installed by these scripts should normally be
reported to that software's maintainers, unless the vulnerability is caused
by how a script installs or configures it.

## Safe Usage

Some scripts require elevated privileges and can modify system configuration.
Review a script before running it, use it only on a supported operating
system, and test it in a non-production environment when possible.
