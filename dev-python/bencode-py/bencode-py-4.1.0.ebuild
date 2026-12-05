# Copyright 2022-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{11..15} )

inherit distutils-r1 pypi

DESCRIPTION="Simple bencode parser for python"
HOMEPAGE="https://pypi.org/project/bencode.py/"
LICENSE="BitTorrent-1.1"
SLOT="0"
KEYWORDS="~amd64 ~x86"

BDEPEND="
	dev-python/setuptools[${PYTHON_USEDEP}]
	dev-python/wheel[${PYTHON_USEDEP}]
	"

PATCHES=(
	"${FILESDIR}/${P}_toml.patch"
)

EPYTEST_PLUGINS=pytest
