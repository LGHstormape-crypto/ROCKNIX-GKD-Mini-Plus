# GameKiddy GKD Mini Plus boot script for the vendor U-Boot 2017.09 (distro boot).
# Its fdtcontroladdr equals fdt_addr_r, so the kernel DT is loaded at 0x0b000000 instead.
setenv gkdp "mmc ${devnum}:${distro_bootpart}"
fatload ${gkdp} ${kernel_addr_r} KERNEL
fatload ${gkdp} 0x0b000000 device_trees/rk3566-gkd-mini-plus.dtb
setenv bootargs 'boot=LABEL=ROCKNIX disk=LABEL=STORAGE quiet console=ttyS2,1500000 console=tty0 systemd.debug_shell=ttyS2'
booti ${kernel_addr_r} - 0x0b000000
