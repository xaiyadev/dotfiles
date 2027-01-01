{ pkgs, inputs', ... }: {
  sylveon.packages = { 
    neovim = inputs'.xaivim.packages.default.override { profile = "blmedia"; };

    inherit (pkgs) 
      enpass
      teams-for-linux
      ; 
  };
}
