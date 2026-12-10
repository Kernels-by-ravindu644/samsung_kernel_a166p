# Samsung Galaxy A16 5G Kernel

A custom kernel for the Samsung Galaxy A16 5G (SM-A166P), built from Samsung's own kernel source, with KernelSU, SuSFS, Droidspaces, USB Arsenal, Baseband Guard, NTsync, BBRv3 and CAKE.

## Features

* Upstream source: Samsung OSRC (version 5.15.189, from A166PXXS9DZG1)
* KernelSU (BakaSU): main (dca70aef)
* SuSFS: v2.4.0
* Droidspaces, LXC and Docker support
* USB Arsenal support
* Baseband Guard support
* NTsync support
* BBRv3 TCP congestion control
* CAKE queue discipline
* Single boot image compilation
* Stable ABI: checked against the stock A166PXXU4BYE6 kernel

## Links

* [KernelSU (BakaSU) manager](https://t.me/BakaSU_Grp/4)
* [Droidspaces](https://github.com/ravindu644/Droidspaces-OSS)
* [USB Arsenal](https://github.com/ravindu644/USB-Arsenal)
* [Baseband Guard](https://github.com/vc-teahouse/Baseband-guard)

## Requirements

* Samsung Galaxy A16 5G (SM-A166P, MediaTek Dimensity 6100+) with an unlocked bootloader
* Built for A166PXXU4BYE6; it should also run on older firmware, as long as its KMI (android13-8) stays the same

## Installation

1. Download the latest `.tar.zip` from the releases section.
2. Extract it to get the `.tar` archive.
3. Boot the phone into Download Mode.
4. Flash the `.tar` archive in Odin's AP slot.

## Notes

* Stock vendor images: the kernel runs on the phone's own `vendor_boot` and `vendor_dlkm`. If those partitions were modified, restore the stock images first.
