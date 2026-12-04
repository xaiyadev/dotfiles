{
  lib,
  config,
  ...
}:
let
  inherit (lib.lists) elem;
  inherit (lib.modules) mkIf;
in
{
  config = mkIf (elem "blmedia" config.sylveon.users) {
    users.users.blmedia = {
      # my gpg key living on my Yubikey, acting like a ssh-key
      openssh.authorizedKeys.keys = [
        "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC3phcYMQRPDb95Bl/aDZmUpej/W7o2b5z/LZBwJMd39B3BweOOT7dv8atpVhbDjRe7eH/YEMSHSdHfSsS/9Hy1f/It0jBQmuTHXD5+UcxJw5H4U84+/Z6E24ZpFZhcBDWKxagXHn9iyhNFwp1YqOCyvgQXqULdK+yTvHbyOhMCqsgIcJ0h6G92kJOSFUW2qIHGQ5QQIqc93AjEL26YAf4VLi87fXHjngdTwj2cUcILpT6eEZBf4ssoGxIVlt65ditKUYkcSZK1inycrCFgqkk8uC9WKhRcy/po9aPsVcuv7BnuvWSUA3Wmetj8/hztcEGdYa+lH5bAxKtgxYK5USV10JUxW/A0vp9H0TwoMP8jzR/rqCOMoMsxkG7Qp0ir+8xpQa0Z5cds63IqwL97GsKF7ilUljZrZzqeEHsJO1YvjOJ5rJ1LsmIG8lRYKsiZotDwLBeNPwgP/wDAJoOvW8ue/B1wrwZg3XK91YwFnUMU7Ilf35/DbCuluxe3o3sahy8JRsy+cOKzhOEN6gDgAXStFVdKmuuZ//lt0h8ompNj2A3ryoYmMWuuf6zrsp2syCy/12cmweRGVugSW531LLtgYHzUZWRas/z1DJLUISD11KKcQRG5qpuF6eUW+MaainQK9vSkN23z2JqKgyxvsffe8ck6Ng6dR6FhXgpv1bLkFw== cardno:30_683_330"
      ];
    };
  };
}

