## Контейнеризація ML-моделей

1. Підготовка середовища

# створення віртуального середовища
conda create -n new_env python=3.9 -y
conda activate new_env

# встановлення залежностей
pip install torch torchvision pillow

2. Підготовка моделі

# збереження TorchScript моделі
python export_model.py

Результат: у папці з’явиться файл mobilenet_v2.pt

3. Inference локально

# запуск інференсу на прикладі зображення
python inference.py cat.jpg

Результат: вивід топ-3 класів із ймовірностями.
Список класів зберігається у файлі imagenet_classes.json

4. Docker (Fat image)

# збірка
docker build -f Dockerfile.fat -t ml-service:fat .

# запуск
docker run --rm -v "${PWD}/test_images:/app/images" ml-service:fat \
    python inference.py /app/images/cat.jpg

5. Multi stage slim Dockerfile.

Stage 1 (builder): беремо великий образ, ставимо PyTorch, зберігаємо модель у TorchScript.

Stage 2 (runtime): беремо маленький образ, копіюємо тільки готову модель і inference-код.

6. Порівняння образів
docker images ml-service
docker history ml-service:fat
docker history ml-service:slim