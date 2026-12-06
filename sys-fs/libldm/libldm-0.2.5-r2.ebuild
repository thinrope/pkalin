# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit autotools

DESCRIPTION="Tool for managing windows's LDM partitions"
HOMEPAGE="https://github.com/mdbooth/libldm"
SRC_URI="https://github.com/mdbooth/${PN}/archive/${P}.tar.gz"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="mirror"
DEPEND="
	virtual/zlib:=
	dev-libs/glib:2
	dev-libs/json-glib
	dev-util/gtk-doc
	sys-apps/util-linux
	sys-fs/lvm2"

PATCHES=(
	"${FILESDIR}/${P}_f0321d8.patch"
)

src_prepare() {
	default
	# Remove problematic LDFLAGS declaration
	sed -i -e 's/ -Werror//g' src/Makefile.am || die
	eautoreconf
	eapply_user
}

src_unpack() {
	unpack ${A}
	mv "libldm-${P}" "${P}"
}

src_install() {
	default
	find "${ED}" -name '*.la' -delete
}
