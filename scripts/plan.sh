#!/bin/bash
# build matrix = everything whose current version isnt published yet
url=https://nicolpine.github.io/cosmic-edge
cd "$(dirname "$0")/.."

for arch in x86_64 aarch64; do
	curl -s $url/$arch/APKINDEX.tar.gz | tar xzO APKINDEX > /tmp/$arch.idx 2>/dev/null
done

for pkg in $(ls packages); do
	ver=$(. packages/$pkg/APKBUILD; echo $pkgver-r$pkgrel)
	for arch in x86_64 aarch64; do
		grep -A1 -x "P:$pkg" /tmp/$arch.idx | grep -qx "V:$ver" && continue
		echo "{\"pkg\":\"$pkg\",\"arch\":\"$arch\"}"
	done
done | jq -sc '{include: .}'
