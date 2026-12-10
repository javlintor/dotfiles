#!/bin/bash

# session_name:relative_path_from_home
DIRS=(
	estado_cuentas:code/estado_cuentas
	bakery_management:code/bakery_management
	portfolio:code/portfolio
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
		# window 2: opencode
		tmux new-window -t $session: -c ~/$path -n opencode
		tmux send-keys -t $session:opencode "opencode" C-m
		tmux select-window -t $session:nvim
	fi
done

first=${DIRS[0]}
tmux attach-session -t ${first%%:*}
