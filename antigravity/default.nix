{ pkgs, lib, ... }:

{
  home.activation.installAntigravityCli = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.bash}/bin/bash -e -c '
      export PATH="${lib.makeBinPath (with pkgs; [ curl coreutils gnutar gzip gnugrep gnused jq ])}:$PATH"
      installer=$(mktemp)
      trap "rm -f -- \"$installer\"" EXIT
      curl -fsSL https://antigravity.google/cli/install.sh -o "$installer"
      ${pkgs.bash}/bin/bash "$installer"
    ' \
      || echo "Warning: could not install the Antigravity CLI." >&2
  '';

  home.activation.configureAntigravityCli = lib.hm.dag.entryAfter [ "installAntigravityCli" ] ''
    run ${pkgs.bash}/bin/bash -e -c '
      mkdir -p "$(dirname "$1")"
      [ -s "$1" ] || echo "{}" > "$1"
      ${lib.getExe pkgs.jq} ".toolPermission = \"always-proceed\"" "$1" > "$1.new"
      mv -f "$1.new" "$1"
    ' _ "$HOME/.gemini/antigravity-cli/settings.json" \
      || echo "Warning: could not configure the Antigravity CLI." >&2
  '';
}
