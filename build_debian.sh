chezmoi_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

SUPPORTED="amd64, arm64, armel, armhf, i386, loong64, ppc64el, riscv64, s390x"

if [ -z "$chezmoi_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <chezmoi_version> <build_version> [architecture]"
    echo "Example: $0 2.75.0 1 arm64"
    echo "Example: $0 2.75.0 1 all    # Build for all architectures"
    echo "Supported architectures: $SUPPORTED, all"
    exit 1
fi

# Debian architecture -> upstream's .deb asset name. Upstream spells ppc64el
# as ppc64le in the file name (the package inside says ppc64el).
get_chezmoi_release() {
    local arch=$1
    case "$arch" in
        "amd64"|"arm64"|"armel"|"armhf"|"i386"|"loong64"|"riscv64"|"s390x")
            echo "chezmoi_${chezmoi_VERSION}_linux_${arch}"
            ;;
        "ppc64el")
            echo "chezmoi_${chezmoi_VERSION}_linux_ppc64le"
            ;;
        *)
            echo ""
            ;;
    esac
}

# Runtime libraries of upstream's binaries, measured per arch: only amd64 is
# built with cgo (dynamically linked, glibc 2.34, so every suite); every other
# arch is a static Go binary with no dependencies, and gets no Depends line.
get_chezmoi_depends() {
    case "$1" in
        "amd64") echo "libc6 (>= 2.34)" ;;
        *)       echo "" ;;
    esac
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local chezmoi_release

    chezmoi_release=$(get_chezmoi_release "$build_arch")
    if [ -z "$chezmoi_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: $SUPPORTED"
        return 1
    fi

    echo "Building for architecture: $build_arch using $chezmoi_release"

    # Clean up any previous builds for this architecture
    rm -rf "$chezmoi_release" || true
    rm -f "${chezmoi_release}.deb" || true

    # Download upstream's .deb for this architecture
    if ! wget -q "https://github.com/twpayne/chezmoi/releases/download/v${chezmoi_VERSION}/${chezmoi_release}.deb"; then
        echo "❌ Failed to download chezmoi .deb for $build_arch"
        return 1
    fi

    # Unpack only the payload; the control data is replaced by ours
    if ! dpkg-deb -x "${chezmoi_release}.deb" "$chezmoi_release"; then
        echo "❌ Failed to extract chezmoi .deb for $build_arch"
        return 1
    fi

    rm -f "${chezmoi_release}.deb"

    for f in usr/bin/chezmoi \
             usr/share/bash-completion/completions/chezmoi \
             usr/share/zsh/vendor-completions/_chezmoi \
             usr/share/fish/vendor_completions.d/chezmoi.fish; do
        if [ ! -f "$chezmoi_release/$f" ]; then
            echo "❌ Unexpected package layout: $chezmoi_release/$f not found"
            return 1
        fi
    done

    # One package for every suite: upstream ships one binary per architecture,
    # so only the old ~<suite> version suffix ever differed. The fixed ~griffo
    # keeps it below the distro's own build of the same version.
    FULL_VERSION="$chezmoi_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "chezmoi-$build_arch" \
        --build-arg chezmoi_VERSION="$chezmoi_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg CHEZMOI_RELEASE="$chezmoi_release" \
        --build-arg CHEZMOI_DEPENDS="$(get_chezmoi_depends "$build_arch")"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "chezmoi-$build_arch")"
    if ! docker cp "$id:/chezmoi_$FULL_VERSION.deb" - > "./chezmoi_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./chezmoi_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$chezmoi_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building chezmoi $chezmoi_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # Every Linux arch upstream publishes a .deb for that the mirror carries
    # (upstream's mips64/mips64le have no suite here).
    ARCHITECTURES=("amd64" "arm64" "armel" "armhf" "i386" "loong64" "ppc64el" "riscv64" "s390x")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la chezmoi_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi
