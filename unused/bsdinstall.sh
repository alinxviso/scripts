gpart add -t freebsd-zfs -a 4k -l freebsd-root ada0
#geli init -b AEX-XTS -l 256 -s 4096 /dev/ada0p2
#geli attach /dev/ada0p2
geli init -b -e AES-XTS -l 256 -s 4096 /dev/gpt/freebsd-root
geli attach /dev/gpt/freebsd-root

zpool create -f -o ashift=12 -o compatibility=grub2 -o autotrim=on -o altroot=/mnt -O mountpoint=none -O compression=lz4 -O atime=off -o xattr=sa zroot /dev/gpt/freebsd-root.eli

zfs create -o mountpoint=none zroot/ROOT
zfs create -o mountpoint=/ -o canmount=noauto zroot/ROOT/default
zfs mount zroot/ROOT/default

zfs create -o mountpoint=/tmp -o exec=on -o setuid=off zroot/tmp
zfs create -o mountpoint=/usr -o canmount=off zroot/usr
zfs create -o mountpoint=/home zroot/home
zfs create -o setuid=off zroot/usr/ports
zfs create zroot/usr/src
zfs create -o mountpoint=/var -o canmount=off zroot/var
zfs create -o exec=off -o setuid=off zroot/var/audiit
zfs create -o exec=off -o setuid=off zroot/var/crash
zfs create -o exec=off -o setuid=off zroot/var/log
zfs create -o atime=on zroot/var/mail
zfs create -o setuid=off zroot/var/tmp

chmod 1777 /mnt/tmp /mnt/var/tmp
zpool set bootfs=zroot/ROOT/default zroot

#echo 'geom_eli_load="YES"
#zfs_load+"YES"
#vfs.root.mountfrom="zfs:zroot/ROOT/default"' >> /mnt/boot/loader.conf

