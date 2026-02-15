#!/usr/bin/env bash
set -e

BASE="/mnt/usb/dashboard/current"
DASH="$BASE/dashboard"

echo "=== 安裝線上更新模組 ==="

mkdir -p "$DASH"

echo "建立 update_page.py"

cat > "$DASH/update_page.py" <<'PYEOF'
import streamlit as st
import os
import subprocess
from pathlib import Path

RELEASE_DIR = "/mnt/usb/releases"

st.title("🔄 系統更新")

uploaded_file = st.file_uploader("上傳新版 zip", type=["zip"])

if uploaded_file is not None:
    save_path = Path(RELEASE_DIR) / uploaded_file.name
    
    with open(save_path, "wb") as f:
        f.write(uploaded_file.getbuffer())

    st.success(f"已上傳到 {save_path}")

    if st.button("🚀 立即更新"):
        subprocess.run(["bash", "/mnt/usb/upgrade_latest.sh"])
        subprocess.run(["sudo", "systemctl", "restart", "menu-dashboard.service"])
        st.success("更新完成，請重新整理頁面")
PYEOF

echo "修改 dashboard.py"

if ! grep -q "系統更新" "$DASH/dashboard.py"; then
    sed -i '1i import update_page' "$DASH/dashboard.py"

    cat >> "$DASH/dashboard.py" <<'PYEOF'

page = st.sidebar.selectbox(
    "選擇功能",
    ["主畫面", "系統更新"]
)

if page == "系統更新":
    import update_page
    st.stop()
PYEOF
fi

echo "重啟服務"
sudo systemctl restart menu-dashboard.service

echo "✅ 安裝完成"
echo "請打開瀏覽器 http://你的IP:8501"
