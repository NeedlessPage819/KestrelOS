# HTTPS check for apps that bring their own Python and OpenSSL (DECISIONS.md D38): built with
# Nuitka on Ubuntu, it looks for certificates where Ubuntu keeps them.
import ssl
import sys
import urllib.request

print("OpenSSL looks in:", ssl.get_default_verify_paths())
try:
    with urllib.request.urlopen("https://github.com", timeout=20) as r:
        print("HTTPS-OK", r.status)
except Exception as e:  # noqa: BLE001 - report whatever went wrong
    print("HTTPS-FAILED", type(e).__name__, e)
    sys.exit(1)
