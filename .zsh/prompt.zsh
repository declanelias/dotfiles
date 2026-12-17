case "$(scutil --get LocalHostName 2>/dev/null)" in
  Declans-Mac-mini) prompt_machine=mini ;;
  Declans-MacBook-Air) prompt_machine=air ;;
  *) prompt_machine='%m' ;;
esac

ZSH_THEME_GIT_PROMPT_PREFIX='%F{8} : %F{1}'
ZSH_THEME_GIT_PROMPT_SUFFIX=''
ZSH_THEME_GIT_PROMPT_DIRTY=' *'
ZSH_THEME_GIT_PROMPT_CLEAN=''

PROMPT='%F{8}[ %F{4}${prompt_machine}%F{8} : %F{2}%1~$(git_prompt_info)%F{8} ] %(?.%F{8}.%F{9})$%f '
