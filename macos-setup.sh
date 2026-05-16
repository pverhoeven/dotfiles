#!/bin/bash

# ============================================================================
# macOS M3 Pro Developer Setup Script
# Voor: Java Developer + Slack + Teams + VMware Horizon + Arc + Claude
# ============================================================================

set -e  # Stop als er een error is

# Kleuren voor output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functie voor mooie output
log() {
    echo -e "${BLUE}→${NC} $1"
}

success() {
    echo -e "${GREEN}✓${NC} $1"
}

warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

error() {
    echo -e "${RED}✗${NC} $1"
}

# ============================================================================
# STAP 1: Homebrew installatie
# ============================================================================
log "Stap 1: Homebrew controleren/installeren..."

if ! command -v brew &> /dev/null; then
    log "Homebrew niet gevonden, bezig met installatie..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    # Voor M-chips: voeg Homebrew toe aan PATH
    if [[ $(uname -m) == 'arm64' ]]; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zshrc
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
    success "Homebrew geïnstalleerd"
else
    success "Homebrew is al geïnstalleerd"
fi

# Update Homebrew
log "Bezig met updaten van Homebrew..."
brew update
success "Homebrew geüpdatet"

# ============================================================================
# STAP 2: Essentiële developer tools
# ============================================================================
log "Stap 2: Java & Developer Tools installeren..."

# Java (OpenJDK 21 - native ARM64)
brew install openjdk@21
success "Java 21 geïnstalleerd"

# Maven
brew install maven
success "Maven geïnstalleerd"

# Git
brew install git
success "Git geïnstalleerd"

# Docker (ARM64 native)
brew install docker
success "Docker geïnstalleerd"

# ============================================================================
# STAP 3: Applicaties installeren (via Homebrew Cask)
# ============================================================================
log "Stap 3: Applicaties installeren..."

# IDE
brew install --cask intellij-idea
success "IntelliJ IDEA geïnstalleerd"

# Communicatie
brew install --cask slack
success "Slack geïnstalleerd"

brew install --cask microsoft-teams --no-quarantine
success "Microsoft Teams geïnstalleerd"

# Browser
brew install --cask arc
success "Arc Browser geïnstalleerd"

# VPN
brew install --cask nord-vpn
success "Nord VPN geïnstalleerd"

# Remotedesktop/Virtualisatie
brew install --cask vmware-horizon-client
success "VMware Horizon Client geïnstalleerd"

# AI Assistant
brew install --cask claude
success "Claude Desktop geïnstalleerd"

# ============================================================================
# STAP 4: Developer Tools (aanvullend)
# ============================================================================
log "Stap 4: Aanvullende developer tools installeren..."

# Code Editor
brew install --cask visual-studio-code
success "VS Code geïnstalleerd"

# Betere terminal
brew install --cask iterm2
success "iTerm2 geïnstalleerd"

# Window management
brew install --cask rectangle
success "Rectangle (window manager) geïnstalleerd"

# Git UI (optioneel, maar handig)
brew install --cask fork
success "Fork (Git UI) geïnstalleerd"

# Utilities
brew install --cask the-unarchiver
success "The Unarchiver geïnstalleerd"

# Logitech hardware
brew install --cask logi-options-plus
success "Logitech Options+ geïnstalleerd (voor MX Keys & MX Master 3S)"

# Wachtwoordmanager
brew install --cask bitwarden
success "Bitwarden (wachtwoordmanager) geïnstalleerd"

# ============================================================================
# STAP 5: Command-line tools
# ============================================================================
log "Stap 5: Command-line tools installeren..."

# Utilities
brew install wget
brew install curl
brew install tree
brew install htop
success "CLI utilities geïnstalleerd"

# Node (handig voor diverse tools)
brew install node
success "Node.js geïnstalleerd"

# ============================================================================
# STAP 6: macOS Configuratie & Tweaks
# ============================================================================
log "Stap 6: macOS optimalisaties toepassen..."

# Dock optimalisaties
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.5
success "Dock: autohide enabled met snelle animatie"

# Finder optimalisaties
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"  # List view
defaults write com.apple.finder ShowStatusBar -bool true
success "Finder: toon verborgen bestanden & status bar"

# Trackpad optimalisaties
defaults write -g com.apple.trackpad.scaling -float 2.5
defaults write -g com.apple.mouse.scaling -float 2.5
success "Trackpad/Mouse: snelheid verhoogd"

# Mission Control sneller
defaults write com.apple.dock expose-animation-duration -float 0.12
success "Mission Control: snellere animatie"

# Spotlight optimalisatie (sneller indexeren)
defaults write com.apple.spotlight orderedItems -array \
    '{"enabled" = 1;"name" = "APPLICATIONS";}' \
    '{"enabled" = 1;"name" = "SYSTEM_PREFS";}' \
    '{"enabled" = 1;"name" = "DIRECTORIES";}' \
    '{"enabled" = 1;"name" = "PDF";}' \
    '{"enabled" = 0;"name" = "FONTS";}' \
    '{"enabled" = 0;"name" = "DOCUMENTS";}'
success "Spotlight: optimalisatie toegepast"

# Safari optimalisaties
defaults write com.apple.Safari IncludeInternalDebugMenu -bool true
defaults write com.apple.Safari WebKitDeveloperExtrasEnabledPreferenceKey -bool true
success "Safari: developer mode ingeschakeld"

# Screenshot-formaat (PNG is best voor developers)
defaults write com.apple.screencapture type -string "png"
success "Screenshots opslaan als PNG"

# Sneller kopieren naar USB (niet bufferen)
defaults write -g com.apple.desktopservices DSDontWriteNetworkStores -bool true
success "Network drives: sneller schrijven"

# AWDL (Apple Wireless Direct Link) uitschakelen voor betere stabiliteit
log "AWDL uitschakelen..."
sudo defaults write /Library/Preferences/com.apple.airport.bt.plist DisableAWDL -bool true
success "AWDL uitgeschakeld (betere WiFi stabiliteit)"

# ============================================================================
# STAP 7: Java/Maven configuratie
# ============================================================================
log "Stap 7: Java-omgeving configureren..."

# JAVA_HOME toevoegen aan shell config
if ! grep -q "JAVA_HOME" ~/.zshrc; then
    echo '' >> ~/.zshrc
    echo '# Java configuration' >> ~/.zshrc
    echo 'export JAVA_HOME=$(/usr/libexec/java_home -v 21)' >> ~/.zshrc
    echo 'export PATH=$JAVA_HOME/bin:$PATH' >> ~/.zshrc
    success "JAVA_HOME ingesteld in ~/.zshrc"
else
    success "JAVA_HOME was al ingesteld"
fi

# Maven settings (sneller builds door parallel)
mkdir -p ~/.m2
if [ ! -f ~/.m2/settings.xml ]; then
    cat > ~/.m2/settings.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0"
          xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
          xsi:schemaLocation="http://maven.apache.org/SETTINGS/1.0.0 
          http://maven.apache.org/xsd/settings-1.0.0.xsd">
    <profiles>
        <profile>
            <id>default</id>
            <properties>
                <maven.compiler.source>21</maven.compiler.source>
                <maven.compiler.target>21</maven.compiler.target>
            </properties>
        </profile>
    </profiles>
    <activeProfiles>
        <activeProfile>default</activeProfile>
    </activeProfiles>
</settings>
EOF
    success "Maven settings.xml aangemaakt"
fi

# ============================================================================
# STAP 8: Shell-optimalisaties (zsh)
# ============================================================================
log "Stap 8: Shell-optimalisaties..."

# Oh My Zsh installeren (handig voor developers)
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    log "Oh My Zsh installeren..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    success "Oh My Zsh geïnstalleerd"
    
    # Theme naar 'agnoster' (mooi en functioneel)
    sed -i '' 's/ZSH_THEME=.*/ZSH_THEME="agnoster"/' ~/.zshrc
    success "Oh My Zsh theme ingesteld"
else
    success "Oh My Zsh is al geïnstalleerd"
fi

# Handige aliases
if ! grep -q "# Custom aliases" ~/.zshrc; then
    cat >> ~/.zshrc << 'EOF'

# Custom aliases
alias ll='ls -lah'
alias gs='git status'
alias gp='git pull'
alias gc='git commit'
alias ga='git add'
alias java21='export JAVA_HOME=$(/usr/libexec/java_home -v 21)'
alias mvn-clean-build='mvn clean install -DskipTests'
alias docker-clean='docker system prune -a --volumes'
alias reload-shell='source ~/.zshrc'
EOF
    success "Handige aliases toegevoegd"
fi

# ============================================================================
# STAP 9: Veiligheid & Privacy
# ============================================================================
log "Stap 9: Veiligheid & privacy optimalisaties..."

# Firewall inschakelen
sudo defaults write /Library/Preferences/com.apple.alf globalstate -int 1
success "Firewall ingeschakeld"

# Trackpad privacy (geen Analytics)
defaults write -g AppleAnalyticsEnabled -int 0
success "Analytics uitgeschakeld"

# Siri Suggestions privacy
defaults write com.apple.assistant.support 'Siri Data Store Opt-In' -int 0
success "Siri Suggestions: privacy ingesteld"

# ============================================================================
# STAP 11: Catppuccin Thema Installatie
# ============================================================================
log "Stap 11: Catppuccin thema's installeren..."

# Catppuccin voor macOS System (via defaults)
# Downloaden en installeren van Catppuccin Mocha
mkdir -p ~/Library/Colors
curl -fsSL "https://raw.githubusercontent.com/catppuccin/macOS/main/Catppuccin%20Mocha.colorset/Contents/Resources/color.json" \
    -o ~/Library/Colors/Catppuccin-Mocha.json 2>/dev/null || true
success "Catppuccin kleurschema gedownload"

# Catppuccin voor iTerm2
mkdir -p ~/Library/Application\ Support/iTerm2/DynamicProfiles
curl -fsSL "https://raw.githubusercontent.com/catppuccin/iterm/main/colors/Catppuccin%20Mocha.itermcolors" \
    -o ~/Library/Application\ Support/iTerm2/Catppuccin-Mocha.itermcolors 2>/dev/null || true
success "Catppuccin voor iTerm2 gedownload"

# Oh My Zsh Catppuccin installeren
if [ -d "$HOME/.oh-my-zsh" ]; then
    mkdir -p $ZSH_CUSTOM/themes
    curl -fsSL "https://raw.githubusercontent.com/catppuccin/zsh-syntax-highlighting/main/themes/catppuccin_mocha.zsh" \
        -o $ZSH_CUSTOM/themes/catppuccin_mocha.zsh 2>/dev/null || true
    success "Catppuccin syntax highlighting voor Zsh ingesteld"
fi

# VS Code Catppuccin
brew install --cask visual-studio-code 2>/dev/null || true
mkdir -p ~/Library/Application\ Support/Code/User
cat > ~/Library/Application\ Support/Code/User/settings.json << 'EOF'
{
  "workbench.colorTheme": "Catppuccin Mocha",
  "editor.fontFamily": "Menlo, Monaco, 'Courier New'",
  "editor.fontSize": 12,
  "editor.formatOnSave": true,
  "[java]": {
    "editor.defaultFormatter": "redhat.java",
    "editor.formatOnSave": true,
    "editor.codeActionsOnSave": {
      "source.organizeImports": true
    }
  }
}
EOF
success "VS Code Catppuccin thema geconfigureerd"

# Catppuccin voor Arc Browser
# Note: Arc sync je instellingen via je account, dus dit is informatief
cat > ~/catppuccin-arc-setup.txt << 'EOF'
Arc Browser Catppuccin Setup:
1. Open Arc Browser
2. Ga naar Settings → Appearance
3. Search naar "Catppuccin" in de Arc Marketplace
4. Installeer "Catppuccin Mocha" theme
5. Zet het als je standaard theme
EOF
success "Arc Browser setup instructies opgeslagen in ~/catppuccin-arc-setup.txt"

# Catppuccin voor macOS System Appearance (afhankelijk van je voorkeur)
log "Catppuccin voor macOS systeemthema kan handmatig ingesteld worden:"
cat > ~/catppuccin-macos-setup.txt << 'EOF'
macOS System Appearance Catppuccin:
1. System Preferences → Appearance
2. Kies "Dark" (voor Catppuccin Mocha effect)
3. Voor volledige Catppuccin integratie:
   - Bezoek: https://github.com/catppuccin/wallpapers
   - Download een Catppuccin Mocha wallpaper
   - System Preferences → Desktop & Screen Saver → Set als achtergrond

Voor meer opties:
- https://catppuccin.com voor alle thema's
- Catppuccin Mocha is het donkerste (aanbevolen voor developers)
EOF
success "macOS setup instructies opgeslagen in ~/catppuccin-macos-setup.txt"

# Homebrew opschonen
brew cleanup
success "Homebrew opgeschoond"

# Dock herstarten voor wijzigingen
killall Dock 2>/dev/null || true
success "Dock herstart"

# Finder herstarten
killall Finder 2>/dev/null || true
success "Finder herstart"

# ============================================================================
# VOLTOOID!
# ============================================================================
echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║     macOS Setup voltooid! 🎉                           ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════╝${NC}"
echo ""
success "Alle applicaties geïnstalleerd"
success "Alle optimalisaties toegepast"
echo ""
echo -e "${YELLOW}⚠ VOLGENDE STAPPEN:${NC}"
echo "  1. Start je Mac opnieuw op voor alle wijzigingen:"
echo "     ${BLUE}sudo reboot${NC}"
echo ""
echo "  2. Na herstart: check je Java-installatie:"
echo "     ${BLUE}java -version${NC}"
echo ""
echo "  3. Catppuccin Thema's instellen:"
echo "     ${BLUE}cat ~/catppuccin-macos-setup.txt${NC}"
echo "     ${BLUE}cat ~/catppuccin-arc-setup.txt${NC}"
echo ""
echo "  4. iTerm2 configureren:"
echo "     - Open iTerm2 → Preferences → Profiles → Colors"
echo "     - Click 'Color Presets...' → Import → selecteer Catppuccin-Mocha.itermcolors"
echo ""
echo "  5. IntelliJ IDEA starten en configureren:"
echo "     - Zet je JDK in: IntelliJ → Settings → Project Structure"
echo "     - Enable Maven in: Settings → Plugins → Maven"
echo "     - Install 'Catppuccin for JetBrains' via Plugins"
echo ""
echo "  6. Teams troubleshooting (als nodig):"
echo "     - System Preferences → Notifications → Teams settings"
echo "     - Probeer opnieuw inloggen als het spinnert"
echo ""
echo "  7. VMware Horizon configureren met je work-server"
echo ""
echo "  8. Nord VPN: Open en login met je account"
echo ""
echo "  9. Logitech Options+ configureren:"
echo "     - Open Logitech Options+"
echo "     - Zet je MX Master 3S en MX Keys naar voorkeur"
echo ""
echo -e "${BLUE}Veel plezier met je schone macOS setup! 🚀${NC}"
