# Validation evidence

## Original WebHDFS assessment

The Windows-to-Kali assessment showed that HDFS permissions distinguished between the names presented by clients. In simple authentication mode, that name could be accepted without proving the client's identity. A request under the visitor identity was refused on the protected directory. The session then recorded a successful read and a successful replacement of the synthetic file under an unverified owner identity. A separate read on the server confirmed that the replacement persisted.

The hardened endpoint returned a Kerberos negotiation challenge and rejected both the read and the attempted modification when the requests lacked valid Kerberos authentication. The [README table](../README.md#beforeafter-validation-results) records the status codes from those runs. The comparison concerns the tested operations and their authentication boundary.

## Original autonomous verifier

[verify.sh](../lab/verify.sh) runs in the Podman container. It waits for a Kerberos-authenticated read to succeed and then checks file encryption metadata, including the expected key name and AES/CTR mode. It compares the SHA-256 of the decrypted readback to the original expected value.

The verifier sends two read-only NameNode metadata requests over HTTPS with the local trust file. Its expected status pair is 401 without authentication and 200 with SPNEGO. This authenticated 200 is a distinct assertion in the autonomous script. The script covers one file and identity. The original before/after presentation covers unauthorized read and modification.

## Delivery integrity

The unmodified [manifest](../lab/SHA256SUMS) covers the container archive, the five Bash scripts and the French instructions. [verifier-archives.sh](../lab/verifier-archives.sh) checks all seven entries. The manifest measures file integrity and should be obtained with the trusted release bundle.
