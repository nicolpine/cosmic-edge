#!/bin/bash
# bump packages to latest master, runs in alpine
# REBUILD="pkg pkg" or REBUILD=all to bump pkgrel anyway
set -e
cd "$(dirname "$0")/.."

[ $# -gt 0 ] || set -- $(ls packages)

for pkg in "$@"; do
(
	cd packages/$pkg
	. ./APKBUILD

	commit=$(git ls-remote https://github.com/$_repo refs/heads/$_branch | cut -f1)
	[ -n "$commit" ]

	if [ "$commit" = "$_commit" ]; then
		case " $REBUILD " in *" $pkg "*|*" all "*) ;; *) exit 0 ;; esac
		sed -i "s/^pkgrel=.*/pkgrel=$((pkgrel + 1))/" APKBUILD
		echo "$pkg: rebuild"
		exit 0
	fi

	tag=$(git ls-remote --tags --refs https://github.com/$_repo 'epoch-*' | sed 's|.*/epoch-||; s/-/~/' | sort -V | tail -1)
	ver=$(echo ${tag:-0} | sed -E 's/~(alpha|beta|rc)\.?/_\1/')_git$(date -u +%Y%m%d)
	rel=0
	[ "$ver" != "$pkgver" ] || rel=$((pkgrel + 1))

	sed -i -e "s/^pkgver=.*/pkgver=$ver/" -e "s/^pkgrel=.*/pkgrel=$rel/" -e "s/^_commit=.*/_commit=$commit/" APKBUILD
	abuild -F checksum
	echo "$pkg: $pkgver-r$pkgrel -> $ver-r$rel"
)
done
