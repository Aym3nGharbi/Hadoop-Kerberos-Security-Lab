# Security hardening

The final Hadoop configuration applies three layers of control to its data paths.

| Control | Implementation |
| --- | --- |
| Identity | Kerberos authentication and Hadoop service authorization. The NameNode, DataNode and WebHDFS use service principal and keytab settings. WebHDFS negotiates Kerberos over HTTP via SPNEGO. |
| Transport | HTTPS-only NameNode and DataNode web endpoints. Hadoop RPC and HDFS block transfer use the privacy protection setting. |
| Authorization | HDFS file permissions and ACL support, restricted ownership and modes on the fixture, and Hadoop KMS service and key permissions. |
| At-rest encryption | The startup script creates a 256-bit key and provisions an HDFS encryption zone. The fixture is seeded inside that zone. |
| Secret handling | A network-disabled initialization run generates installation-specific Kerberos and TLS credentials. KMS state and the installation secrets live outside the HDFS data volume. |
| Audit logging | The final image configures the NameNode audit logger. The review verified the configuration statically. |

The [core-site](../configs/hadoop/core-site.fragment.xml) and [hdfs-site](../configs/hadoop/hdfs-site.fragment.xml) fragments contain the reviewed non-sensitive properties. Merge individual properties only in an already configured test environment. A complete installation also requires locally defined service principals, authorized identities, certificate names and trust, keytab references, data paths and KMS policy. Keep those deployment-specific files outside version control.

HDFS encryption zones protect file data persisted under the zone. Files elsewhere depend on their own controls, and an authorized client receives plaintext. See [Transparent Encryption in HDFS](https://hadoop.apache.org/docs/r3.0.0/hadoop-project-dist/hadoop-hdfs/TransparentEncryption.html).
