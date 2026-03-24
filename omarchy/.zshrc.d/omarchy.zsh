# Omarchy-specific configuration

# SSH with X11 forwarding (native display server)
alias sx="ssh -X"

alias rmall="rm -rf ./* && rm -rf ./.*"
alias docker-cleanall='docker stop $(docker ps -aq) 2>/dev/null && docker rm $(docker ps -aq) 2>/dev/null && docker rmi -f $(docker images -q) 2>/dev/null'
alias stop_all_docker='docker ps -aq | xargs docker stop'
alias vpn='f=$(find ~/vpn -type f -name "*.ovpn" | fzf) && [ -n "$f" ] && sudo openvpn --config "$f"'
