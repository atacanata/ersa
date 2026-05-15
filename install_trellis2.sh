#!/usr/bin/env bash
# TRELLIS.2 otomatik kurulum betiği
#
# Kullanım (source edilerek çalıştırılmalı, çünkü `conda activate` çağırıyor):
#     . ./install_trellis2.sh --all                # her şeyi yap
#     . ./install_trellis2.sh --check              # sadece ön koşulları kontrol et
#     . ./install_trellis2.sh --eigen              # eigen submodule'ünü doldur
#     . ./install_trellis2.sh --deps               # bağımlılıkları + yeni conda env kur
#     . ./install_trellis2.sh --weights            # önceden eğitilmiş ağırlıkları indir
#
# Çoklu bayrak desteklenir, örn: . ./install_trellis2.sh --eigen --deps

set -u

DO_CHECK=0
DO_EIGEN=0
DO_DEPS=0
DO_WEIGHTS=0

usage() {
    cat <<'EOF'
TRELLIS.2 kurulum yardımcısı

Kullanım: . ./install_trellis2.sh [BAYRAKLAR]

  --all       Tüm adımları çalıştır (check + eigen + deps + weights)
  --check     Ön koşulları kontrol et (Linux, nvidia-smi, conda, CUDA)
  --eigen     o-voxel/third_party/eigen submodule'ünü klonla
  --deps      Yeni conda env ('trellis2') + tüm bağımlılıkları kur
  --weights   microsoft/TRELLIS.2-4B ağırlıklarını HuggingFace'ten indir
  -h, --help  Bu yardımı göster

NOT: setup.sh `conda activate` çağırdığı için bu betik de SOURCE edilmeli:
     . ./install_trellis2.sh --all     (NOT: ./install_trellis2.sh DEĞİL)
EOF
}

# Sourced edilip edilmediğini tespit et — conda activate için kritik
(return 0 2>/dev/null) && SOURCED=1 || SOURCED=0

if [ "$#" -eq 0 ]; then
    usage
    [ "$SOURCED" -eq 1 ] && return 0 || exit 0
fi

while [ "$#" -gt 0 ]; do
    case "$1" in
        --all)     DO_CHECK=1; DO_EIGEN=1; DO_DEPS=1; DO_WEIGHTS=1 ;;
        --check)   DO_CHECK=1 ;;
        --eigen)   DO_EIGEN=1 ;;
        --deps)    DO_DEPS=1 ;;
        --weights) DO_WEIGHTS=1 ;;
        -h|--help) usage; [ "$SOURCED" -eq 1 ] && return 0 || exit 0 ;;
        *) echo "Bilinmeyen bayrak: $1"; usage; [ "$SOURCED" -eq 1 ] && return 1 || exit 1 ;;
    esac
    shift
done

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
TRELLIS_DIR="$REPO_ROOT/TRELLIS.2"
EIGEN_DIR="$TRELLIS_DIR/o-voxel/third_party/eigen"

if [ ! -d "$TRELLIS_DIR" ]; then
    echo "HATA: $TRELLIS_DIR bulunamadı. Bu betik ersa repo kökünden çalıştırılmalı."
    [ "$SOURCED" -eq 1 ] && return 1 || exit 1
fi

# --- 1) Ön koşullar ---
if [ "$DO_CHECK" -eq 1 ] || [ "$DO_DEPS" -eq 1 ]; then
    echo "==> Ön koşullar kontrol ediliyor"
    if [ "$(uname -s)" != "Linux" ]; then
        echo "  UYARI: Linux dışı sistem (TRELLIS.2 yalnızca Linux'ta test edilmiş)"
    fi
    if command -v nvidia-smi >/dev/null 2>&1; then
        echo "  [OK] nvidia-smi mevcut"
        nvidia-smi --query-gpu=name,memory.total --format=csv,noheader 2>/dev/null | head -3 | sed 's/^/       /'
    else
        echo "  [HATA] nvidia-smi yok. CUDA destekli GPU gerekli (en az 24 GB VRAM)."
        [ "$DO_DEPS" -eq 1 ] && { [ "$SOURCED" -eq 1 ] && return 1 || exit 1; }
    fi
    if command -v conda >/dev/null 2>&1; then
        echo "  [OK] conda: $(conda --version)"
    else
        echo "  [HATA] conda bulunamadı. https://docs.anaconda.com/miniconda/install/"
        [ "$DO_DEPS" -eq 1 ] && { [ "$SOURCED" -eq 1 ] && return 1 || exit 1; }
    fi
    if command -v nvcc >/dev/null 2>&1; then
        echo "  [OK] $(nvcc --version | grep release)"
    else
        echo "  [UYARI] nvcc yok. CUDA Toolkit 12.4 önerilir. CUDA_HOME ayarlamak gerekebilir."
    fi
fi

# --- 2) Eigen submodule ---
if [ "$DO_EIGEN" -eq 1 ]; then
    echo "==> Eigen submodule kontrol ediliyor: $EIGEN_DIR"
    if [ -f "$EIGEN_DIR/Eigen/Core" ] || [ -f "$EIGEN_DIR/CMakeLists.txt" ]; then
        echo "  [OK] Eigen zaten mevcut, atlanıyor"
    else
        echo "  Eigen klonlanıyor (gitlab.com/libeigen/eigen)..."
        mkdir -p "$(dirname "$EIGEN_DIR")"
        # Boş klasör varsa önce kaldır (git clone boş olmayan dizinde çalışır ama git temizliği için sileyim)
        rmdir "$EIGEN_DIR" 2>/dev/null || true
        if git clone --depth 1 https://gitlab.com/libeigen/eigen.git "$EIGEN_DIR"; then
            echo "  [OK] Eigen klonlandı"
        else
            echo "  [HATA] Eigen klonlanamadı. İnternet erişimini kontrol et."
            [ "$SOURCED" -eq 1 ] && return 1 || exit 1
        fi
    fi
fi

# --- 3) Bağımlılıklar (setup.sh) ---
if [ "$DO_DEPS" -eq 1 ]; then
    echo "==> Bağımlılıklar kuruluyor (setup.sh)"
    if [ "$SOURCED" -ne 1 ]; then
        echo "  [HATA] Bu adım conda activate çağıracak — betik SOURCE edilmeli."
        echo "         Şunu çalıştır:  . ./install_trellis2.sh --deps"
        exit 1
    fi
    pushd "$TRELLIS_DIR" >/dev/null
    # conda komutlarının subshell yerine mevcut shell'de çalışması için
    eval "$(conda shell.bash hook)" 2>/dev/null || true
    # setup.sh tüm bayraklarla:
    . ./setup.sh --new-env --basic --flash-attn --nvdiffrast --nvdiffrec --cumesh --o-voxel --flexgemm
    popd >/dev/null
    echo "  [OK] setup.sh tamamlandı. Mevcut conda env: ${CONDA_DEFAULT_ENV:-?}"
fi

# --- 4) Önceden eğitilmiş ağırlıklar ---
if [ "$DO_WEIGHTS" -eq 1 ]; then
    echo "==> TRELLIS.2-4B ağırlıkları indiriliyor"
    if ! command -v huggingface-cli >/dev/null 2>&1; then
        echo "  huggingface_hub yüklü değil, pip ile kuruluyor..."
        pip install -q huggingface_hub || {
            echo "  [HATA] huggingface_hub kurulamadı"
            [ "$SOURCED" -eq 1 ] && return 1 || exit 1
        }
    fi
    # ~/.cache/huggingface/hub içine cache'ler
    huggingface-cli download microsoft/TRELLIS.2-4B \
        --repo-type model \
        --resume-download \
        || {
            echo "  [HATA] Ağırlık indirilemedi. HF token gerekiyor olabilir: huggingface-cli login"
            [ "$SOURCED" -eq 1 ] && return 1 || exit 1
        }
    echo "  [OK] Ağırlıklar HuggingFace cache'ine indirildi"
fi

echo ""
echo "==> Bitti. Çalıştırmak için:"
echo "    cd TRELLIS.2"
echo "    conda activate trellis2"
echo "    python example.py     # tek görselden 3D model"
echo "    python app.py         # Gradio web demosu"
