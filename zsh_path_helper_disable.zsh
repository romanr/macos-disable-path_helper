# ~/.zsh_path_helper_disable
# This script disables /usr/libexec/path_helper in /etc/zshenv if needed



unsetopt GLOBAL_RCS

# File to store the last known CRC32 checksum for /etc/zprofile
STATE_FILE="$HOME/.zsh_path_helper_disable_state"

# Path to the system zsh profile file that may contain path_helper
ZPROFILE_FILE="/etc/zprofile"


# Function to get CRC32 of /etc/zprofile
get_crc32() {
  crc32 "$ZPROFILE_FILE" 2>/dev/null
}

# Function to comment out the entire if...fi block containing path_helper in /etc/zprofile
comment_out_path_helper() {
  sudo sed -i.bak '/if \[ -x \/usr\/libexec\/path_helper \]; then/,/fi/ s/^/#/' "$ZPROFILE_FILE"
}

# Load stored CRC32
if [ -f "$STATE_FILE" ]; then
  . "$STATE_FILE"
fi

unsetopt GLOBAL_RCS


CURRENT_CRC32=$(get_crc32)

if [ -z "$ZPROFILE_CRC32" ]; then
  read "_reply?/etc/zprofile has not been checked. Would you like to check and comment out path_helper in /etc/zprofile? [y/N] "
  if [[ $_reply =~ ^[Yy]$ ]]; then
    comment_out_path_helper
    CURRENT_CRC32=$(get_crc32)
    echo "ZPROFILE_CRC32=$CURRENT_CRC32" > "$STATE_FILE"
    echo "/etc/zprofile has been updated. Reopen your shell to avoid issues with paths."
  fi
elif [ "$CURRENT_CRC32" != "$ZPROFILE_CRC32" ]; then
  read "_reply?/etc/zprofile has been changed. Would you like to comment out path_helper in /etc/zprofile? [y/N] "
  if [[ $_reply =~ ^[Yy]$ ]]; then
    comment_out_path_helper
    CURRENT_CRC32=$(get_crc32)
    echo "ZPROFILE_CRC32=$CURRENT_CRC32" > "$STATE_FILE"
    echo "/etc/zprofile has been updated. Reopen your shell to avoid issues with paths."
  fi
fi
