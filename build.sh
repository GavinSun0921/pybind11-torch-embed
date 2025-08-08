#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
cd "$SCRIPT_DIR"

BUILD_TYPE=Release
CLEAN=0
RUN_AFTER=0
PYTHON_EXEC=""

usage() {
  cat <<EOF
用法: $(basename "$0") [选项]
  --clean              清理 build 目录后再构建
  --debug              使用 Debug 构建类型
  --release            使用 Release 构建类型（默认）
  --run                构建完成后运行 ./build/py_app
  --python <path>      指定 Python 可执行文件（优先于 CONDA_PREFIX）
  -h, --help           显示此帮助

示例:
  ./build.sh --clean --release --run
  ./build.sh --python "$CONDA_PREFIX/bin/python" --debug
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --clean) CLEAN=1; shift;;
    --debug) BUILD_TYPE=Debug; shift;;
    --release) BUILD_TYPE=Release; shift;;
    --run) RUN_AFTER=1; shift;;
    --python) PYTHON_EXEC=${2-}; shift 2;;
    -h|--help) usage; exit 0;;
    *) echo "未知参数: $1"; usage; exit 1;;
  esac
done

if [[ "$CLEAN" == "1" ]]; then
  rm -rf build
fi

CMAKE_ARGS=("-DCMAKE_BUILD_TYPE=${BUILD_TYPE}")

# 优先使用命令行指定的 Python；否则尝试使用已激活的 conda 环境
if [[ -n "$PYTHON_EXEC" ]]; then
  if [[ ! -x "$PYTHON_EXEC" ]]; then
    echo "指定的 Python 不可执行: $PYTHON_EXEC" >&2
    exit 1
  fi
  PY_PREFIX=$(cd "$(dirname "$PYTHON_EXEC")/.." && pwd)
  CMAKE_ARGS+=("-DPython3_ROOT_DIR=${PY_PREFIX}" "-DPython3_EXECUTABLE=${PYTHON_EXEC}")
  echo "使用指定的 Python: ${PYTHON_EXEC}"
elif [[ -n "${CONDA_PREFIX-}" ]]; then
  CMAKE_ARGS+=("-DPython3_ROOT_DIR=${CONDA_PREFIX}" "-DPython3_EXECUTABLE=${CONDA_PREFIX}/bin/python")
  echo "检测到 CONDA_PREFIX，使用: ${CONDA_PREFIX}/bin/python"
else
  echo "未显式指定 Python，且未检测到 CONDA_PREFIX，将由 CMake 自动发现系统 Python。"
fi

cmake -S . -B build "${CMAKE_ARGS[@]}"
cmake --build build -j

if [[ "$RUN_AFTER" == "1" ]]; then
  echo "运行: ./build/py_app"
  ./build/py_app
fi
