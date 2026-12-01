# Collision-safe move used by hazelnut `run` actions.
# Usage: hazelnut-move-unique <source> <destination-directory>
# Moves <source> into <destination-directory> (created if missing, leading `~`
# expanded). When the name is taken, appends " (1)", " (2)", ... before the
# extension. Never overwrites an existing file.
{ pkgs }:
pkgs.writeShellApplication {
  name = "hazelnut-move-unique";
  runtimeInputs = [ pkgs.coreutils ];
  text = ''
    readonly expected_argument_count=2
    readonly maximum_suffix_index=10000
    readonly exit_usage=64
    readonly exit_exhausted=73
    readonly home_shorthand='~'

    if [ "$#" -ne "$expected_argument_count" ]; then
      echo "usage: hazelnut-move-unique <source> <destination-directory>" >&2
      exit "$exit_usage"
    fi

    source_path="$1"
    destination_directory="$2"

    if [ ! -e "$source_path" ] && [ ! -L "$source_path" ]; then
      echo "hazelnut-move-unique: source does not exist: $source_path" >&2
      exit 1
    fi

    if [ "$destination_directory" = "$home_shorthand" ]; then
      destination_directory="$HOME"
    elif [[ "$destination_directory" == "$home_shorthand/"* ]]; then
      destination_directory="$HOME/''${destination_directory#"$home_shorthand/"}"
    fi

    mkdir -p -- "$destination_directory"

    filename="$(basename -- "$source_path")"
    without_leading_dot="''${filename#.}"
    leading_dot="''${filename%"$without_leading_dot"}"

    # Dotfiles without another dot (".lisa") and plain names ("bart") have no extension.
    if [[ "$without_leading_dot" == *.* ]]; then
      stem="$leading_dot''${without_leading_dot%.*}"
      extension=".''${without_leading_dot##*.}"
    else
      stem="$filename"
      extension=""
    fi

    candidate="$destination_directory/$filename"
    suffix_index=0

    while [ "$suffix_index" -le "$maximum_suffix_index" ]; do
      if [ ! -e "$candidate" ] && [ ! -L "$candidate" ]; then
        mv -n -- "$source_path" "$candidate" || true
        # mv -n may silently skip if the candidate appeared meanwhile; verify the move happened.
        if [ ! -e "$source_path" ] && [ ! -L "$source_path" ]; then
          echo "$candidate"
          exit 0
        fi
      fi
      suffix_index=$((suffix_index + 1))
      candidate="$destination_directory/$stem ($suffix_index)$extension"
    done

    echo "hazelnut-move-unique: no free name for $filename in $destination_directory" >&2
    exit "$exit_exhausted"
  '';
}
