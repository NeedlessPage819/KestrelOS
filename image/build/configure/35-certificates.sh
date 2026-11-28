# Trusted certificates where other Linux systems keep them (DECISIONS.md D38).
#
# Fedora keeps the list of trusted certificates in /etc/pki/ca-trust/extracted. Apps that bring
# their own Python or OpenSSL (Nuitka, PyInstaller, AppImages built on Ubuntu) look only where
# their build system had it, mostly /usr/lib/ssl (Ubuntu, Debian), and found nothing: every
# HTTPS connection failed with CERTIFICATE_VERIFY_FAILED. These links point at Fedora's list
# itself, so they stay current when it changes (update-ca-trust, your own certificates).
source /tmp/build/lib.sh

pem=/etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem
hashdir=/etc/pki/ca-trust/extracted/pem/directory-hash
[[ -s $pem && -d $hashdir ]] || die "Fedora's certificate list not found"

# Ubuntu and Debian builds of OpenSSL: cert.pem (one file) and certs/ (one file per certificate).
install -d /usr/lib/ssl
ln -sfn "$pem" /usr/lib/ssl/cert.pem
ln -sfn "$hashdir" /usr/lib/ssl/certs
# openSUSE builds.
ln -sfn "$pem" /etc/ssl/ca-bundle.pem
# Ubuntu, Debian, Arch: one file per certificate in /etc/ssl/certs. Fedora keeps three bundle
# links there; the hashed files come from its directory-hash (rebuilt by update-ca-trust).
# Already there: /etc/ssl/cert.pem, /etc/ssl/certs/ca-certificates.crt and ca-bundle.crt.
for f in /etc/ssl/cert.pem /etc/ssl/certs/ca-certificates.crt /usr/lib/ssl/cert.pem /etc/ssl/ca-bundle.pem; do
    [[ -s $f ]] || die "certificate link $f broken"
done
[[ -n $(find -L /usr/lib/ssl/certs -name '*.0' -print -quit) ]] || die "/usr/lib/ssl/certs has no certificates"
