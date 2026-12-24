{
  imports = [
    ./tailscale.nix
  ];

  terraform.backend.local.path = "terraform.tfstate";
}
