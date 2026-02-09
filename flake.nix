{
  description = "GPX Converter Geliştirme Ortamı";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    system = "x86_64-linux"; # Mimarini kontrol et (aarch64-linux ise değiştir)
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
  in {
    devShells.${system}.default = pkgs.mkShell {
      name = "forge-python-env";

      buildInputs = with pkgs; [
        # Python ve Nix'te stabil olan bağımlılıklar
        (python311.withPackages (ps:
          with ps; [
            pandas
            numpy
            lxml
            pip
            setuptools
          ]))

        # C kütüphaneleri (pip'in derleme yapabilmesi için)
        stdenv.cc.cc.lib
        zlib
      ];

      shellHook = ''
        # Local venv oluştur (sistemi kirletmez)
        python -m venv .venv
        source .venv/bin/activate

        # NixOS LD_LIBRARY_PATH yaması (pip paketlerinin kütüphane bulmasını sağlar)
        export LD_LIBRARY_PATH="${pkgs.stdenv.cc.cc.lib}/lib:$LD_LIBRARY_PATH"

        echo "🔥 Forge: Geliştirme ortamı hazır."
        echo "Komut: pip install gpx-converter"
      '';
    };
  };
}
