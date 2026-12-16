HADOOP SECURISE 3.0.0 - LABORATOIRE AUTONOME
===========================================

PREREQUIS
- Machine virtuelle Linux.
- Podman installe et accessible.
- Bash, gzip et sha256sum.
- Espace disque suffisant.

INSTALLATION
bash install.sh

DEMARRAGE
bash start.sh

ARRET
bash stop.sh

VERIFICATION
bash verify.sh

INTEGRITE DU PAQUET
bash verifier-archives.sh

Aucune phrase de passe GPG n'est necessaire.

Les secrets Kerberos, TLS et KMS sont generes
automatiquement pour chaque installation.

Le premier demarrage initialise HDFS et cree
le fichier bancaire fictif dans une zone AES-256.

Les demarrages suivants conservent les donnees
et les secrets dans leurs volumes respectifs.

PROTECTIONS
- Kerberos et SPNEGO.
- HTTPS/TLS.
- Chiffrement RPC et des transferts HDFS.
- Hadoop KMS.
- Chiffrement au repos AES-256.
- Permissions HDFS strictes.
- Journalisation d'audit.

ACCES RESEAU DU LABORATOIRE
Detection automatique de l'adresse IPv4 privee de la VM.
NameNode HTTPS : IP_VM:19871
DataNode HTTPS : IP_VM:19865

Utiliser uniquement un reseau de laboratoire isole.
Pour choisir une adresse manuellement :
HADOOP_BIND_IP=ADRESSE_IP bash install.sh

Pour limiter l'acces a la VM locale :
HADOOP_BIND_IP=127.0.0.1 bash install.sh

Les ports Kerberos, RPC et KMS ne sont pas publies.

IMPORTANT
Ce laboratoire est reserve aux tests academiques.
Hadoop 3.0.0 est une ancienne version.
Ne pas utiliser en production.
Ne pas supprimer les volumes sans sauvegarde.
Ne pas distribuer les volumes contenant les secrets.
Les donnees bancaires sont fictives.
