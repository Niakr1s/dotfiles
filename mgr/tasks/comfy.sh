#!/usr/bin/env bash
set -e


BASE_DIR="$HOME/comfy"
COMFY_DIR="$BASE_DIR/ComfyUI"
MODELS_SRC="${1:-$HOME/models}"
COMFY_MODELS="$COMFY_DIR/models"

# 1. Install ComfyUI (skip if already installed)
if [ ! -d "$COMFY_DIR" ]; then
  echo "y" | comfy --workspace="$BASE_DIR" install --fast-deps --nvidia
fi

# 2. Configure comfy-cli project workspace (creates inputs/, outputs/, workflows/)
comfy setup --where local --project-dir "$BASE_DIR" -y

# 3. Symlink external models directory
if [ -d "$MODELS_SRC" ] && [ ! -L "$COMFY_MODELS" ]; then
  rm -rf "$COMFY_MODELS"
  ln -sfn "$MODELS_SRC" "$COMFY_MODELS"
fi

# 4. Link singular ComfyUI folders -> plural ~/comfy/ project folders
mkdir -p "$BASE_DIR/inputs" "$BASE_DIR/outputs" "$BASE_DIR/workflows" "$BASE_DIR/snapshots"
mkdir -p "$COMFY_DIR/user/default" "$COMFY_DIR/user/__manager"

declare -A DIR_MAP=(
  ["input"]="inputs"
  ["output"]="outputs"
)

for src_name in "${!DIR_MAP[@]}"; do
  dst_name="${DIR_MAP[$src_name]}"
  if [ -d "$COMFY_DIR/$src_name" ] && [ ! -L "$COMFY_DIR/$src_name" ]; then
    cp -rn "$COMFY_DIR/$src_name/." "$BASE_DIR/$dst_name/" 2>/dev/null || true
    rm -rf "$COMFY_DIR/$src_name"
  fi
  ln -sfn "$BASE_DIR/$dst_name" "$COMFY_DIR/$src_name"
done

# 5. Link workflows and manager snapshots
declare -A USER_DIR_MAP=(
  ["user/default/workflows"]="workflows"
  ["user/__manager/snapshots"]="snapshots"
)

for rel_src in "${!USER_DIR_MAP[@]}"; do
  dst_name="${USER_DIR_MAP[$rel_src]}"
  full_src="$COMFY_DIR/$rel_src"
  if [ -d "$full_src" ] && [ ! -L "$full_src" ]; then
    cp -rn "$full_src/." "$BASE_DIR/$dst_name/" 2>/dev/null || true
    rm -rf "$full_src"
  fi
  ln -sfn "$BASE_DIR/$dst_name" "$full_src"
done
