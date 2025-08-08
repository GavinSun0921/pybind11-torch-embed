#include <pybind11/embed.h>
#include <pybind11/numpy.h>
#include <pybind11/stl.h>
#include <memory>
#include <string>
#include <cstdio>

namespace py = pybind11;

// 进程级 Python 解释器生命周期守卫（确保初始化与释放）
class PyRuntimeGuard {
public:
  PyRuntimeGuard() { py::initialize_interpreter(); }
  ~PyRuntimeGuard() { py::finalize_interpreter(); }
};

// 轻量 C++ API：嵌入 Python，并从模块 `py/algo.py` 调用 `infer` 函数
class PyAlgoApiImpl {
public:
  PyAlgoApiImpl() {
    // 确保解释器在进程内只被初始化一次
    static PyRuntimeGuard guard;

    // 将工程的 `py/` 目录加入 Python 模块搜索路径
    py::module sys = py::module::import("sys");
    py::list sys_path = sys.attr("path");
    // `MODULE_DIR` 由 CMake 定义，指向 `py` 目录
    sys_path.append(py::str(MODULE_DIR));

    // 只导入一次 Python 模块与函数句柄
    pyAlgoModule = py::module::import("algo");
    pyInferFunc = pyAlgoModule.attr("infer");
  }

  // 示例：输入 `std::vector<float>`，返回 `std::vector<float>`
  std::vector<float> infer(const std::vector<float>& input) {
    py::gil_scoped_acquire gil;
    py::array_t<float> np_in(input.size(), input.data());
    py::object result_obj = pyInferFunc(np_in);
    // 期望返回 NumPy 数组
    py::array_t<float> np_out = result_obj.cast<py::array_t<float>>();
    std::vector<float> output(np_out.size());
    std::memcpy(output.data(), np_out.data(), np_out.size() * sizeof(float));
    return output;
  }

private:
  py::object pyAlgoModule;
  py::object pyInferFunc;
};

// 简单门面（PImpl），便于将来封装为库使用
class PyAlgoApi {
public:
  PyAlgoApi(): impl(std::make_shared<PyAlgoApiImpl>()) {}
  std::vector<float> infer(const std::vector<float>& input) { return impl->infer(input); }

private:
  std::shared_ptr<PyAlgoApiImpl> impl;
};

// 提供一个小型示例给可执行程序调用
int run_demo() {
  PyAlgoApi api;
  std::vector<float> x{1.f, 2.f, 3.f};
  auto y = api.infer(x);
  for (auto v : y) {
    printf("%f ", v);
  }
  printf("\n");
  return 0;
}


