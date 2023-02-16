# Maintainer: Joachim Klahr <klarre@unix-like.se>
# Contributor: Joachim Klahr <klarre@unix-like.se>

pkgname=ntix
_pkgname=ntix
pkgver=0.1.0
pkgrel=1
pkgdesc="A note-taking application git synchronization support."
arch=('i686' 'x86_64')
url="https://git.sr.ht/~klahr/ntix"
license=('GPL2')
groups=()
depends=(tree)
makedepends=()
checkdepends=()
optdepends=(bash-completion)
provides=(ntix)
conflicts=()
replaces=()
backup=()
options=()
source=("git+$url")
noextract=()
md5sums=('SKIP')
validpgpkeys=()

package() {
	cd "${_pkgname}"
	rm -rf "${pkgdir}/opt/${pkgname}/ntix"
	mkdir -p "${pkgdir}/opt/${pkgname}/ntix"
	install -Dm644 man/ntix.1 "${pkgdir}/usr/local/man/man1/ntix.1"
	install -Dm755 completions/* -t "${pkgdir}/opt/${pkgname}/completions"
	install -Dm644 LICENSE "${pkgdir}/usr/share/licenses/${pkgname}/LICENSE"
	install -Dm644 README.md "${pkgdir}/usr/share/doc/${pkgname}/README.md"
	install -Dm755 src/ntix.sh "${pkgdir}"/usr/bin/ntix
}
