# pybind11-torch-embed (PyTorch + conda)

使用 pybind11 在 C++ 中嵌入 Python，并在已激活的 conda 环境中调用基于 PyTorch/CUDA 的推理函数的最小示例。

### 特性
- **pybind11 子模块**：通过 `extern/pybind11` 引入（`stable` 分支）
- **嵌入式运行**：使用 `pybind11::embed` 在 C++ 进程内启动 Python 解释器
- **与 NumPy 互操作**：演示 `std::vector<float>` ↔ NumPy 数组的传递
- **PyTorch/CUDA**：Python 端在 GPU 可用时自动使用 CUDA
- **conda 友好**：优先选择已激活的 conda 环境中的 Python（构建与运行都需在激活的环境内）

### 目录结构
- `src/py_algo_api.cpp`：C++ 封装，初始化 Python，导入 `py/algo.py` 并调用 `infer`
- `src/main.cpp`：可执行程序入口，调用示例 `run_demo()`
- `py/algo.py`：Python 推理示例，`y = 2 * x`，支持 CUDA
- `extern/pybind11/`：pybind11 子模块
- `CMakeLists.txt`：CMake 配置（使用子模块、优先 CONDA_PREFIX）

### 先决条件
- 已安装并可正常使用的 conda 环境，且已安装：
  - `python`、`numpy`、`pytorch`（以及 `pytorch-cuda`/CUDA 驱动，如需 GPU）
- CMake ≥ 3.18、C++17 编译器

### 克隆与子模块
```bash
# 克隆仓库
git clone https://github.com/GavinSun0921/pybind11-torch-embed.git
cd pybind11-torch-embed

# 初始化/更新子模块
git submodule update --init --recursive
```

### 构建与运行（在已激活的 conda 环境中）
```bash
# 方式 A：一键脚本（推荐）
# 激活你的 conda 环境后：
./build.sh --clean --release --run

# 方式 B：手动
conda activate <your-env>
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
./build/py_app
```

如需显式指定 conda 的 Python，可在配置时传入：
```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
  -DPython3_ROOT_DIR="$CONDA_PREFIX" \
  -DPython3_EXECUTABLE="$CONDA_PREFIX/bin/python"
```

或直接在脚本中指定：
```bash
./build.sh --python "$CONDA_PREFIX/bin/python" --release --run
```

### 自定义与扩展
- C++ 侧对外暴露类（在 `src/py_algo_api.cpp` 内部）：
  - `PyAlgoApi::infer(const std::vector<float>&)`
- Python 侧函数（见 `py/algo.py`）：
  - `infer(x_np: np.ndarray) -> np.ndarray`（要求/返回均为 `float32` 的 NumPy 数组）
- 你可以替换/扩展 `py/algo.py` 中的逻辑为自己的模型推理（例如加载权重、预后处理等），只需保持接口一致或同步修改 C++ 调用端。

### 常见问题（FAQ）
- 报错 `ModuleNotFoundError: No module named 'torch'`
  - 确保构建与运行都在已激活的、可 `import torch` 的 conda 环境里
  - 若曾在未激活环境下配置过，先清理并重新配置：`rm -rf build && cmake -S . -B build ...`
  - 可检查 `build/CMakeCache.txt` 中 `Python3_EXECUTABLE` 是否指向 `$CONDA_PREFIX/bin/python`
- macOS 运行注意
  - 请从激活的终端运行可执行程序，以确保 Python 与动态库路径正确

### 许可证
- 本仓库示例代码可按你的项目需要自定义；pybind11 遵循其自身的开源许可证（见 `extern/pybind11`）。
