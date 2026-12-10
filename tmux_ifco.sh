#!/bin/bash

# session_name:relative_path_from_home
DIRS=(
	ifco-digital-semantic-layer:ifco-digital-semantic-layer
	ifco-digital-web-apps:ifco-digital-web-apps
	ifco-digital-ops-optimizer-ingestion:ifco-digital-ops-optimizer-ingestion
	dotfiles:dotfiles
	nvim:.config/nvim
)

# pull+push dotfiles and nvim config; on failure, pause so tmux doesn't hide the error
zsh -ic syncrepos || read -rp "syncrepos failed, press Enter to continue..."

for entry in ${DIRS[@]}; do
	session=${entry%%:*}
	path=${entry#*:}
	tmux has-session -t $session 2>/dev/null
	if [ $? != 0 ]; then
		# window 1: nvim
		tmux new-session -ds $session -c ~/$path -n nvim
		tmux send-keys -t $session:nvim "nvim" C-m
		# window 2: claude
		tmux new-window -t $session: -c ~/$path -n claude
		tmux send-keys -t $session:claude "claude" C-m
		tmux select-window -t $session:nvim
	fi
done

first=${DIRS[0]}
tmux attach-session -t ${first%%:*}
