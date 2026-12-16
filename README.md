# Hadoop & Kerberos Security Lab

**Security Assessment, Infrastructure Hardening & Automated Secure Deployment**

![Hadoop and Kerberos Security Lab banner](assets/banner.svg)

![Hadoop 3.0.0](https://img.shields.io/badge/Hadoop-3.0.0-164e63)
![Authentication: Kerberos](https://img.shields.io/badge/Authentication-Kerberos-1e3a5f)
![Runtime: Podman](https://img.shields.io/badge/Runtime-Podman-14532d)

[Assessment](#security-assessment) Â· [Architecture](#lab-architecture) Â· [Results](#beforeafter-validation-results) Â· [Download and deployment](#download--deploy-the-complete-lab)

## Overview

This lab assessed WebHDFS on Apache Hadoop 3.0.0, hardened the deployment with Kerberos and layered data protections, and packaged the secured environment for repeatable installation with Podman. It follows the original work from identification of an authentication weakness through remediation, defensive validation and automated deployment.

## Security assessment

The original test environment used a Windows client and a Kali Linux server running HDFS and WebHDFS. HDFS directory and file permissions were already restrictive. Hadoop's simple authentication mode accepted a client-declared identity, so those permissions could be applied to an identity the server had never verified. The lab observed both a confidentiality impact through a successful unauthorized read and an integrity impact through unauthorized replacement of a synthetic file.

## Lab architecture

![A Linux VM runs Podman with a NameNode, DataNode, Kerberos KDC, Hadoop KMS, HDFS state and a private secrets volume.](assets/architecture.svg)

*Final deployment. One Podman container runs the Hadoop and Kerberos services. The installer maps the NameNode and DataNode HTTPS listeners and keeps the KDC, Hadoop RPC and KMS off the host's published ports.*

[Architecture details](docs/architecture.md) describe both environments, the service boundaries and persistent storage.

## Implemented security controls

| Area | Controls verified in the original image |
| --- | --- |
| Identity and transport | Kerberos authentication, SPNEGO for WebHDFS, HTTPS-only web endpoints, and privacy for Hadoop RPC and HDFS block transfers |
| Access control | Hadoop service authorization, HDFS file permissions and ACL support, HDFS block access tokens, and Hadoop KMS access policies |
| Data protection | A 256-bit key managed by Hadoop KMS and an HDFS encryption zone for the synthetic dataset |
| Secret management and audit | Per-installation Kerberos and TLS material, KMS state in a separate secrets volume, and HDFS audit logging configuration |

## Before/After validation results

The original assessment recorded these WebHDFS results against the synthetic HDFS dataset.

| Security test | Before hardening | After hardening |
| --- | --- | --- |
| Unauthorized read | HTTP 200 OK | HTTP 401 Unauthorized |
| Unauthorized modification | HTTP 201 Created | HTTP 401 Unauthorized |

The post-hardening requests lacked valid Kerberos authentication. These observations cover the tested operations. The autonomous bundle's `verify.sh` separately expects HTTP 401 without authentication and HTTP 200 after Kerberos negotiation for a read-only metadata request. It also checks encryption metadata, HDFS readback integrity and TLS certificate trust. The project owner validated the complete bundle on Linux with Podman. [Validation details](docs/validation.md) explain the evidence and scope of each check.

## Automated lab lifecycle

| Original script | Role |
| --- | --- |
| [install.sh](lab/install.sh) | Checks Podman and bundle integrity, imports the image, creates the two volumes, initializes secrets in a network-disabled container and creates the lab container. |
| [start.sh](lab/start.sh) | Starts the container, waits for HDFS initialization and calls `verify.sh` automatically. |
| [verify.sh](lab/verify.sh) | Waits for a working Kerberos-authenticated HDFS read, checks encryption metadata and SHA-256, then verifies TLS and WebHDFS status codes. |
| [stop.sh](lab/stop.sh) | Stops the Hadoop services and the container while preserving the volumes. |
| [verifier-archives.sh](lab/verifier-archives.sh) | Checks the seven files listed in the original `SHA256SUMS`. |

## Download & deploy the complete lab

The repository contains the architecture, original deployment scripts and security validation logic. The [lab directory](lab/) contains the seven original companion files. Installation also requires the Hadoop container image.

[![Download lab ZIP](https://img.shields.io/badge/Download-Lab%20ZIP-14532d?logo=github)](https://github.com/Aym3nGharbi/Hadoop-Kerberos-Security-Lab/releases/download/v1.0.0/Hadoop-Security-Lab-v1.0.0.zip)

GitHub Releases hosts the [complete lab ZIP](https://github.com/Aym3nGharbi/Hadoop-Kerberos-Security-Lab/releases/download/v1.0.0/Hadoop-Security-Lab-v1.0.0.zip) (1,227,496,294 bytes, about 1.14 GiB). The ZIP contains all eight original files together in one `Hadoop-Security-Lab/` directory, including the Hadoop image. Podman runs the lab locally inside your isolated Linux VM.

Use an isolated amd64 Linux VM with Podman, Bash, gzip, GNU coreutils (including `sha256sum`), iproute2 and enough disk space for the extracted package, image layers and volumes.

Download the lab ZIP, extract it and open the complete `Hadoop-Security-Lab/` folder in your VM. From that folder:

```bash
bash verifier-archives.sh
HADOOP_BIND_IP=127.0.0.1 bash install.sh
bash start.sh
bash verify.sh
bash stop.sh
```

Give each command time to finish. Startup already runs verification, so the standalone `verify.sh` step is optional when you want to repeat the checks. Keep the HTTPS listeners on loopback. HDFS data and installation secrets persist in separate local volumes between starts. The original French instructions are in [README.txt](lab/README.txt).

## Third-Party Licenses & Corresponding Sources

The [release assets](https://github.com/Aym3nGharbi/Hadoop-Kerberos-Security-Lab/releases/tag/v1.0.0) provide the [third-party notices](https://github.com/Aym3nGharbi/Hadoop-Kerberos-Security-Lab/releases/download/v1.0.0/THIRD-PARTY-NOTICES.txt), component inventory, and corresponding sources for Debian, Temurin and Hadoop dependencies as separate downloads. Use the lab ZIP for installation. The [release SHA-256 manifest](https://github.com/Aym3nGharbi/Hadoop-Kerberos-Security-Lab/releases/download/v1.0.0/SHA256SUMS-v1.0.0.txt) covers the ZIP and supporting files.

## Technology stack

| Technology | Role |
| --- | --- |
| Apache Hadoop 3.0.0, HDFS and WebHDFS | Single-NameNode and single-DataNode storage with a REST interface |
| MIT Kerberos and SPNEGO | User and service authentication |
| TLS and Hadoop KMS | HTTPS transport and HDFS encryption-zone keys |
| Linux, Podman and Eclipse Adoptium OpenJDK 8 | Local container runtime and Hadoop JVM |
| Bash and SHA-256 | Deployment lifecycle, release integrity and HDFS readback checks |

## Repository structure

| Path | Contents |
| --- | --- |
| [lab/](lab/) | Original Bash scripts, French instructions and SHA-256 manifest |
| [assets/](assets/) | SVG banner and final architecture |
| [docs/](docs/) | Architecture details and validation scope |

## Limitations

Hadoop 3.0.0 is a legacy release for isolated testing. The final deployment uses one DataNode. The automated WebHDFS check covers one NameNode metadata operation and one authenticated identity inside the container. The observed results do not cover a multi-role authorization matrix, host-side DataNode redirects or production readiness.
