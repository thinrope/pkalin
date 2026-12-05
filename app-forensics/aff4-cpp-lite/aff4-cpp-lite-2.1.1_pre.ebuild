# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit autotools

MY_PV="${PV/_pre/-pre}"

DESCRIPTION="Lightweight C++/C AFF4 reader library"
HOMEPAGE="https://github.com/aff4/aff4-cpp-lite"
SRC_URI="https://github.com/aff4/${PN}/archive/refs/tags/v${MY_PV}.tar.gz -> ${P}.gh.tar.gz"
S="${WORKDIR}/${PN}-${MY_PV}"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="doc examples test"
RESTRICT="!test? ( test )"

RDEPEND="
	app-arch/lz4:=
	app-arch/snappy:=
	media-libs/raptor:2
	virtual/zlib:=
"
DEPEND="
	${RDEPEND}
	examples? ( dev-libs/openssl:= )
	test? (
		dev-util/cppunit
		dev-libs/openssl:=
	)
"
BDEPEND="
	virtual/pkgconfig
	doc? (
		app-text/doxygen
		dev-texlive/texlive-fontutils
	)
"

src_prepare() {
	default
	# Drop docs and examples from SUBDIRS so doxygen/openssl aren't required
	sed -i -e 's/\bdocs\b//g' -e 's/\bexamples\b//g' Makefile.am || die
	if ! use test; then
		sed -i -e 's/\btests\b//g' Makefile.am || die
	fi
	eautoreconf
}

src_configure() {
	econf $(use_enable test static)
}

src_test() {
		emake check
}

src_install() {
	default
	find "${ED}" \( -name '*.la' -o -name '*.a' \) -delete || die
}
