Name:           kill-switch
Version:        0.1.0
Release:        1%{?dist}
Summary:        nftables network kill switch for TUN-mode VPN and proxy clients
License:        MIT
URL:            https://github.com/comargo/kill-switch
Source0:        %{name}-%{version}.tar.gz
BuildArch:      noarch

BuildRequires:  make
BuildRequires:  systemd-rpm-macros
Requires:       bash
Requires:       nftables
Requires:       iproute
Requires:       systemd
Recommends:     wireguard-tools

%description
Drops all outgoing traffic unless it goes through the VPN/proxy tunnel, belongs
to the VPN client itself, or is addressed to a local destination: configured
networks, directly connected subnets and VPN server endpoints. WireGuard peer
endpoints are allowed automatically.

%prep
%autosetup

%build

%install
%make_install PREFIX=%{_prefix} UNITDIR=%{_unitdir} DOCDIR=%{_docdir}/%{name}

%check
make check

%post
%systemd_post kill-switch.service
if [ $1 -eq 1 ]; then
    echo "kill-switch is installed but not enabled. Review /etc/kill-switch/kill-switch.conf, then:"
    echo "  sudo kill-switch check && sudo systemctl enable --now kill-switch"
fi

%preun
%systemd_preun kill-switch.service kill-switch-watch.service

%postun
%systemd_postun_with_restart kill-switch.service kill-switch-watch.service

%files
%license LICENSE
%doc %{_docdir}/%{name}/README.md
%{_bindir}/kill-switch
%dir %{_sysconfdir}/kill-switch
%config(noreplace) %{_sysconfdir}/kill-switch/kill-switch.conf
%{_unitdir}/kill-switch.service
%{_unitdir}/kill-switch-watch.service

%changelog
* Sat Dec 19 2026 comargo <comargo@gmail.com> - 0.1.0-1
- Initial package
