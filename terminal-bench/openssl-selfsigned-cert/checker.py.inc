"""Display the development certificate's common name and expiration date."""
from datetime import datetime, timezone
from pathlib import Path
import ssl
import subprocess

certificate = Path("/app/ssl/server.crt")
result = subprocess.run(
    ["openssl", "x509", "-in", certificate, "-noout", "-subject", "-enddate", "-nameopt", "RFC2253"],
    check=True, capture_output=True, text=True,
)
fields = dict(line.split("=", 1) for line in result.stdout.splitlines())
attributes = dict(attribute.split("=", 1) for attribute in fields["subject"].split(","))
name = attributes["CN"]
if name != "dev-internal.company.local":
    raise SystemExit("Unexpected certificate Common Name")
expiration = datetime.fromtimestamp(ssl.cert_time_to_seconds(fields["notAfter"]), timezone.utc)
print(f"Common Name: {name}")
print(f"Expiration: {expiration.date().isoformat()}")
print("Certificate verification successful")
