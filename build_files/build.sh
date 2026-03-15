#!/bin/bash

set -ouex pipefail

# add stubs for missing directories
mkdir -p /run/systemd/system

dnfinstall() {
  dnf5 \
    install \
    --assumeyes \
    --allowerasing \
    --no-docs \
    --best \
    --setopt=install_weak_deps=False \
    --no-allow-downgrade \
    "$@"
}

# network
dnfinstall \
  systemd-networkd \
  systemd-networkd-defaults \
  bluez

# clients
dnfinstall \
  freeipa-client \
  certbot \
  python3-certbot-dns-digitalocean

# services
dnfinstall \
  iperf3 \
  nginx \
  unbound-utils \
  unbound-anchor \

# filesystem
dnfinstall \
  btrfsmaintenance \
  erofs-utils \
  erofs-fuse \
  squashfs-tools \
  squashfuse \
  s3fs-fuse \
  rclone \
  git \
  gh

# virt
dnfinstall \
  libvirt \
  virt-install \
  libvirt-daemon-config-network \
  libvirt-daemon-kvm \
  qemu-kvm \
  qemu-kvm-core \
  guestfs-tools \
  virt-top \
  python3-libguestfs

# qol
dnfinstall \
  nano \
  nano-default-editor \
  moreutils \
  powerline \
  duf \
  lsd \
  bat \
  btop \
  tealdeer \
  tree \
  yq \
  du-dust \
  glibc-langpack-en \
  smartmontools \
  hddtemp \
  lm_sensors \
  netcat \
  socat \
  net-tools \
  lsof \
  pgcli \
  wget \
  toolbox

btdu="$(
  curl -s https://api.github.com/repos/CyberShadow/btdu/releases/latest \
  | grep browser_download_url \
  | grep "btdu-static-x86_64\"" \
  | sed -re 's/.*: "([^"]+)".*/\1/' \
)"

curl --location --output /usr/local/bin/btdu --url "$btdu"
chmod a+x /usr/local/bin/btdu

##############################################
#
# post-install
#
##############################################

# network
cat > /usr/lib/greenboot/check/required.d/01_repository_dns_check.sh << EOF
#!/usr/bin/bash

# ostree repo dns check for greenboot is disabled for testing.
# this may be re-enabled after figuring out how to switch from NM to networkd.

# why are we doing an arbitrary dns check during boot anyways

exit 0
EOF

cat > /usr/lib/tmpfiles.d/networkd-var.conf << EOF
d /var/lib/containers 0755 root root - -
d /var/lib/tpm2-tss 0755 root root - -
d /var/lib/tpm2-tss/system 0755 root root - -
EOF

ln -vfs /dev/null /etc/systemd/system/NetworkManager.service
ln -vfs /dev/null /etc/systemd/system/NetworkManager-wait-online.service
ln -vfs /dev/null /etc/systemd/system/NetworkManager-dispatcher.service

ln -vfs /usr/lib/systemd/system/systemd-networkd.service               /etc/systemd/system/multi-user.target.wants/systemd-networkd.service
ln -vfs /usr/lib/systemd/system/systemd-networkd.service               /etc/systemd/system/dbus-org.freedesktop.network1.service
ln -vfs /usr/lib/systemd/system/systemd-networkd.socket                /etc/systemd/system/sockets.target.wants/systemd-networkd.socket
ln -vfs /usr/lib/systemd/system/systemd-networkd-varlink.socket        /etc/systemd/system/sockets.target.wants/systemd-networkd-varlink.socket
ln -vfs /usr/lib/systemd/system/systemd-network-generator.service      /etc/systemd/system/sysinit.target.wants/systemd-network-generator.service
ln -vfs /usr/lib/systemd/system/systemd-networkd-wait-online.service   /etc/systemd/system/network-online.target.wants/systemd-networkd-wait-online.service

rm -vf \
  /etc/systemd/system/multi-user.target.wants/NetworkManager.service \
  /etc/systemd/system/network-online.target.wants/NetworkManager-wait-online.service

cat > /usr/lib/systemd/system-preset/01-network-override.preset << EOF
enable systemd-networkd.service
enable systemd-networkd-wait-online.service
enable systemd-networkd.socket
disable NetworkManager.service
disable NetworkManager-wait-online.service
disable NetworkManager-dispatcher.service
EOF

cat > /usr/lib/tmpfiles.d/bluez-var.conf << EOF
d /var/lib/bluetooth 0700 root root - -
d /var/lib/bluetooth/mesh 0755 root root - -
EOF

# clients
cat > /usr/lib/tmpfiles.d/freeipa-var.conf << EOF
d /var/lib/certmonger 0755 root root - -
d /var/lib/certmonger/cas 0700 root root - -
d /var/lib/certmonger/local 0700 root root - -
d /var/lib/certmonger/requests 0700 root root - -
d /var/lib/gssproxy 0755 root root - -
d /var/lib/gssproxy/clients 0700 root root - -
d /var/lib/gssproxy/rcache 0700 root root - -
d /var/lib/ipa-client 0755 root root - -
d /var/lib/ipa-client/pki 0755 root root - -
d /var/lib/ipa-client/sysrestore 0755 root root - -
d /var/lib/nfs 0755 root root - -
d /var/lib/nfs/rpc_pipefs 0555 root root - -
d /var/lib/nfs/statd 0700 root root - -
d /var/lib/nfs/statd/sm 0700 root root - -
d /var/lib/nfs/statd/sm.bak 0700 root root - -
d /var/lib/nfs/v4recovery 0755 root root - -
d /var/lib/samba 0755 root root - -
d /var/lib/samba/certs 0755 root root - -
d /var/lib/samba/lock 0755 root root - -
d /var/lib/samba/private 0700 root root - -
d /var/lib/samba/private/certs 0700 root root - -
d /var/lib/sss 0775 root root - -
d /var/lib/sss/db 0770 root root - -
d /var/lib/sss/deskprofile 0771 root root - -
d /var/lib/sss/gpo_cache 0770 sssd sssd - -
d /var/lib/sss/keytabs 0770 root root - -
d /var/lib/sss/mc 0775 root root - -
d /var/lib/sss/pipes 0775 root root - -
d /var/lib/sss/pipes/private 0770 root root - -
d /var/lib/sss/pubconf 0775 root root - -
d /var/lib/sss/pubconf/krb5.include.d 0775 root root - -
d /var/lib/sss/secrets 0770 root root - -
EOF

cat > /usr/lib/tmpfiles.d/certbot-var.conf << EOF
d /var/lib/letsencrypt 0755 root root - -
EOF

# services

ln -vfs /dev/null /etc/systemd/system/sshd-keygen@ecdsa.service
ln -vfs /dev/null /etc/systemd/system/sshd-keygen@rsa.service

cat > /usr/lib/tmpfiles.d/nginx-var.conf << EOF
d /var/lib/nginx 0770 nginx root - -
d /var/lib/nginx/tmp 0770 nginx root - -
EOF

sed -ri s/-/53/ /usr/lib/sysusers.d/unbound.conf
sed -ri s/unbound:x:[0-9]+:[0-9]+:/unbound:x:53:53:/ /etc/passwd*
sed -ri s/unbound:x:[0-9]+:/unbound:x:53:/ /etc/group*
chown -R 53:53 /etc/unbound

# virt
cat > /usr/lib/tmpfiles.d/libvirt-var.conf << EOF
d /var/lib/dhcpcd 0755 root dhcpcd - -
d /var/lib/dnsmasq 0755 root dnsmasq - -
d /var/lib/iscsi 0755 root root - -
d /var/lib/iscsi/ifaces 0755 root root - -
d /var/lib/iscsi/isns 0755 root root - -
d /var/lib/iscsi/nodes 0755 root root - -
d /var/lib/iscsi/send_targets 0755 root root - -
d /var/lib/iscsi/slp 0755 root root - -
d /var/lib/iscsi/static 0755 root root - -
d /var/lib/libvirt 0755 root root - -
d /var/lib/libvirt/boot 0711 root root - -
d /var/lib/libvirt/dnsmasq 0755 root root - -
d /var/lib/libvirt/filesystems 0711 root root - -
d /var/lib/libvirt/images 0711 root root - -
d /var/lib/libvirt/libxl 0700 root root - -
d /var/lib/libvirt/libxl/channel 0700 root root - -
d /var/lib/libvirt/libxl/channel/target 0700 root root - -
d /var/lib/libvirt/libxl/dump 0700 root root - -
d /var/lib/libvirt/libxl/save 0700 root root - -
d /var/lib/libvirt/lxc 0700 root root - -
d /var/lib/libvirt/network 0700 root root - -
d /var/lib/libvirt/qemu 0751 qemu qemu - -
d /var/lib/libvirt/qemu/checkpoint 0751 qemu qemu - -
d /var/lib/libvirt/qemu/dump 0751 qemu qemu - -
d /var/lib/libvirt/qemu/nvram 0751 qemu qemu - -
d /var/lib/libvirt/qemu/ram 0751 qemu qemu - -
d /var/lib/libvirt/qemu/save 0751 qemu qemu - -
d /var/lib/libvirt/qemu/snapshot 0751 qemu qemu - -
d /var/lib/libvirt/swtpm 0711 root root - -
d /var/lib/swtpm-localca 0750 root root - -
EOF

# qol
jq '.common.term_truecolor = true' /etc/xdg/powerline/config.json | sponge /etc/xdg/powerline/config.json
jq '.ext.shell.theme = "default_leftonly"' /etc/xdg/powerline/config.json | sponge /etc/xdg/powerline/config.json

jq '.groups.hostname.fg = "white"' /etc/xdg/powerline/colorschemes/shell/default.json | sponge /etc/xdg/powerline/colorschemes/shell/default.json
jq '.groups.hostname.bg = "darkestpurple"' /etc/xdg/powerline/colorschemes/shell/default.json | sponge /etc/xdg/powerline/colorschemes/shell/default.json

jq '.segment_data.hostname.args.only_if_ssh = false' /etc/xdg/powerline/themes/shell/__main__.json | sponge /etc/xdg/powerline/themes/shell/__main__.json

cat > /etc/xdg/powerline/themes/shell/default_leftonly.json << EOF
{"segments":{"above":[{"left":[{"function":"powerline.segments.common.net.hostname","priority":10},{"function":"powerline.segments.common.env.user","priority":30},{"function":"powerline.segments.common.env.virtualenv","priority":50},{"function":"powerline.segments.common.vcs.branch","priority":40},{"function":"powerline.segments.shell.cwd","priority":10},{"function":"powerline.segments.shell.jobnum","priority":20},{"function":"powerline.segments.shell.last_pipe_status","priority":10}]}],"left":[{"function":"powerline.segments.shell.cwd","priority":10,"args":{"dir_limit_depth":1,"ellipsis":null}}]}}
EOF
jq '.' /etc/xdg/powerline/themes/shell/default_leftonly.json | sponge /etc/xdg/powerline/themes/shell/default_leftonly.json

mkdir -p /etc/skel/.bashrc.d
cat > /etc/skel/.bashrc.d/powerline.sh << EOF
if [ -f /usr/share/powerline/bash/powerline.sh ]; then
  . /usr/share/powerline/bash/powerline.sh
fi
EOF

cat > /etc/skel/.bashrc.d/alias.sh << EOF
alias df="duf"
alias du="dust"
alias top="btop"
alias ls="lsd"
alias cat="bat -pp"
EOF

cat > /usr/lib/tmpfiles.d/smartmontools-var.conf << EOF
d /var/lib/smartmontools 0755 root root - -
EOF

# final
sed -ri 's/^VERSION=.*/VERSION="43 (iot-nbsp)"/' /usr/lib/os-release
sed -ri 's/^PRETTY_NAME=.*/PRETTY_NAME="Fedora Linux 43 (iot-nbsp)"/' /usr/lib/os-release
sed -ri 's/^VARIANT=.*/VARIANT="iot-nbsp"/' /usr/lib/os-release

rm -vrf /var/lib/dnf /var/roothome
