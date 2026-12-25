#!/bin/sh -e
# runs in alpine:edge
# new builds from new/apk-<arch>-<pkg>/ + the rest from whats live -> site/
url=https://nicolpine.github.io/cosmic-edge

apk add -q abuild curl
key=~/.abuild/cosmic-edge-nicolpine.rsa
mkdir -p ~/.abuild
echo "$SIGNING_KEY" > $key
openssl rsa -in $key -pubout -out $key.pub
cp $key.pub /etc/apk/keys/
echo "PACKAGER_PRIVKEY=$key" > ~/.abuild/abuild.conf

rm -rf site
for arch in x86_64 aarch64; do
	mkdir -p site/$arch
	cp new/apk-$arch-*/*.apk site/$arch/ || true

	code=$(curl -s -o /tmp/idx.tar.gz -w '%{http_code}' $url/$arch/APKINDEX.tar.gz)
	if [ $code = 200 ]; then
		tar xzOf /tmp/idx.tar.gz APKINDEX | awk -F: '/^P:/{p=$2} /^V:/{v=$2} /^o:/{print p, v, $2}' |
		while read name ver origin; do
			[ -d new/apk-$arch-$origin ] && continue
			[ -d packages/$origin ] || continue
			curl -sfo site/$arch/$name-$ver.apk $url/$arch/$name-$ver.apk
		done
	elif [ $code != 404 ]; then
		echo "cant get $arch index: $code"
		exit 1
	fi

	cd site/$arch
	apk index -q --rewrite-arch $arch -o APKINDEX.tar.gz *.apk
	abuild-sign -q APKINDEX.tar.gz
	cd ../..
done

cp $key.pub site/
echo '<meta http-equiv="refresh" content="0; url=https://github.com/nicolpine/cosmic-edge">' > site/index.html
