# AnyKernel3 script for ACK 6.18 on the POCO F4 (munch)
# Written in the dumpcode404 AK3 core style (block= style variables,
# dump_boot/write_boot), flashing flow mirrors the Celestine zip:
# Image -> boot, dtb + cmdline cleanup -> vendor_boot, dtbo.img -> dtbo.

properties() { '
kernel.string=E404R 6.18 for POCO F4 (munch)
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
'; }

devicecheck() {
  local device devicename match product testname vendordevice vendorproduct;
  device=$(getprop ro.product.device 2>/dev/null);
  product=$(getprop ro.build.product 2>/dev/null);
  vendordevice=$(getprop ro.product.vendor.device 2>/dev/null);
  vendorproduct=$(getprop ro.vendor.product.device 2>/dev/null);
  for testname in $(grep 'devicename' anykernel.sh | cut -d= -f2-); do
    for devicename in $device $product $vendordevice $vendorproduct; do
      if [[ "$devicename" == *"$testname"* ]] || [[ "$devicename2" == *"$testname"* ]]; then
        match=1
        break
      fi
    done
  done
  if [[ ! "$match" ]]; then
    abort " " " Unsupported device. Aborting...";
  fi
}

devicename=munch
devicename2=munchin
is_slot_device=1
block=/dev/block/bootdevice/by-name/boot
ramdisk_compression=auto
patch_vbmeta_flag=auto

. tools/ak3-core.sh;

mv Image $home/Image
mv dtb $home/dtb
mv dtbo.img $home/dtbo.img

ui_print " E404R 6.18 for POCO F4 (munch) "

dump_boot;
write_boot;

block=/dev/block/bootdevice/by-name/vendor_boot;
reset_ak;
dump_boot;
# the command line of the stock kernel has a bounce buffer of 4 MiB only
patch_cmdline "swiotlb=2048" "";
patch_cmdline "panic=5" "panic=5";
# debug switches of older zips of this kernel
patch_cmdline "nmi_watchdog=panic" "";
patch_cmdline "sysctl.kernel.softlockup_panic=1" "";
patch_cmdline "ignore_loglevel" "";
patch_cmdline "log_buf_len=16M" "";
write_boot;

flash_generic dtbo;

ui_print " Install Complete "
