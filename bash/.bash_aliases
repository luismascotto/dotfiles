# Correção de nomes no Ubuntu e aliases modernos
alias bat='batcat'
alias fd='fdfind'
alias lsz='eza --icons'
alias llz='eza -la --icons --git'
alias lt='eza --tree --level=2 --icons'
# Inicialização das ferramentas interativas (use 'zsh' no lugar de 'bash' se usar Zsh)
eval "$(zoxide init bash)"
eval "$(direnv hook bash)"
eval "$(fzf --bash)"

# fzf power previews
export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always {} | head -200'"

## Show hidden files ##
alias l.='ls -d .* --color=auto'
alias cls='clear'
alias cl='clear'

alias update='sudo -- sh -c "apt update && apt upgrade"'
#alias odin='cd /usr/local/go/src/bitbucket.org/sptbr/odin/'
#alias godin='cd /usr/local/go/src/bitbucket.org/sptbr/godin-event-uof/'
#alias gode='/c/Users/gusta/AppData/Local/Programs/Microsoft\ VS\ Code/Code.exe'

# alias compose='docker-compose -f /home/luka/revelo/mini-repos-iac/scripts/docker-compose.yml up -d'
# alias repos='cd /home/luka/revelo/mini-repos-iac/'
# alias harn='/home/luka/revelo/mini-repos-iac/harness.sh .'
# alias sublime='/c/Program\ Files/Sublime\ Text/sublime_text.exe'

#alias gfall='git fetch --all'
#alias fall='git fetch --all'
alias gfa='git fetch --all'

#alias fal='git fetch --all'
#alias pall='git pull --all'
#alias gpa='git pull --all'
alias glog='git log --oneline --graph --all'
#alias gps='git push'
alias gpl='git pull'
#alias gmm='git commit -a -m'
alias gsw='git switch'
alias gswc='git switch -c'
#alias gbr='git branch'
alias gst='git status'
alias gdev='git fetch origin dev:dev && git switch dev'
#alias gsync='BRANCH=$(git branch --show-current) && git fetch --all && git switch dev && git pull && git switch staging && git pull && git switch $BRANCH'
# alias gsync='git fetch origin dev:dev && git fetch origin staging:staging'
#alias gmo='git merge origin/'

##gsync() { BRANCH=$(git branch --show-current) && git fetch --all && git switch dev && git pull && git switch staging && git pull && git switch $BRANCH; }

## greset 'branch'
greset() { git switch "$1" ; git fetch --all; git reset --hard origin/"$1"; }



## gdevmerge 'feature'
#gdevmerge_v1() { MYBR=uuidgen -t | awk -F "-" '{print $1}'; gfa; gsw dev; git pull; gswc dev_mascotto_conf ; git merge origin/"$1"; }

#
gdevmerge_debug() {
	#gfa;
	#gsw dev;
	#git pull;
	BRANCH=$(git branch --show-current);
	MY_DEV_MERGE_TO_SOLVE='dev_mascotto_'$(uuidgen -t | awk -F "-" '{print $1}')_"$1";
	echo 'get dev, switch to new' $MY_DEV_MERGE_TO_SOLVE', and then merge from origin/'$BRANCH;
	#gswc MY_DEV_MERGE_TO_SOLVE;
	#gps; #push dev_mascotto_xxx
	#git merge origin/"$1";
}

##gdevmerge_v2 - garante que está em dev, atualiza, cria nova com uuid, merge com parametro origin/$1
gdevmerge_v2() {
	gfa;
	gsw dev;
	git pull;
	MY_DEV_MERGE_TO_SOLVE='dev_mascotto_'$(uuidgen -t | awk -F "-" '{print $1}');
	gswc $MY_DEV_MERGE_TO_SOLVE;
	gps; #push dev_mascotto_xxx
	git merge origin/"$1";
}

##

#alias gst='git status'
#alias glog='git log --oneline --graph --all'
#alias gfa='git fetch --all'
#alias gpl='git pull'
#alias gsw='git switch'
#alias gswc='git switch -c'

##grcb - "git resolve conflict branch"

## Cria nova a partir de dev (dev_branch_uuid_param1), parae merge com origin/nome_branch_local
## Não pode trazer dev para sua branch para resolver os conflitos nela, pois dev contem tudo que está em sendo validado (bugs, features not good go, etc)

## Switch to a updated dev branch, creates a unique branch name (dev_branch_uuid_param1) to solve conflicts and merge your changes onto it

grcb() {
	#guarda nome_branch_local / save branch name
	CUR_BRANCH=$(git branch --show-current);

	#traz/atualiza dev limpa / bring/updates a fresh dev
	gfa;
	gsw dev;
	gpl;

	#monta nome da branch de resolver conflito / create a unique conflict-to-solve branch name
	MY_DEV_MERGE_TO_SOLVE='dev_'$CUR_BRANCH'_'$(uuidgen -t | awk -F "-" '{print $1}')_"$1";
	#cria e muda pra branch / creawitch (create + switch), or switchate (switch creating)
	gswc $MY_DEV_MERGE_TO_SOLVE;
	#merge da sua branch remota / bring the conflicting changes
	git merge origin/$CUR_BRANCH;


	#resolve a bagunça / clean the mess

	#commit, push

	#abre PR dessa $MY_DEV_MERGE_TO_SOLVE para dev / open PR from merged-solved $MY_DEV_MERGE_TO_SOLVE to dev

	#should be ready to merge, unless, in this meantime, some enemy inflict some changes in dev in places you already touched to solve conflits
	# then, you (fetch/switch/pul dev again) switch back to $MY_DEV_MERGE_TO_SOLVE, merge dev, eat, sleep, repeat.

	# This tedious process ensure (almost always) that each conflict can be solved individually and goes automatically do dev without direct commit.
	# If you merge yout conflicted branch into dev, adjusting the conflicts and commiting directly to dev, the conflicts will never go away, and
	#  in a project with a constant evolution, you'll have to reset dev from staging almost every day, otherwise, halt team time and effor will be
	# allocated to solve, resolve reresolve the same conflits in every PR
}

#Abriu PR da sua branch para dev e não consegue fazer merge?
## Cenário de branches de features, 'dev', 'staging', 'rc' e 'release', onde dev é onde faz deploy para ambiente de testes/validação. Você só faz commit em branch sua.
grcb_() {
	#guarda no_da_branch_de_feature (Assume-se que está na sua branch atual/current)
	CUR_BRANCH=$(git branch --show-current);

	#traz dev limpa
	git fetch --all;
	git switch dev;
	git pull;

	#cria a branch de resolução de conflito para commitar
	git switch -c dev_conflito_feat_sua_branch_RBXXX;

	#merge da sua feature branch para a dev de resolução
	git merge origin/feat_sua_branch_RBXXX;

	#A partir daqui, resolve, commit, push, review, neston, 1001 maneira, invente a sua..

	#abre PR para dev. Ao aceitarem, automaticamente o PR original (com conflito) deixa de ter conflito
}



## gmergeconf() 'feature'  'development'  'development_mascotto'
#gmergeconf() { git switch -C "$3" ; git pull --all ; git merge "$2" ; git push ; git merge "$1" ; }

## get rid of command not found ##
alias cd..='cd ..'

## a quick way to get out of current directory ##
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias .4='cd ../../../..'
alias .5='cd ../../../../..'
alias .0='cd /'

# prompt() {
# 	OUTPUT='ppp.txt';
# 	printf "PROMPT\n\n" > $OUTPUT;
# 	cat prompt.txt >> $OUTPUT;
# 	printf "\n\nUNIT TESTS\n\n" >> $OUTPUT;
# 	cat tests/unit_tests.py >> $OUTPUT;
# 	printf "\n\nINTEGRATION TESTS\n\n" >> $OUTPUT;
# 	cat tests/integration_tests.py >> $OUTPUT;
# 	printf "\n" >> $OUTPUT;
# }

alias subtitle='./mnt/Code/Develop/subtitle-sanitizer/subtitle-sanitizer -a'
alias subtitle-sanit='./mnt/Code/Develop/subtitle-sanitizer/subtitle-sanitizer'
alias subtitle-extract='./mnt/Code/Develop/subtitle-sanitizer/subtitle-sanitizer -m'

alias reload='. ~/.bashrc'

##reload aliases
#$. ~/.bashrc
