#!/bin/bash

# Enhanced OS detection for multi-platform dotfiles installation
# Supports: macOS, Ubuntu, Arch Linux (including Manjaro)
# 
# Usage when sourcing:
#   source install/recognize-os.sh           # Normal output
#   QUIET=true source install/recognize-os.sh  # Suppress output

log() {
    if [ "${QUIET:-false}" != "true" ]; then
        echo "$1"
    fi
}

detect_os() {
    if [ "$(uname)" == "Darwin" ]; then
        # macOS
        export OS=Darwin
        log "Detected: macOS"
    elif [ -f /etc/os-release ]; then
        # Modern Linux systems
        # Read in a subshell so os-release variables do not leak into the caller
        local os_ids os_id
        os_ids=$(. /etc/os-release; echo "$ID $ID_LIKE")
        os_id=${os_ids%% *}
        case " $os_ids " in
            *" ubuntu "*|*" debian "*)
                export OS=Ubuntu
                log "Detected: $os_id (Debian/Ubuntu family)"
                ;;
            *" arch "*)
                export OS=Arch
                log "Detected: $os_id (Arch family)"
                ;;
            *)
                log "Warning: Unsupported Linux distribution: $os_id"
                log "Supported: Ubuntu/Debian family, Arch family (Manjaro)"
                export OS=""
                ;;
        esac
    elif [ -f "/etc/arch-release" ]; then
        # Arch Linux
        export OS=Arch
        log "Detected: Arch Linux"
    elif [ -f "/etc/artix-release" ]; then
        # Artix (Arch-based)
        export OS=Arch
        log "Detected: Artix Linux (Arch-based)"
    elif [ -n "$(lsb_release -si 2>/dev/null | grep -i ubuntu)" ]; then
        # Ubuntu via lsb_release
        export OS=Ubuntu
        log "Detected: Ubuntu Linux (via lsb_release)"
    elif [ -f "/etc/debian_version" ]; then
        # Debian-based systems (including Ubuntu)
        export OS=Ubuntu
        log "Detected: Debian-based Linux (treating as Ubuntu)"
    elif [ "$(expr substr $(uname -s) 1 10)" == "MINGW64_NT" ]; then
        # Windows (not supported)
        log "Error: Windows is not currently supported"
        export OS=Windows
    else
        # Unknown system
        log "Error: Unable to detect operating system"
        log "Supported systems: macOS, Ubuntu, Arch Linux, Manjaro"
        export OS=""
    fi
}

# Run detection
detect_os

# Verify OS was detected
if [ -z "$OS" ] || [ "$OS" == "Windows" ]; then
    log "Installation cannot continue with unsupported or undetected OS."
    return 1 2>/dev/null || exit 1  # return if sourced, exit if executed
fi
