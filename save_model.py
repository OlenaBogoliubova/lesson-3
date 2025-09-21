import torch
import torchvision.models as models

model = models.mobilenet_v2(pretrained=True)
model.eval()

example = torch.rand(1, 3, 224, 224)
traced_script_module = torch.jit.trace(model, example)
traced_script_module.save("mobilenet_v2.pt")
print("✅ TorchScript модель збережено у mobilenet_v2.pt")
