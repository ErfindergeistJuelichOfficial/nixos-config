{ ... }:
let
  dataDir = "/data";
in
{
  # Second SSD (Intenso 120 GB) for large model files.
  fileSystems.${dataDir} = {
    device = "/dev/disk/by-uuid/2561817c-4e7d-4140-9693-92acda04f173";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  # ollama uses DynamicUser, so its state lives in /var/lib/private/ollama.
  fileSystems."/var/lib/private/ollama" = {
    device = "${dataDir}/ollama";
    fsType = "none";
    options = [ "bind" "nofail" ];
    depends = [ dataDir ];
  };

  systemd.services.ollama.unitConfig.RequiresMountsFor = "/var/lib/private/ollama";

  # Rootful podman images (ComfyUI image ~25 GB) live on the data SSD to keep / free
  # for nix store updates (CUDA). podman-comfyui already has RequiresMountsFor /data/comfyui.
  virtualisation.containers.storage.rootful.settings.storage.graphroot = "${dataDir}/containers/storage";
}
