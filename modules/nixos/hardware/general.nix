{ ... }:

{
  hardware = {
    enableRedistributableFirmware = true;
    enableAllFirmware = true;
    sensor.iio.enable = true;
  };

  boot.kernelParams = [
    "usbcore.autosuspend=-1"
    "amd_iommu=on"
    "iommu=pt"
  ];
}
