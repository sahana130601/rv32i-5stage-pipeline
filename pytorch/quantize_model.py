from pathlib import Path

import numpy as np
import torch

from train_mnist import MnistLinearModel


PROJECT_ROOT = Path(__file__).resolve().parent.parent
MODEL_PATH = PROJECT_ROOT / "models" / "mnist_linear.pth"
EXPORT_DIR = PROJECT_ROOT / "verification" / "reference_data"

EXPORT_DIR.mkdir(parents=True, exist_ok=True)


def quantize_weights(weights):
    weights = weights.detach().cpu().numpy()

    max_abs = np.max(np.abs(weights))

    if max_abs == 0:
        scale = 1.0
    else:
        scale = max_abs / 127.0

    weights_int8 = np.round(weights / scale)
    weights_int8 = np.clip(weights_int8, -128, 127).astype(np.int8)

    return weights_int8, scale


def write_int8_hex(filename, values):
    with open(filename, "w") as f:
        for value in values.flatten():
            f.write(f"{int(value) & 0xFF:02X}\n")


def write_int32_hex(filename, values):
    with open(filename, "w") as f:
        for value in values.flatten():
            f.write(f"{int(value) & 0xFFFFFFFF:08X}\n")


def main():
    model = MnistLinearModel()

    model.load_state_dict(
        torch.load(
            MODEL_PATH,
            map_location="cpu"
        )
    )

    model.eval()

    layer = model.classifier

    weights_int8, weight_scale = quantize_weights(layer.weight)

    # Input pixels will later be represented in range 0..127
    input_scale = 1.0 / 127.0

    # Bias must use the same scale as the MAC accumulation
    accumulator_scale = input_scale * weight_scale

    biases = layer.bias.detach().cpu().numpy()
    biases_int32 = np.round(
        biases / accumulator_scale
    ).astype(np.int32)

    write_int8_hex(
        EXPORT_DIR / "mnist_weights_int8.hex",
        weights_int8
    )

    write_int32_hex(
        EXPORT_DIR / "mnist_bias_int32.hex",
        biases_int32
    )

    with open(EXPORT_DIR / "quantization_scales.txt", "w") as f:
        f.write(f"input_scale={input_scale}\n")
        f.write(f"weight_scale={weight_scale}\n")
        f.write(f"accumulator_scale={accumulator_scale}\n")

    print("Quantization complete")
    print()
    print("Weight shape:", weights_int8.shape)
    print("Bias shape:", biases_int32.shape)
    print("Weight range:", weights_int8.min(), "to", weights_int8.max())
    print("Weight scale:", weight_scale)
    print("Input scale:", input_scale)
    print("Accumulator scale:", accumulator_scale)
    print()
    print("Files generated:")
    print(EXPORT_DIR / "mnist_weights_int8.hex")
    print(EXPORT_DIR / "mnist_bias_int32.hex")


if __name__ == "__main__":
    main()