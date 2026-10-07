{ ... }: {
  services.kanata = {
    enable = true;
    keyboards.default = {
      extraDefCfg = ''
        process-unmapped-keys yes
        linux-dev-names-exclude (
          "Hillside46 Keyboard"
          "ZMK Project Hillside46 Keyboard"
        )
      '';
      config = ''
        (defsrc)

        (defalias
          esctl (tap-hold-press 150 150 esc lctl))

        (deflayermap (base-layer)
          lctl @esctl
          caps @esctl)
      '';
    };
  };
}
