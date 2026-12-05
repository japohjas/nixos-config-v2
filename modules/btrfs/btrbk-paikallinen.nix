{ pkgs, ... }:

{
  services.btrbk.instances."paikalliset-snapshotit" = {
    onCalendar = "daily";
    settings = {
      timestamp_format = "long";
      snapshot_preserve_min = "2d";
      snapshot_preserve = "7d 12w";
      volume."/btr_pool" = {
        subvolume = "@home";
        snapshot_dir = "@snapshots";
      };
    };
  };

  systemd.services."btrbk-paikalliset-snapshotit".serviceConfig = {
    AmbientCapabilities = [ "CAP_DAC_READ_SEARCH" ];
  };

  environment.systemPackages = [ pkgs.btrbk ];
}
