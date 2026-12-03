# shellcheck shell=bash disable=SC2034  # the arrays are read by the hooks that source this file
# Sourced by the hooks that read a command line; it is not a hook.
#
# parse_commands TEXT reads TEXT with the adopted shell parser (shfmt, its syntax tree as JSON) and
# walks the tree (commands.jq): every simple command, in every branch, loop body, block, subshell,
# function body and command substitution, with its words as the shell would pass them (quotes
# removed). A here-document body and a comment are data and are never commands. The arrays have one
# entry per simple command:
#   CMD_WORDS[i]    its words joined by the unit separator (read them with command_words), after the
#                   wrappers that run another command (sudo, env, nohup, command, exec, nice, ionice,
#                   stdbuf, setsid, timeout, xargs) and their options
#   CMD_IN_LOOP[i]  1 when the command is in the condition or the body of a for, while or until loop
# The script given to bash -c, sh -c and the like, and the words given to eval, are read the same way.
# What it does not see: a command built from a variable or by eval of a built string, a script run
# from a file, a command that another program reads from its input or does itself (find -delete, -exec; xargs fed by a pipe).
# A text that is not valid shell, a parser or a walker that fails or gives nothing: refused, because no hook could read it.

US=$'\x1f'
RS=$'\x1e'
wrapped_loop=0
env_split=""
CMD_WORDS=()
CMD_IN_LOOP=()
here_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# refuse REASON ends the hook: one line on stderr, exit 2.
refuse() {
	printf '%s\n' "$1" >&2
	exit 2
}

# find_tool NAME VARIABLE sets VARIABLE to the path of a pinned tool: on the path, or else the one
# mise installed for this repository.
find_tool() {
	local found
	found=$(command -v "$1") || found=$(mise -C "$here_lib" which "$1" 2>/dev/null) || found=""
	[ -n "$found" ] || refuse "$1 is not installed, so no command is checked: run mise install in the repository of the hooks."
	printf -v "$2" '%s' "$found"
}

# command_words I puts the words of command I in the array words.
command_words() {
	readarray -d "$US" -t words < <(printf '%s' "${CMD_WORDS[$1]}")
}

# _drop_options ASSIGNMENTS VALUED... removes the leading options of the array words, an option named
# in VALUED taking the next word as its value; with ASSIGNMENTS=1 a NAME=value word goes too.
_drop_options() {
	local assignments=$1 valued=" ${*:2} "
	while [ "${#words[@]}" -gt 0 ]; do
		case "${words[0]}" in
		--)
			words=("${words[@]:1}")
			break
			;;
		-*)
			if [[ $valued == *" ${words[0]} "* ]]; then words=("${words[@]:2}"); else words=("${words[@]:1}"); fi
			;;
		*=*)
			[ "$assignments" = 1 ] || break
			words=("${words[@]:1}")
			;;
		*) break ;;
		esac
	done
}

_strip_wrappers() {
	while [ "${#words[@]}" -gt 0 ]; do
		case "${words[0]##*/}" in
		sudo | doas)
			words=("${words[@]:1}")
			_drop_options 0 -u -g -h -p -C -D -R -T -U --user --group --host --prompt --chdir --role --type --other-user --close-from
			;;
		env)
			words=("${words[@]:1}")
			while [ "${#words[@]}" -gt 0 ]; do
				case "${words[0]}" in
				-S | --split-string)
					env_split=${words[1]:-}
					words=("${words[@]:2}")
					;;
				--split-string=* | -S?*)
					env_split=${words[0]#*[=S]}
					words=("${words[@]:1}")
					;;
				-u | -C | --unset | --chdir) words=("${words[@]:2}") ;;
				-* | *=*) words=("${words[@]:1}") ;;
				*) break ;;
				esac
			done
			# the string of env -S is a command line of its own, read by the caller
			if [ -n "$env_split" ]; then
				words=()
				return 0
			fi
			;;
		nohup | command | exec | setsid | builtin | stdbuf)
			words=("${words[@]:1}")
			_drop_options 0 -i -o -e
			;;
		nice)
			words=("${words[@]:1}")
			_drop_options 0 -n
			;;
		ionice)
			words=("${words[@]:1}")
			_drop_options 0 -c -n -p -P -u
			;;
		timeout)
			words=("${words[@]:1}")
			_drop_options 0 -s -k --signal --kill-after
			words=("${words[@]:1}")
			;;
		watch)
			words=("${words[@]:1}")
			_drop_options 0 -n --interval
			wrapped_loop=1
			;;
		xargs)
			words=("${words[@]:1}")
			_drop_options 0 -n -P -d -L -s -E -a -I --max-args --max-procs --delimiter --max-lines --max-chars --eof --arg-file --process-slot-var
			;;
		*) break ;;
		esac
	done
}

# _parse_text TEXT OUTER DEPTH appends the commands of TEXT; OUTER is 1 when the text sits in a loop.
# Every failure of the parser or of the walker refuses: a command that could not be read is never let through.
_parse_text() {
	local text=$1 outer=$2 depth=$3 ast record i loop joined stdin found_c split
	local -a fields records words
	[ "$depth" -le 5 ] || refuse "a command nested more than five levels deep in bash -c or eval is not read."
	ast=$("$SHFMT" -ln bash --to-json <<<"$text" 2>"$ERRFILE") || refuse "the command is not valid shell, so no hook can read it: $(head -n 1 "$ERRFILE")"
	[ -n "$ast" ] || refuse "the shell parser gave nothing for the command, so no hook can read it."
	"$JQ" -j -f "$here_lib/commands.jq" <<<"$ast" >"$OUTFILE" 2>"$ERRFILE" || refuse "the walk of the command failed, so no hook can read it: $(head -n 1 "$ERRFILE")"
	mapfile -d '' -t records <"$OUTFILE"
	for record in "${records[@]}"; do
		stdin=""
		[[ $record == *"$RS"* ]] && stdin=${record#*"$RS"}
		readarray -d "$US" -t fields < <(printf '%s' "${record%%"$RS"*}")
		words=("${fields[@]:1}")
		wrapped_loop=0
		env_split=""
		_strip_wrappers
		loop=$((outer || fields[0] || wrapped_loop))
		split=$env_split
		if [ -n "$split" ]; then
			_parse_text "$split" "$loop" $((depth + 1))
			continue
		fi
		[ "${#words[@]}" -gt 0 ] || continue
		printf -v joined '%s\x1f' "${words[@]}"
		CMD_WORDS+=("${joined%"$US"}")
		CMD_IN_LOOP+=("$loop")
		# watch "gh pr checks 1": the one word is a command line of its own
		if [ "$wrapped_loop" = 1 ] && [ "${#words[@]}" = 1 ] && [[ ${words[0]} == *" "* ]]; then
			_parse_text "${words[0]}" 1 $((depth + 1))
		fi
		case "${words[0]##*/}" in
		bash | sh | zsh | dash | ksh)
			found_c=0
			for ((i = 1; i < ${#words[@]} - 1; i++)); do
				case "${words[i]}" in
				--*) ;;
				-o | -O) i=$((i + 1)) ;;
				-*c*)
					_parse_text "${words[i + 1]}" "$loop" $((depth + 1))
					found_c=1
					break
					;;
				-*) ;;
				*) break ;; # the first word that is not an option: a script file and its arguments
				esac
			done
			# a shell given a here-document or a here-string runs it as a script
			[ "$found_c" = 1 ] || [ -z "$stdin" ] || _parse_text "$stdin" "$loop" $((depth + 1))
			;;
		eval) _parse_text "${words[*]:1}" "$loop" $((depth + 1)) ;;
		esac
	done
}

parse_commands() {
	find_tool shfmt SHFMT
	find_tool jq JQ
	ERRFILE=$(mktemp) || refuse "no temporary file could be made, so no command is checked."
	OUTFILE=$(mktemp) || refuse "no temporary file could be made, so no command is checked."
	trap 'rm -f "$ERRFILE" "$OUTFILE"' EXIT
	CMD_WORDS=()
	CMD_IN_LOOP=()
	_parse_text "$1" 0 0
}
