cmake_minimum_required(VERSION 3.18)
project(pybind11_embed_example LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 使用子模块方式引入 pybind11（请确保已执行 git submodule 命令获取 extern/pybind11）
add_subdirectory(extern/pybind11)

# 查找 Python 头文件与库（需要解释器与开发组件）。
# 如果检测到已激活的 conda 环境，则优先使用该环境的 Python。
if(DEFINED ENV{CONDA_PREFIX})
  set(Python3_ROOT_DIR $ENV{CONDA_PREFIX})
  set(Python3_EXECUTABLE $ENV{CONDA_PREFIX}/bin/python)
endif()

# 在激活的 conda 环境中进行构建时，通常会自动指向该环境的 Python。
find_package(Python3 COMPONENTS Interpreter Development REQUIRED)

add_library(py_algo_api
  src/py_algo_api.cpp
)
target_include_directories(py_algo_api PUBLIC src)
target_link_libraries(py_algo_api PUBLIC pybind11::embed)
target_compile_definitions(py_algo_api PRIVATE MODULE_DIR="${CMAKE_SOURCE_DIR}/py")

add_executable(py_app
  src/main.cpp
)
target_link_libraries(py_app PRIVATE py_algo_api)

# 在 macOS 上，Python 的 @rpath 由 pybind11 处理；
# 运行时请确保在已激活的正确 conda 环境下启动可执行程序。

