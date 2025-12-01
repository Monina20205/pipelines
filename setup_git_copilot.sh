#!/bin/bash

echo "🚀 Iniciando configuración del entorno DevOps..."

# 1. Verificar si GitHub CLI (gh) está instalado
if ! command -v gh &> /dev/null; then
    echo "❌ Error: GitHub CLI (gh) no está instalado."
    echo "👉 Instálalo con: brew install gh (Mac) o sudo apt install gh (Linux)"
    exit 1
fi

# 2. Verificar autenticación
if ! gh auth status &> /dev/null; then
    echo "⚠️  No has iniciado sesión en GH CLI."
    echo "👉 Ejecutando 'gh auth login'..."
    gh auth login
fi

# 3. Instalar extensión de Copilot si no existe
if ! gh extension list | grep -q "gh-copilot"; then
    echo "📦 Instalando extensión GitHub Copilot..."
    gh extension install github/gh-copilot
else
    echo "✅ Extensión Copilot ya instalada."
fi

# 4. Definir el alias (Función robusta)
# Usamos 'cat <<EOF' para inyectar la función en el archivo de configuración
COPILOT_ALIAS='
# --- DevOps Standard: AI Commit ---
function gcopilot() {
    # Verificar que estamos en un repo
    if ! git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
        echo "❌ Error: No estás dentro de un repositorio Git."
        return 1
    fi

    echo "staging all changes..."
    git add .

    echo "🤖 Analizando cambios y generando sugerencia Conventional Commits..."
    # Solicitamos a Copilot que genere el comando exacto de commit
    # La CLI de Copilot es interactiva, ofrecerá "Execute command" al final.
    gh copilot suggest -t git "Genera un comando git commit -m siguiendo Conventional Commits para los cambios stagged actuales. Sé conciso."
}
'

# 5. Detectar Shell y aplicar
SHELL_CONFIG=""
if [ -n "$ZSH_VERSION" ]; then
    SHELL_CONFIG="$HOME/.zshrc"
elif [ -n "$BASH_VERSION" ]; then
    SHELL_CONFIG="$HOME/.bashrc"
else
    echo "⚠️  Shell no detectada automáticamente. Copia el alias manualmente."
    exit 1
fi

# Verificar si ya existe para no duplicar
if grep -q "function gcopilot" "$SHELL_CONFIG"; then
    echo "✅ El alias 'gcopilot' ya existe en $SHELL_CONFIG"
else
    echo "$COPILOT_ALIAS" >> "$SHELL_CONFIG"
    echo "✅ Alias agregado a $SHELL_CONFIG"
    echo "🔄 Por favor, ejecuta: source $SHELL_CONFIG"
fi

echo "🚀 ¡Listo! Ahora usa el comando 'gcopilot' para hacer tus commits."
