import torch
from PIL import Image
from torchvision import transforms
import json
import sys

# Завантаження моделі
model = torch.jit.load("mobilenet_v2.pt")
model.eval()

# Класи з ImageNet
with open("imagenet_classes.json") as f:
    idx_to_labels = json.load(f)

# Препроцесинг
transform = transforms.Compose([
    transforms.Resize(256),
    transforms.CenterCrop(224),
    transforms.ToTensor(),
    transforms.Normalize(
        mean=[0.485, 0.456, 0.406],
        std=[0.229, 0.224, 0.225]
    )
])

def predict(image_path):
    img = Image.open(image_path).convert("RGB")
    input_tensor = transform(img).unsqueeze(0)
    with torch.no_grad():
        outputs = model(input_tensor)
    probs = torch.nn.functional.softmax(outputs[0], dim=0)
    top3 = torch.topk(probs, 3)
    for idx, prob in zip(top3.indices, top3.values):
        print(f"{idx_to_labels[str(idx.item())]}: {prob.item():.4f}")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Використання: python inference.py <image_path>")
    else:
        predict(sys.argv[1])
