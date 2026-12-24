{
  terraform.required_providers.tailscale = {
    source = "tailscale/tailscale";
  };

  provider.tailscale = {
    tailnet = "-";
  };

  resource.tailscale_acl.policy = {
    acl = builtins.toJSON {
      hosts = {
        yorha2b = "100.125.181.10";
      };

      tagOwners = {
        "tag:ci" = [ "autogroup:admin" ];
        "tag:server" = [ "autogroup:admin" ];
      };

      grants = [
        {
          src = [ "autogroup:member" ];
          dst = [ "autogroup:self" ];
          ip = [ "*" ];
        }
        {
          src = [ "autogroup:member" ];
          dst = [ "tag:server" ];
          ip = [ "*" ];
        }
        {
          src = [ "autogroup:shared" ];
          dst = [ "yorha2b" ];
          ip = [
            "tcp:8096"
            "tcp:5055"
          ];
        }
        {
          src = [ "tag:ci" ];
          dst = [ "tag:server" ];
          ip = [ "tcp:22" ];
        }
      ];

      tests = [
        {
          src = "tag:ci";
          accept = [ "tag:server:22" ];
          deny = [
            "tag:server:443"
            "yorha2b:22"
          ];
        }
      ];
    };
  };
}
