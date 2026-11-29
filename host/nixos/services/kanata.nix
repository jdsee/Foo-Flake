{ ... }: {
  services.kanata = {
    enable = true;
    keyboards.default = {
      extraDefCfg = ''
        process-unmapped-keys yes
        concurrent-tap-hold yes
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

        ;; home-row shift combos; shift stays held until both keys are released
        (defchordsv2
          (d f) lsft 40 all-released ()
          (j k) rsft 40 all-released ())
      '';
    };
  };
}
