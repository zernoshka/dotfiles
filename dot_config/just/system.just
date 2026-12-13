set shell := ["bash", "-euo", "pipefail", "-c"]
set default-list

# Upgrade system
upgrade:
    "system/upgrade.sh"

# Clean system files
[confirm]
clean:
    @echo "WARNING: Will move the contents of several directories to the recycle bin!"
    "system/clean.sh"

# Show OS information
info:
    uname -a

# Show disk usage
disk:
    df -h

# Show network interfaces
network:
    #!/usr/bin/env bash
    case "$(uname -s)" in
        Darwin) ifconfig ;;
        Linux) ip -brief address ;;
    esac
