# Copyright 2019-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11..15} )

inherit python-single-r1 shell-completion

DESCRIPTION="Google Cloud CLI"
HOMEPAGE="https://cloud.google.com/cli/"
SRC_URI="
	amd64? ( https://storage.googleapis.com/cloud-sdk-release/${P}-linux-x86_64.tar.gz )
	arm64? ( https://storage.googleapis.com/cloud-sdk-release/${P}-linux-arm.tar.gz )
	x86? ( https://storage.googleapis.com/cloud-sdk-release/${P}-linux-x86.tar.gz )
"

S="${WORKDIR}/google-cloud-sdk"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~x86"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RDEPEND="${PYTHON_DEPS}
	app-misc/ca-certificates
	"
QA_PREBUILT="opt/${PN}/bin/gcloud-crc32c"

src_prepare() {
	default

	# Rewrite #!/usr/bin/env python shebangs in internal .py scripts
	python_fix_shebang -q lib/

	# Remove obvious python2 code
	find -type d -name "python2" -prune -exec rm -rf "{}" \;

	# Remove bundled python and other unneeded code
	rm -rf "deb/" "rpm/" "install.bat" || die
	rm -rf "platform/bundledpythonunix" || die
	rm -rf "platform/bq/third_party/gflags" || die
	rm -rf "platform/ext-runtime/nodejs/test" || die
	rm -rf "platform/gsutil/third_party/crcmod_osx" || die
	rm \
		"platform/gsutil/gslib/vendored/boto/tests/db/test_lists.py" \
		"platform/gsutil/gslib/vendored/boto/tests/db/test_query.py" \
		"platform/gsutil/gslib/vendored/boto/tests/fps/test.py" \
		"platform/gsutil/third_party/apitools/ez_setup.py" || die
	rm \
		"lib/third_party/yaml/constructor.py" \
		"lib/third_party/yaml/reader.py" \
		"lib/third_party/yaml/scanner.py" \
		"lib/third_party/yaml/resolver.py" || die
	rm -rf "lib/third_party/fancy_urllib" || die

	# Silence Python 3.12+ SyntaxWarning ("is" with 'str' literal)
	sed -i -e "s/ is '/ == '/g" -e 's/ is "/ == "/g' \
		platform/gsutil/gslib/vendored/boto/boto/iam/connection.py || die

	# Update .install for completely removed components
	local manifest comp file has_existing
	for manifest in .install/*.manifest; do
		[[ -e "${manifest}" ]] || continue
		comp="${manifest%.manifest}"
		has_existing=0
		while IFS= read -r file; do
			if [[ -n "${file}" && -e "${file}" ]]; then
				has_existing=1
				break
			fi
		done < "${manifest}"

		if [[ ${has_existing} -eq 0 ]]; then
			rm -f "${comp}.manifest" "${comp}.snapshot.json" || die
		fi
	done
}

src_install() {
	local install_dir="/opt/${PN}"

	insinto "${install_dir}"
	doins -r .
	fperms -R +x "${install_dir}/bin"

	# Create symlinks in /usr/bin for the main CLI tools
	local tool
	for tool in gcloud gsutil bq git-credential-gcloud.sh docker-credential-gcloud; do
		dosym -r "${install_dir}/bin/${tool}" "/usr/bin/${tool}"
	done

	# Install shell completions (bash needs extra step)
	newbashcomp completion.bash.inc gcloud
	bashcomp_alias gcloud bq gsutil
	newzshcomp completion.zsh.inc _gcloud

	# Use system's CA certificate bundle
	local pem
	for pem in \
		lib/third_party/certifi/cacert.pem \
		platform/gsutil/third_party/certifi/certifi/cacert.pem \
		platform/gsutil/third_party/httplib2/python3/httplib2/cacerts.txt
	do
		if [[ -e "${ED}${install_dir}/${pem}" ]]; then
			rm -f "${ED}${install_dir}/${pem}" || die
			dosym -r "/etc/ssl/certs/ca-certificates.crt" "${install_dir}/${pem}"
		fi
	done

	# pre-optimize the python code
	python_optimize "${ED}${install_dir}"
}

src_test() {
		local tool
		einfo "=== Minimal version tests begin ==="
		for tool in gcloud gsutil bq; do
			einfo "= Checking the version of ${tool}:"
			CLOUDSDK_CONFIG="${T}/gcloud-config" ./bin/${tool} version || die "${tool} version test failed"
		done
		einfo "=== Minimal version tests end ==="
}
