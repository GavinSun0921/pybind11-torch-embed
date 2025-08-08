import os
import torch
import numpy as np


def _select_device() -> torch.device:
    if torch.cuda.is_available():
        return torch.device("cuda")
    return torch.device("cpu")


@torch.inference_mode()
def infer(x_np: np.ndarray) -> np.ndarray:
    """
    极简示例：在选择的设备上计算 y = 2 * x，并以 NumPy 返回到主机。
    接受 float32 的 NumPy 数组，返回 float32 的 NumPy 数组。
    """
    assert x_np.dtype == np.float32, "期望 float32 输入"
    device = _select_device()
    x = torch.from_numpy(x_np).to(device)
    y = 2.0 * x
    return y.to("cpu").numpy()


if __name__ == "__main__":
    x = np.array([1.0, 2.0, 3.0], dtype=np.float32)
    y = infer(x)
    print(y)