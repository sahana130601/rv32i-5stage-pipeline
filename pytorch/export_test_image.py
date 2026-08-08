from pathlib import Path

import numpy as np
import torch
from torchvision import datasets, transforms

from train_mnist import MnistLinearModel


PROJECT_ROOT = Path(__file__).resolve().parent.parent

MODEL_PATH = PROJECT_ROOT / "models" / "mnist_linear.pth"
EXPORT_DIR = PROJECT_ROOT / "verification" / "reference_data"

EXPORT_DIR.mkdir(parents=True, exist_ok=True)


# ---------------------------------------------------
# Load trained model
# ---------------------------------------------------

model = MnistLinearModel()

model.load_state_dict(
    torch.load(
        MODEL_PATH,
        map_location="cpu"
    )
)

model.eval()

layer = model.classifier


# ---------------------------------------------------
# Load one real MNIST test image
# ---------------------------------------------------

test_dataset = datasets.MNIST(
    root=PROJECT_ROOT / "data",
    train=False,
    download=True,
    transform=transforms.ToTensor()
)

image, actual_label = test_dataset[0]

pixels_float = image.view(-1).numpy()


# ---------------------------------------------------
# Quantize input image
#
# Original pixels: 0.0 ... 1.0
# Hardware pixels: 0 ... 127
# ---------------------------------------------------

INPUT_SCALE = 1.0 / 127.0

pixels_int8 = np.round(
    pixels_float / INPUT_SCALE
)

pixels_int8 = np.clip(
    pixels_int8,
    0,
    127
).astype(np.int8)


# ---------------------------------------------------
# Quantize weights
# ---------------------------------------------------

weights_float = layer.weight.detach().cpu().numpy()

max_weight = np.max(np.abs(weights_float))

WEIGHT_SCALE = max_weight / 127.0

weights_int8 = np.round(
    weights_float / WEIGHT_SCALE
)

weights_int8 = np.clip(
    weights_int8,
    -128,
    127
).astype(np.int8)


# ---------------------------------------------------
# Quantize biases
#
# MAC result scale:
#
# input_scale × weight_scale
# ---------------------------------------------------

ACCUMULATOR_SCALE = INPUT_SCALE * WEIGHT_SCALE

bias_float = layer.bias.detach().cpu().numpy()

bias_int32 = np.round(
    bias_float / ACCUMULATOR_SCALE
).astype(np.int32)


# ---------------------------------------------------
# Integer inference
# This is the operation Verilog will eventually perform
# ---------------------------------------------------

scores = (
    weights_int8.astype(np.int32)
    @ pixels_int8.astype(np.int32)
) + bias_int32


predicted_digit = int(np.argmax(scores))


# ---------------------------------------------------
# Export test image
# ---------------------------------------------------

image_hex_file = EXPORT_DIR / "test_image_int8.hex"

with open(image_hex_file, "w") as file:
    for pixel in pixels_int8:
        file.write(f"{int(pixel) & 0xFF:02X}\n")


# ---------------------------------------------------
# Export expected output
# ---------------------------------------------------

expected_file = EXPORT_DIR / "expected_output.txt"

with open(expected_file, "w") as file:
    file.write(f"actual_label={actual_label}\n")
    file.write(f"predicted_digit={predicted_digit}\n")

    for digit, score in enumerate(scores):
        file.write(
            f"score_{digit}={int(score)}\n"
        )


# ---------------------------------------------------
# Display results
# ---------------------------------------------------

print("Actual MNIST label:", actual_label)
print("Quantized prediction:", predicted_digit)

print("\nInteger scores:")

for digit, score in enumerate(scores):
    print(
        f"Digit {digit}: {int(score)}"
    )

print()
print("Test image exported to:")
print(image_hex_file)

print()
print("Expected output exported to:")
print(expected_file)