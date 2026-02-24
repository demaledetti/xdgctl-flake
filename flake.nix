{
  description = "A flake for xdgctl, a TUI for managing XDG default applications.";

  inputs.xdgctl = {
    url = "github:mitjafelicijan/xdgctl";
    flake = false;
  };

  outputs = { self, nixpkgs, xdgctl }:

    let

      # System types to support.
      supportedSystems = [ "x86_64-linux" "x86_64-darwin" "aarch64-linux" "aarch64-darwin" ];

      # Helper function to generate an attrset '{ x86_64-linux = f "x86_64-linux"; ... }'.
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;

      # Nixpkgs instantiated for supported system types.
      nixpkgsFor = forAllSystems (system: import nixpkgs { inherit system; });
    in

    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgsFor.${system};
          pkg = pkgs.stdenv.mkDerivation {
            name = "xdgctl";
            src = xdgctl;
            installPhase = "mkdir -p $out/bin; install -t $out/bin xdgctl";
            buildInputs = with pkgs; [
              clang
              glib
              pkg-config
            ];
          };
        in
        {
          xdgctl = pkg;
          default = pkg;
        }
      );
    };
}
