import torch
from train_mnist import MnistLinearModel

model = MnistLinearModel()
model.load_state_dict(torch.load("models/mnist_linear.pth"))

weights = model.classifier.weight.data
biases = model.classifier.bias.data

print("Weight shape:", weights.shape)
print("Bias shape:", biases.shape)

print("\nFirst 10 weights of digit 0:")
print(weights[0][:10])

print("\nBias of digit 0:")
print(biases[0])