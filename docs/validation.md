# Validation

## Academic lab evidence

The presentation records HTTP 401 for unauthenticated WebHDFS requests and HTTP 200 for an authenticated read operation. The original offline verifier checks the NameNode through a TLS trust file and expects the same 401/200 pair for one file metadata request. It also checks encryption metadata and compares the authenticated HDFS readback to a recorded SHA-256 digest. These are separate sources of evidence. The script's assertions describe its intended pass conditions.

| Control | What the evidence covers |
| --- | --- |
| Kerberos on WebHDFS | The presentation reports an authentication challenge and a successful authenticated read. The offline verifier specifies a single metadata request and one user. |
| Encryption zone | Archived startup logic creates a 256-bit key and an encryption zone. The original verifier checks the key name and AES/CTR metadata on its fixture. |
| Integrity on readback | The original verifier hashes the decrypted fixture and checks a fixed digest. A digest match would verify the returned content against the expected fixture. |
| Authorization and audit | Archived configuration establishes permission, KMS ACL and audit settings. A separate role-based validation suite and audit-log review were outside the recorded check. |

## Checks repeated for this repository

| Check | Result |
| --- | --- |
| Bash syntax | All five original Bash wrappers and both repository helpers passed `bash -n`. |
| Bundle integrity | Both the original verifier and the repository helper matched all seven files in the supplied manifest. The archive digest also matched in PowerShell. |
| Integrity helper behavior | Temporary fixtures passed the expected outcomes for a valid CRLF manifest, corrupt and missing files, duplicate and unexpected entries, path traversal and an incomplete manifest. |
| WebHDFS helper behavior | Local fixtures exercised the 401/200 decision, rejection of unexpected anonymous success and authenticated 403, and argument validation. A loopback TLS fixture confirmed certificate-name enforcement and the metadata request path. |
| Documentation assets | Relative links and fragments, XML and SVG structure, and SVG layout at desktop and mobile widths were checked. |

The helper tests ran on Windows with Git Bash. The loopback fixture served an HTTP response over TLS. A real SPNEGO exchange and fresh Hadoop deployment require the private image and an isolated Linux runtime. The manifest is unsigned and should come from a trusted copy of the bundle.

## Repeat the loopback WebHDFS check

Use a running lab on the same host or inside its container, Bash, a curl build with SPNEGO support, a valid local Kerberos credential cache and the CA or certificate file your WebHDFS installation trusts. Supply the hostname that matches the certificate and HTTP service principal. The helper connects on IPv4 loopback and preserves that hostname for TLS and SPNEGO.

```bash
bash scripts/validation/check-webhdfs.sh \
  lab.example 19871 /path/to/trusted-ca.crt /sample/fixture.csv
```

Replace the example inputs with values from the local lab. The helper sends a read-only metadata request twice. It expects 401 with authentication omitted and 200 after SPNEGO, and returns a nonzero exit status if either outcome differs. It prints status codes and discards response bodies. See [WebHDFS authentication in Hadoop 3.0.0](https://hadoop.apache.org/docs/r3.0.0/hadoop-project-dist/hadoop-hdfs/WebHDFS.html).
