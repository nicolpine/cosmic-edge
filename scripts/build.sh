#!/bin/sh -e
# runs in alpine:edge
# podman run --rm -v "$PWD:/work" -w /work alpine:edge scripts/build.sh cosmic-comp

apk upgrade -q
apk add -q alpine-sdk
git config --global --add safe.directory '*'

# no key = throwaway one for local builds
[ -n "$SIGNING_KEY" ] || SIGNING_KEY=$(openssl genrsa 2048)
key=~/.abuild/cosmic-edge-nicolpine.rsa
mkdir -p ~/.abuild
echo "$SIGNING_KEY" > $key
openssl rsa -in $key -pubout -out $key.pub
cp $key.pub /etc/apk/keys/
echo "PACKAGER_PRIVKEY=$key" > ~/.abuild/abuild.conf

rm -rf out
cd packages/$1
REPODEST=/work/out abuild -F -r -c
