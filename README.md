# android_device_qcom_f220b

Device tree for building CWM PhilZ Touch Recovery for the F220B.

## Device

- Device: F220B
- Product: `cm_f220b`
- Board platform: `msm8909`
- Architecture: `arm`
- Recovery resolution: `240x320`
- Recovery variant: `philz`
- Recovery target: `recoveryimage`

## Notes

- Uses the known working F220B recovery kernel.
- Uses the F220B recovery fstab from `rootdir/etc/recovery.fstab`.
- Uses `font_7x16.h` for better fit on the small display.
- The tree is placed at `device/qcom/f220b` so `lunch cm_f220b-userdebug` can find it.

## Build

From the Android source root:

```bash
export RECOVERY_VARIANT=philz
export USE_CCACHE=1
export CCACHE_DIR=$PWD/.ccache
prebuilts/misc/linux-x86/ccache/ccache -M 5G

export ANDROID_JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
export PATH=$PWD/prebuilts/python/linux-x86/2.7.5/bin:$JAVA_HOME/bin:$PATH

source build/envsetup.sh
lunch cm_f220b-userdebug

export PATH=/tmp/java7shim:$PATH
make BUILD_HOST_64bit=1 BISON=bison -j12 recoveryimage
```

Output:

```text
out/target/product/f220b/recovery.img
```

If a modern host `bison` build stops with `parser.hpp: No such file or directory`,
copy the generated header in `out/` and rerun the same make command:

```bash
cp out/target/product/f220b/obj/STATIC_LIBRARIES/libedify_intermediates/parser.h \
   out/target/product/f220b/obj/STATIC_LIBRARIES/libedify_intermediates/parser.hpp

make BUILD_HOST_64bit=1 BISON=bison -j12 recoveryimage
```

## Recovery Source

PhilZ recovery source is expected at:

```text
bootable/recovery-philz
```

Use the `cm-11.0` branch from:

```text
https://github.com/PhilZ-cwm6/philz_touch_cwm6
```
