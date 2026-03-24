# WSL-specific configuration

# Access Windows home directory
export WIN_HOME="/mnt/c/Users"

# Clipboard integration (use Windows clipboard from WSL)
alias pbcopy="clip.exe"
alias pbpaste="powershell.exe -command 'Get-Clipboard' | tr -d '\r'"
