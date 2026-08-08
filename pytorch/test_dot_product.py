import torch

inputs = torch.tensor([2, 3, 1, 4], dtype=torch.int32)
weights = torch.tensor([4, -2, 5, 3], dtype=torch.int32)
bias = 1

result = torch.dot(inputs, weights) + bias

print("Result =", result.item())