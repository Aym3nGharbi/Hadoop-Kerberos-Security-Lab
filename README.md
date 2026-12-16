# Hadoop & Kerberos Security Lab

**Big Data Security Assessment, Infrastructure Hardening and Defensive Validation**

![Hadoop and Kerberos Security Lab banner](assets/banner.svg)

![Hadoop 3.0.0](https://img.shields.io/badge/Hadoop-3.0.0-164e63)
![Authentication: Kerberos](https://img.shields.io/badge/Authentication-Kerberos-1e3a5f)
![Runtime: Podman](https://img.shields.io/badge/Runtime-Podman-14532d)

[Architecture](#lab-architecture) Â· [Assessment](#security-assessment) Â· [Validation](#validation-results) Â· [Deployment](#deployment)

## Overview

This academic lab compares a Hadoop 3.0.0 baseline that used simple authentication with a hardened HDFS deployment. It focuses on whether WebHDFS can verify a client's identity, how HDFS and Hadoop KMS enforce access, and how the deployment protects data in transit and at rest.

The project traces configuration weaknesses to specific controls, then checks those controls against a synthetic dataset. It also packages the secured lab for offline installation on a Linux host.

## Lab architecture

![A Linux Podman host runs one container with an HDFS NameNode and DataNode, Kerberos KDC and Hadoop KMS. Two HTTPS listeners are published from the container. Separate volumes hold HDFS state and generated secrets.](assets/architecture.svg)

*Single-container deployment with one NameNode and one DataNode. The deployment publishes the two HTTPS listeners. Kerberos, HDFS RPC and KMS remain inside the lab.*

| Technology | Role in the lab |
| --- | --- |
| Apache Hadoop 3.0.0 and HDFS | File metadata, block storage and HDFS permissions |
| WebHDFS and HTTPS | REST interface over TLS, with certificate verification in the defensive check |
| MIT Kerberos and SPNEGO | User and service authentication, including HTTP negotiation |
| Hadoop KMS and HDFS encryption zones | Key access policy and AES-256 encryption for the synthetic fixture |
| Linux, OpenJDK 8 and Podman | Linux container image with an Eclipse Adoptium Java 8 runtime and a Podman-based host lifecycle |
| Bash and SHA-256 | Deployment automation, artifact integrity and readback checks |

## Security assessment

The baseline configuration paired simple authentication with an enabled WebHDFS interface. That combination makes reliable identity verification the first priority. The assessment also considered browser and CLI transport, file permissions, access to encryption keys, and the handling of service credentials. The findings concern [configuration and deployment choices](docs/security-assessment.md).

## Security hardening

- Enabled Kerberos for Hadoop and SPNEGO for WebHDFS. Configured HTTPS-only web listeners, with privacy enabled for RPC and HDFS data transfers.
- Enabled service authorization, HDFS permissions and ACL support. Configured Hadoop KMS permissions and an AES-256 encryption zone for the synthetic fixture.
- Generated Kerberos, TLS and KMS material per installation and stored it in a private volume separate from HDFS data. The deployment also configured a NameNode audit log.

## Validation results

| Check | Evidence |
| --- | --- |
| WebHDFS authentication | The academic presentation records HTTP 401 without authentication and HTTP 200 after Kerberos negotiation. |
| Protected HDFS read | The original verifier checks encryption metadata and compares the authenticated readback to a known SHA-256 digest. |
| Delivery bundle integrity | All seven manifest entries matched during the portfolio review. |
| Publication helpers | The [validation record](docs/validation.md) lists the local checks and their scope. |

The live Hadoop checks date to the academic lab. This review inspected the archived configuration and reran integrity checks on the delivery bundle.

## Deployment

The offline deployment workflow requires an isolated Linux VM, Podman and the original delivery bundle. The [deployment guide](docs/deployment.md) explains the private-bundle prerequisites, lifecycle and verification. This repository supplies sanitized configuration fragments and standalone validation helpers. A fresh clone needs the separate bundle for a complete lab run.

## Documentation

| Path | Contents |
| --- | --- |
| [Architecture](docs/architecture.md) | Service topology, network boundary and persistent state |
| [Security assessment](docs/security-assessment.md) | Configuration findings, impact and residual limitations |
| [Hardening](docs/hardening.md) | Implemented controls and sanitized properties |
| [Validation](docs/validation.md) | Historical observations, script assertions and checks rerun |
| [Deployment](docs/deployment.md) | Linux and Podman workflow for the offline bundle |
| [configs/hadoop/](configs/hadoop/) | Reference XML drawn from verified control settings |
| [scripts/validation/](scripts/validation/) | Delivery integrity and loopback WebHDFS checks |

## Limitations

Hadoop 3.0.0 is a legacy release. This single-node lab is intended for isolated academic use. The in-container WebHDFS check covers one metadata operation and one authenticated identity. Host-side DataNode redirects, authorization across roles, service recovery and a clean rebuild remain outside the verified scope.
