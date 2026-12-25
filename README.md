# cosmic-edge

cosmic from git master for alpine edge (x86_64, aarch64), rebuilt nightly.

```sh
wget -O /etc/apk/keys/cosmic-edge-nicolpine.rsa.pub https://nicolpine.github.io/cosmic-edge/cosmic-edge-nicolpine.rsa.pub
echo https://nicolpine.github.io/cosmic-edge >> /etc/apk/repositories
apk update && apk upgrade
```
