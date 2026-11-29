Name:           lyrics-term
Version:        3.1.17
Release:        1%{?dist}
Summary:        Terminal synced lyrics for MPRIS players and the Windows media session
License:        MIT
URL:            https://github.com/vitalikr2x3/lyrics-term
Source0:        %{url}/archive/refs/tags/v%{version}.tar.gz
# ckdl is a build dependency (KDL config parser). Shipped as a source so the build needs no network
Source1:        https://github.com/tjol/ckdl/archive/refs/heads/main.tar.gz

BuildRequires:  gcc-c++
BuildRequires:  meson
BuildRequires:  ninja-build
BuildRequires:  pkgconf-pkg-config
BuildRequires:  libcurl-devel
BuildRequires:  freetype-devel
BuildRequires:  json-devel
BuildRequires:  dbus-devel
BuildRequires:  tar

Requires:       dbus-libs
Requires:       libcurl
Requires:       freetype
Recommends:     kitty

%description
lyrics-term shows the synced lyrics of the song that is playing in the terminal:
a block font in any terminal, or a true-font image in kitty. It follows any MPRIS
player on Linux (Spotify, mpv, VLC, browsers) and the media session on Windows.

%prep
%autosetup -n lyrics-term-%{version}
tar -xzf %{SOURCE1}
mkdir -p subprojects
mv ckdl-main subprojects/ckdl
cp subprojects/packagefiles/ckdl/meson.build subprojects/ckdl/meson.build

%build
%meson -Dspicy=false
%meson_build

%install
%meson_install

%files
%license LICENSE
%doc README.md LICENSE
%{_bindir}/lyrics-term
%{_mandir}/man1/lyrics-term.1*

%changelog
* Sun Nov 22 2026 vitalikr2x3 <vitalikr2x3@users.noreply.github.com> - 3.1.17-1
- Release 3.1.17 (see CHANGELOG.md)
