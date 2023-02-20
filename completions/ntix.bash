_ntix_complete() {
	COMPREPLY=()
	local cur=${COMP_WORDS[COMP_CWORD]}
	local prev=${COMP_WORDS[COMP_CWORD-1]}

	if [ $COMP_CWORD -eq 1 ]; then
		COMPREPLY=($(compgen -W "git init insert rm show ls edit help version" -- $cur))
	elif [ $COMP_CWORD -eq 2 ]; then
		case "$prev" in show|edit|rm)
			if [ -z "$NTIX_STORE" ]; then
				NTIX_STORE="$HOME/.ntix/"
			fi
			NTIX_STORE="${NTIX_STORE%/}/"
			local auto_expand=${1:-0}
			local IFS=$'\n'
			local items=($(compgen -f $NTIX_STORE$cur))
			local first_item=""
			local i=0 item

			for item in ${items[@]}; do
				if [[ $item =~ /\.[^/]*$ ]]; then
					continue
				fi

				if [[ ${#items[@]} -eq 1 && $auto_expand -eq 1 ]]; then
					while [[ -d $item ]]; do
						local sub_items=($(compgen -f "$item/"))
						local filtered_items=() item2
						for item2 in "${sub_items[@]}"; do
							if [[ $item2 =~ /\.[^/]*$ ]]; then
								continue
							fi
							filtered_items+=( "$item2" )
						done

						if [[ ${#filtered_items[@]} -eq 1 ]]; then
							item="${filtered_items[0]}"
						else
							break
						fi
					done
				fi

				if [[ -d $item ]]; then
					item="$item/"
				fi

				item="${item%.md}"
				if [[ $item = *" "* ]]; then
					COMPREPLY+=("\"${item#$NTIX_STORE}\"")
				else
					COMPREPLY+=("${item#$NTIX_STORE}")
				fi

				if [[ $i -eq 0 ]]; then
					first_item=$item
				fi
				let i+=1
			done

			if [[ $i -gt 1 || ( $i -eq 1 && -d $first_item) ]]; then
				compopt -o nospace
			fi
			;;
		*)
			;;
		esac
	fi

	return 0
}

complete -F _ntix_complete ntix
