#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	libpng \
	rgbds  \
	sdl2

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

# Comment this out if you need an AUR package
#make-aur-package PACKAGENAME

# If the application needs to be manually built that has to be done down here
echo "Building SameBoy..."
echo "---------------------------------------------------------------"
git clone https://github.com/LIJI32/SameBoy.git ./SameBoy && (
	cd ./SameBoy

	git fetch --tags origin
	TAG=$(git tag --sort=-v:refname | grep -vi 'rc\|alpha\|beta\|libretro\|appstore' | head -1)
	git checkout "$TAG"
	echo "${TAG#v}" > ~/version

	make -j"$(nproc)" sdl CONF=release DATA_DIR=/usr/share/sameboy/ CC=gcc FREEDESKTOP=true

	mkdir -p \
		/usr/share/applications \
		/usr/share/pixmaps \
		/usr/share/sameboy

	cp -v ./build/bin/SDL/sameboy /usr/bin/
	chmod +x /usr/bin/sameboy

	set -- \
		./build/bin/SDL/*.bin           \
		./build/bin/SDL/LICENSE         \
		./build/bin/SDL/background.bmp  \
		./build/bin/SDL/registers.sym   \
		./build/bin/SDL/Shaders         \
		./build/bin/SDL/Palettes

	for i do
		cp -rv "$i" /usr/share/sameboy
	done

	cp -v ./FreeDesktop/sameboy.desktop /usr/share/applications/
	cp -v ./FreeDesktop/AppIcon/512x512.png /usr/share/pixmaps/sameboy.png
)

# if you also have to make nightly releases check for DEVEL_RELEASE = 1
#
# if [ "${DEVEL_RELEASE-}" = 1 ]; then
# 	nightly build steps
# else
# 	regular build steps
# fi
