#pragma once

#include <vector>

// 对 Python 接口的 C++ 包装
class PyAlgoApi {
public:
  PyAlgoApi();
  ~PyAlgoApi();
  std::vector<float> infer(const std::vector<float>& input);

private:
  struct Impl;
  Impl* implPtr;
};


