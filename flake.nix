# flake.nix
{
  description = "A development environment with Pulumi, AWS CLI, and Node.js";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
		# nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils, ... }: # nixpkgs-unstable, 
    flake-utils.lib.eachDefaultSystem (system:
      let
        # Import the nixpkgs for the specific system (e.g., x86_64-linux).
        pkgs = import nixpkgs {
          inherit system;
        };
				# pkgs-unstable = import nixpkgs-unstable {
				#   inherit system;
				# };
      in
      {
        # The `packages` attribute makes the tools installable.
        # You can install this package by running `nix profile install .#default`
        packages.default = pkgs.buildEnv {
          name = "pulumi-env";
          # The `paths` attribute lists the packages to be included in the environment.
          paths = [
            pkgs.pulumi-bin
            pkgs.awscli2
            pkgs.nodejs_22
            pkgs.nodePackages.ts-node
          ];
        };

        # The `devShell` attribute defines the development environment.
        # You can enter this environment by running `nix develop` in your terminal.
        devShells.default = pkgs.mkShell {
          # List of packages to include in the environment.
          # We can reference the package we just defined to avoid duplication.
          buildInputs = [ self.packages.${system}.default ];

          # You can add shell hooks here to run commands when the shell starts.
          # For example:
          # shellHook = ''
          #   echo "Welcome to your development environment!"
          #   echo "Node version: $(node --version)"
          #   echo "Pulumi version: $(pulumi version)"
          # '';
        };
      });
}
