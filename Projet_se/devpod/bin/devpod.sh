#!/bin/bash

#ASCII ART
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${RED}  __                                         __     "   #-e pour interpréter les \ comme des séquences spéciales
echo -e " /\ \                                       /\ \    "
echo -e " \_\ \      __    __  __   _____     ___    \_\ \   "
echo -e " /'_'\ \   /'__'\ /\ \/\ \ /\ '__'\  / __'\  /'_'\ \  "
echo -e "/\ \L\ \ /\  __/ \ \ \_/ |\ \ \L\ \/\ \L\ \/\ \L\ \ "
echo -e "\ \___,_\\ \____\ \ \___/  \ \ ,__/\ \____/\ \___,_\\"
echo -e " \/__,_ / \/____/  \/__/    \ \ \/  \/___/  \/__,_ /"
echo -e "                              \ \_\                 "
echo -e "                               \/_/                 ${NC}"
echo ""

# DevPod - Development Environment Manager
# Version: 1.0.0

# Variables globales
VERSION="1.0.0"
LOG_DIR="logs"
LOG_FILE="$LOG_DIR/history.log"
ENV_DIR="environments"

# Logging function
log() {
    local level=$1
    local message=$2
    local timestamp=$(date '+%Y-%m-%d-%H-%M-%S')
    local username=$(whoami)
    echo "$timestamp : $username : $level : $message" >> "$LOG_FILE"
}

# Create log directory if it doesn't exist
setup_logs() {
    if [ ! -d "$LOG_DIR" ]; then
        mkdir -p "$LOG_DIR"   #-p pour aussi créer les parents si besoin
    fi
    touch "$LOG_FILE"
}

# Create environment directory structure
create_env_structure() {
    local env_name=$1
    local env_path="$ENV_DIR/$env_name"   # Chemin complet vers ce dossier
    
    echo "Creating environment structure for $env_name..."
    mkdir -p "$env_path"/{bin,src,lib}
    
    # Create both .bashrc and .zshrc for compatibility
    for shell_rc in ".bashrc" ".zshrc"; do
        cat > "$env_path/$shell_rc" << EOF    #here document (pouvoir echaper)
# DevPod Environment: $env_name
export DEVPOD_ENV="$env_name"
export PATH="\$PWD/bin:\$PATH"
export PS1="[DevPod \u@\h \W]\$ "   # l’invite de commande (PS1)

# Environment-specific setup
case "\$DEVPOD_ENV" in
    python)
        export PYTHONPATH="\$PWD/src:\$PYTHONPATH"
        ;;
    node)
        export NODE_PATH="\$PWD/lib/node_modules:\$NODE_PATH"
        ;;
    java)
        export CLASSPATH="\$PWD/lib:\$CLASSPATH"
        ;;
esac

# Source user's shell config if it exists
if [ -f ~/$shell_rc ]; then
    source ~/$shell_rc  #source ~/$shell_rc: recharge les configurations personnelles de l’utilisateur.
fi
EOF
    done
    
    log "INFO" "Created environment structure for $env_name"
    echo "Environment structure created at $env_path"
}

# Create Python environment
create_python_env() {
    echo "Starting Python environment creation..."
    local env_name="python"
    create_env_structure "$env_name"   # Appelle la fonction précédente
    
    # Create Python-specific files
    echo "Creating Python-specific files..."
    cat > "$ENV_DIR/$env_name/bin/python.sh" << 'EOF'   # Fichier script exécutable
#!/bin/bash
echo 'Python Dev Environment'
# Add Python-specific setup here
EOF
    
    chmod +x "$ENV_DIR/$env_name/bin/python.sh"   # Rend le script exécutable
    log "INFO" "Created Python environment"
    echo "Python environment created successfully"
}

# Create Node.js environment
create_node_env() {
    echo "Starting Node.js environment creation..."
    local env_name="node"
    create_env_structure "$env_name"
    
    # Create Node.js-specific files
    echo "Creating Node.js-specific files..."
    cat > "$ENV_DIR/$env_name/bin/node.sh" << 'EOF'
#!/bin/bash
echo 'Node.js Dev Environment'
# Add Node.js-specific setup here
EOF
    
    chmod +x "$ENV_DIR/$env_name/bin/node.sh"
    log "INFO" "Created Node.js environment"
    echo "Node.js environment created successfully"
}

# Create Java environment
create_java_env() {
    echo "Starting Java environment creation..."
    local env_name="java"
    create_env_structure "$env_name"
    
    # Create Java-specific files
    echo "Creating Java-specific files..."
    cat > "$ENV_DIR/$env_name/bin/java.sh" << 'EOF'
#!/bin/bash
echo 'Java Dev Environment'
# Add Java-specific setup here
EOF
    
    chmod +x "$ENV_DIR/$env_name/bin/java.sh"
    log "INFO" "Created Java environment"
    echo "Java environment created successfully"
}

# Load environment
load_env() {
    local env_name=$1
    local env_path="$ENV_DIR/$env_name"
    
    if [ ! -d "$env_path" ]; then
        echo "Error: Environment '$env_name' does not exist"
        log "ERROR" "Failed to load environment $env_name - not found"
        exit 1
    fi

    log "INFO" "Loading environment $env_name..."
    
    # Change to the environment directory
    cd "$env_path" || exit 1      # Va dans le répertoire, ou quitte si échec
    
    #On va verifier si on utilise zsh ou bash
    local shell_rc=".bashrc"
    if [ -n "$ZSH_VERSION" ]; then
        shell_rc=".zshrc"
    fi
    
    # Create shell-specific config
    cat > "$env_path/$shell_rc" << EOF
# DevPod Environment: $env_name
export DEVPOD_ENV="$env_name"
export PATH="\$PWD/bin:\$PATH"
export PS1="[DevPod \u@\h \W]\$ "

# Environment-specific setup
case "\$DEVPOD_ENV" in
    python)
        export PYTHONPATH="\$PWD/src:\$PYTHONPATH"
        ;;
    node)
        export NODE_PATH="\$PWD/lib/node_modules:\$NODE_PATH"
        ;;
    java)
        export CLASSPATH="\$PWD/lib:\$CLASSPATH"
        ;;
esac

# Source user's shell config if it exists
if [ -f ~/$shell_rc ]; then
    source ~/$shell_rc
fi
EOF
    
    # Start a new interactive shell with the environment's config sourced
    if [ -n "$ZSH_VERSION" ]; then   #Lancer un nouveau shell interactif
        exec zsh -i
    else
        exec bash --rcfile "$env_path/$shell_rc" -i
    fi
}

# Display help
show_help() {
    echo "DevPod - Development Environment Manager v$VERSION"
    echo
    echo "Usage: $0 [options]"
    echo
    echo "Options:"
    echo "  -c [lang]    Create new environment (python|node|java)"
    echo "  -l [env]     Load existing environment"
    echo "  -f           Fork mode (parallel execution)"
    echo "  -t           Thread mode for installation"
    echo "  -s           Launch in isolated subshell"
    echo "  -r           Reset (requires admin)"
    echo "  -L [dir]     Custom log directory"
    echo "  -h           Show this help message"
    echo
    echo "Examples:"
    echo "  $0 -c python    # Create Python environment"
    echo "  $0 -l node      # Load Node.js environment"
    echo "  $0 -c java -f   # Create Java environment with fork mode"
}

# Main script
main() {
    setup_logs     # Appelle la fonction précédente
    
    OPTIND=1       # Remet le curseur des options à 1 bash l'utilise pour suivre l'indice de l'argument courant
    # Parse command line arguments
    while getopts "c:l:ftsL:rh" opt; do      # Analyse des options en ligne de commande
        case $opt in       # contient les options possibles
            c)   # Créer un environnement (python, node, java)
                case $OPTARG in          # OPTARG est la valeur de l’option
                    python) create_python_env ;;
                    node) create_node_env ;;
                    java) create_java_env ;;
                    *) echo "Error: Invalid language '$OPTARG'"; exit 1 ;;
                esac
                ;;
            l)  
                # Charger un environnement existant
                load_env "$OPTARG"
                ;;
            f)  
                # Utiliser des forks pour le traitement parallèle
                echo "Running in fork mode (parallel execution)..."
                log "INFO" "Running in fork mode"
                # Remove -f from arguments
                shift
                # Run the command in background
                "$0" "$@" &
                # Store the background process ID
                FORK_PID=$!    # $! : contient le PID du dernier processus lancé en arrière-plan.
                echo "Process started with PID: $FORK_PID"
                # Wait for the process to complete
                wait $FORK_PID
                exit 0
                ;;
            t)
                # Activer le mode threadé pour l'installation
                echo "Running in thread mode (fast install)..."
                log "INFO" "Running in thread mode"
                shift
                "$0" "$@"
                exit 0
                ;;
            s)
                #  Lancer l'environnement dans un sous-shell
                if [ -z "$IN_SUBSHELL" ]; then   # IN_SUBSHELL = 0 on'ai pas dans un sous shell
                    echo "Launching in isolated subshell..."
                    log "INFO" "Launching in isolated subshell"
                    export IN_SUBSHELL=1       # set -e : arrête le script en cas d’erreur
                    exec bash -c 'set -e; "$0" "$@"' "$0" "$@"    # Lancer le même script dans un nouveau shell Bash isolé, avec les mêmes arguments
                fi
                ;;
            L)
                # Spécifier le dossier de journalisation
                LOG_DIR="$OPTARG"   # Permet de définir un autre dossier de log
                ;;
            r)
                # Réinitialiser tous les environnements (admin seulement)
                echo "Resetting DevPod environments and logs..."
                if [ -d "$ENV_DIR" ]; then
                    rm -rf "$ENV_DIR"                  # Supprime tous les environnements
                    echo "Deleted environment directory: $ENV_DIR"
                    log "INFO" "Deleted environment directory"
                fi

                if [ -f "$LOG_FILE" ]; then
                    rm -f "$LOG_FILE"                  # Supprime le fichier de log principal
                    echo "Deleted log file: $LOG_FILE"
                fi

                if [ -d "$LOG_DIR" ]; then
                    rm -rf "$LOG_DIR"                  # Supprime le dossier de logs
                    echo "Deleted log directory: $LOG_DIR"
                fi

                log "INFO" "Reset operation completed"
                echo "DevPod has been reset to a clean state."
                exit 0
                ;;
            h)
                # Afficher l'aide
                show_help
                exit 0
                ;;
            \?)    # ? signifie cas invalide dans getops et on l'echappe avec \
                echo "Invalid option: -$OPTARG"
                exit 1
                ;;
        esac
    done
}

# Run main function
if [ $# -eq 0 ]; then   # Si aucune option n'est passée
    show_help
    exit 0
fi
main "$@"
