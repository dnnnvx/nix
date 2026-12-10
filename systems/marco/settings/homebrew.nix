{ ... }:

{
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = true;
      cleanup = "zap";
      upgrade = true;
    };

    taps = [
      {
        name = "Xoshbin/asyar";
        trusted = true; # Homebrew 6+ refuses casks from untrusted third-party taps
      }
      {
        name = "zzet/tap";
        trusted = true;
      }
      {
        name = "SableClient/sable";
        trusted = true;
      }
      {
        name = "jundot/omlx";
        clone_target = "https://github.com/jundot/omlx";
        trusted = true;
      }
    ];

    casks = [
      "claude-code@latest"
      "asyar"
      "sable"
      "ungoogled-chromium"
    ];

    brews = [
      "kubectl-radar"
      {
        name = "jundot/omlx/omlx";
        args = [ "with-custom-kernel" ]; # needs full Xcode
      }
    ];
  };
}
