{ pkgs, lib, ... }:

{
  home.packages = with pkgs; [
    typescript-language-server
    astro-language-server
    tailwindcss-language-server
    vscode-langservers-extracted
    yaml-language-server
    tombi
    pyrefly
    nixd
    bash-language-server
  ];

  home.activation.installLatestDiffle = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.bash}/bin/bash -e -c '
      export PATH="${lib.makeBinPath (with pkgs; [ curl coreutils gawk gnutar gzip ])}:$PATH"
      installer=$(mktemp)
      trap "rm -f -- \"$installer\"" EXIT
      curl -fsSL https://diffle.app/install.sh -o "$installer"
      ${pkgs.bash}/bin/sh "$installer"
    ' \
      || echo "Warning: could not install Diffle." >&2
  '';

  home.activation.installDiffleSkill = lib.hm.dag.entryAfter [ "installLatestDiffle" ] ''
    skill="$HOME/.omp/agent/skills/diffle/SKILL.md"
    run mkdir -p "$(dirname "$skill")"
    run ${pkgs.bash}/bin/bash -e -c '"$HOME/.local/bin/diffle" skill > "$1.new" && mv -f "$1.new" "$1"' _ "$skill" \
      || echo "Warning: could not install the Diffle skill." >&2
  '';
}
