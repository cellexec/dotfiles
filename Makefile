# ============================================
# ===           dotfiles tools             ===
# ============================================

# Architecture detection
ARCH := $(shell uname -m)
ifeq ($(ARCH),x86_64)
    PLATFORM_ARCH := amd64
    BINARY_ARCH := x86_64
else ifeq ($(ARCH),aarch64)
    PLATFORM_ARCH := arm64
    BINARY_ARCH := arm64
else
    $(error Unsupported architecture: $(ARCH))
endif

# Directories
DOTFILES_DIR := $(shell pwd)
BIN_DIR := $(HOME)/.local/bin
TEMP_DIR := $(DOTFILES_DIR)/.temp

# Versions
NVIM_VERSION := latest
FZF_VERSION := 0.61.3
K9S_VERSION := 0.50.6
GLAB_VERSION := 1.62.0
FLUX_VERSION := 2.5.1
KIND_VERSION := 0.28.0

# URLs
NVIM_URL := https://github.com/neovim/neovim/releases/$(NVIM_VERSION)/download/nvim-linux-$(BINARY_ARCH).tar.gz
FZF_URL := https://github.com/junegunn/fzf/releases/download/v$(FZF_VERSION)/fzf-$(FZF_VERSION)-linux_$(PLATFORM_ARCH).tar.gz
K9S_URL := https://github.com/derailed/k9s/releases/download/v$(K9S_VERSION)/k9s_Linux_$(PLATFORM_ARCH).tar.gz
GLAB_URL := https://gitlab.com/gitlab-org/cli/-/releases/v$(GLAB_VERSION)/downloads/glab_$(GLAB_VERSION)_linux_$(PLATFORM_ARCH).tar.gz
FLUX_URL := https://github.com/fluxcd/flux2/releases/download/v$(FLUX_VERSION)/flux_$(FLUX_VERSION)_linux_$(PLATFORM_ARCH).tar.gz
KIND_URL := https://kind.sigs.k8s.io/dl/v$(KIND_VERSION)/kind-linux-$(PLATFORM_ARCH)
HACK_FONT_URL := https://github.com/ryanoasis/nerd-fonts/releases/download/v3.1.1/Hack.zip

# Fonts
FONTS_DIR := $(HOME)/.local/share/fonts

# ─── Targets ────────────────────────────────────────────
.PHONY: all essentials nvim fzf tmux k9s flux kind glab fonts clean help

all: essentials nvim fzf tmux fonts
	@echo "\n✅ All core tools installed."
	@echo "Optional: make k9s | make flux | make kind | make glab"

help:
	@echo "Usage: make <target>"
	@echo ""
	@echo "Core:"
	@echo "  all          Install essentials + nvim + fzf + tmux + fonts"
	@echo "  essentials   Install build-essential, ripgrep, curl, nodejs"
	@echo "  nvim         Install Neovim"
	@echo "  fzf          Install fzf"
	@echo "  tmux         Install tmux + TPM"
	@echo "  fonts        Install Hack Nerd Font"
	@echo ""
	@echo "Kubernetes:"
	@echo "  k9s          Install k9s"
	@echo "  flux         Install Flux CLI"
	@echo "  kind         Install Kind"
	@echo ""
	@echo "Other:"
	@echo "  glab         Install GitLab CLI"
	@echo "  clean        Remove temp files"

# ─── Essentials ─────────────────────────────────────────
essentials:
	@echo "\n🔧 Checking prerequisites..."
	@for pkg in build-essential ripgrep curl tar nodejs npm unzip fontconfig; do \
		if ! dpkg -s $$pkg >/dev/null 2>&1; then \
			echo "  📦 Installing $$pkg..."; \
			sudo apt-get update -qq && sudo apt-get install -y -qq $$pkg; \
		else \
			echo "  ✅ $$pkg"; \
		fi; \
	done

# ─── Neovim ─────────────────────────────────────────────
nvim:
	@echo "\n🔧 Installing Neovim..."
	@mkdir -p $(TEMP_DIR) $(BIN_DIR)
	@curl -sL $(NVIM_URL) -o $(TEMP_DIR)/nvim.tar.gz
	@rm -rf $(TEMP_DIR)/nvim
	@mkdir -p $(TEMP_DIR)/nvim
	@tar -xzf $(TEMP_DIR)/nvim.tar.gz -C $(TEMP_DIR)/nvim
	@rm -rf $(BIN_DIR)/nvim-app
	@mv $(TEMP_DIR)/nvim/nvim-linux-$(BINARY_ARCH) $(BIN_DIR)/nvim-app 2>/dev/null || \
		mv $(TEMP_DIR)/nvim/nvim-$(BINARY_ARCH) $(BIN_DIR)/nvim-app
	@ln -snf $(BIN_DIR)/nvim-app/bin/nvim $(BIN_DIR)/nvim
	@echo "  ✅ Neovim → $(BIN_DIR)/nvim"

# ─── fzf ────────────────────────────────────────────────
fzf:
	@echo "\n🔧 Installing fzf..."
	@mkdir -p $(TEMP_DIR) $(BIN_DIR)
	@curl -sL $(FZF_URL) -o $(TEMP_DIR)/fzf.tar.gz
	@tar -xzf $(TEMP_DIR)/fzf.tar.gz -C $(TEMP_DIR)
	@mv $(TEMP_DIR)/fzf $(BIN_DIR)/fzf
	@chmod +x $(BIN_DIR)/fzf
	@echo "  ✅ fzf → $(BIN_DIR)/fzf"

# ─── tmux ───────────────────────────────────────────────
tmux:
	@echo "\n🔧 Installing tmux..."
	@if ! command -v tmux >/dev/null 2>&1; then \
		sudo apt-get update -qq && sudo apt-get install -y -qq tmux; \
	else \
		echo "  ✅ tmux already installed"; \
	fi
	@if [ ! -d "$(HOME)/.tmux/plugins/tpm" ]; then \
		echo "  📦 Installing TPM..."; \
		git clone --quiet https://github.com/tmux-plugins/tpm $(HOME)/.tmux/plugins/tpm; \
	else \
		echo "  ✅ TPM already installed"; \
	fi

# ─── k9s ────────────────────────────────────────────────
k9s:
	@echo "\n🔧 Installing k9s..."
	@mkdir -p $(TEMP_DIR) $(BIN_DIR)
	@curl -sL $(K9S_URL) -o $(TEMP_DIR)/k9s.tar.gz
	@rm -rf $(TEMP_DIR)/k9s
	@mkdir -p $(TEMP_DIR)/k9s
	@tar -xzf $(TEMP_DIR)/k9s.tar.gz -C $(TEMP_DIR)/k9s
	@mv $(TEMP_DIR)/k9s/k9s $(BIN_DIR)/k9s
	@chmod +x $(BIN_DIR)/k9s
	@echo "  ✅ k9s → $(BIN_DIR)/k9s"

# ─── Flux CLI ───────────────────────────────────────────
flux:
	@echo "\n🔧 Installing Flux CLI..."
	@mkdir -p $(TEMP_DIR) $(BIN_DIR)
	@curl -sL $(FLUX_URL) -o $(TEMP_DIR)/flux.tar.gz
	@rm -rf $(TEMP_DIR)/flux
	@mkdir -p $(TEMP_DIR)/flux
	@tar -xzf $(TEMP_DIR)/flux.tar.gz -C $(TEMP_DIR)/flux
	@mv $(TEMP_DIR)/flux/flux $(BIN_DIR)/flux
	@chmod +x $(BIN_DIR)/flux
	@echo "  ✅ flux → $(BIN_DIR)/flux"

# ─── Kind ───────────────────────────────────────────────
kind:
	@echo "\n🔧 Installing Kind..."
	@mkdir -p $(BIN_DIR)
	@curl -sL $(KIND_URL) -o $(BIN_DIR)/kind
	@chmod +x $(BIN_DIR)/kind
	@echo "  ✅ kind → $(BIN_DIR)/kind"

# ─── GitLab CLI ─────────────────────────────────────────
glab:
	@echo "\n🔧 Installing glab..."
	@mkdir -p $(TEMP_DIR) $(BIN_DIR)
	@curl -sL $(GLAB_URL) -o $(TEMP_DIR)/glab.tar.gz
	@rm -rf $(TEMP_DIR)/glab
	@mkdir -p $(TEMP_DIR)/glab
	@tar -xzf $(TEMP_DIR)/glab.tar.gz -C $(TEMP_DIR)/glab
	@mv $(TEMP_DIR)/glab/bin/glab $(BIN_DIR)/glab
	@chmod +x $(BIN_DIR)/glab
	@echo "  ✅ glab → $(BIN_DIR)/glab"

# ─── Fonts ──────────────────────────────────────────────
fonts:
	@echo "\n🔧 Installing Hack Nerd Font..."
	@mkdir -p $(FONTS_DIR) $(TEMP_DIR)
	@curl -sLo $(TEMP_DIR)/Hack.zip $(HACK_FONT_URL)
	@unzip -qo $(TEMP_DIR)/Hack.zip -d $(FONTS_DIR)
	@fc-cache -f >/dev/null 2>&1
	@echo "  ✅ Hack Nerd Font → $(FONTS_DIR)"

# ─── Clean ──────────────────────────────────────────────
clean:
	@echo "\n🧹 Cleaning temp files..."
	@rm -rf $(TEMP_DIR)
	@echo "  ✅ Done"
