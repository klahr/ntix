# Maintainer: Joachim Klahr <klarre@unix-like.se>

pkgname='ntix'
pkgver=0.1.0
pkgrel=1
pkgdesc="This hierarchical note-talking application syncs with Git for version control. The user-friendly command-line interface makes organizing notes easy."
arch=('any')
url="https://git.sr.ht/~klahr/ntix"
license=('GPL2')
groups=()
depends=()
makedepends=()
checkdepends=()
optdepends=('tree'
            'bash-completion')
provides=()
conflicts=()
replaces=()
backup=()
options=()
source=("git+$url")
noextract=()
md5sums=('SKIP')
validpgpkeys=()

package() {
	cd "${pkgname}"
	rm -rf "${pkgdir}/opt/${pkgname}/ntix"
	mkdir -p "${pkgdir}/opt/${pkgname}/ntix"
	install -Dm644 man/ntix.1 "${pkgdir}/usr/local/man/man1/ntix.1"
	install -Dm755 completions/ntix.bash "${pkgdir}/usr/share/bash-completion/completions/ntix"
	install -Dm644 LICENSE "${pkgdir}/usr/share/licenses/${pkgname}/LICENSE"
	install -Dm644 README.md "${pkgdir}/usr/share/doc/${pkgname}/README.md"
	install -Dm755 src/ntix.sh "${pkgdir}"/usr/bin/ntix
}
