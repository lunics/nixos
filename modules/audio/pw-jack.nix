{
  # pw-jack-wrap pkg bins: pkg whose listed binaries run through pw-jack, so they reach the pipewire jack server
  # hiPrio so it wins over the same unwrapped package installed elsewhere (multiverse pins)
  flake.overlays.pw-jack = self: super: {
    pw-jack-wrap = pkg: bins: super.lib.hiPrio (super.symlinkJoin {
      name              = "${pkg.name}-pw-jack";
      paths             = [ pkg ];
      nativeBuildInputs = [super.makeWrapper];
      postBuild         = super.lib.concatMapStrings (bin: ''
        rm $out/bin/${bin}
        makeWrapper ${super.pipewire.jack}/bin/pw-jack $out/bin/${bin} --add-flags ${pkg}/bin/${bin}
      '') bins;
      inherit (pkg) meta;
    });
  };
}
